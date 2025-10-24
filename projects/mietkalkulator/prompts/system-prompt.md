# Mietkalkulator - Claude Code System Prompt v3.0

**Projekt:** Mietkalkulator mit Multi-Tenant SSO & App-Rollenverwaltung  
**Version:** 3.0  
**Erstellt:** 2025-10-24  
**Updated:** 2025-10-24 (Multi-Tenant + App-Rollenverwaltung)

---

## Projekt-Kontext

Web-App für Mietkalkulationen mit Enterprise-Features:

**Kern-Anforderungen:**
- ✅ **Multi-Tenant SSO:** Haupt-Tenant (medialine.ag) + konfigurierbare weitere Tenants
- ✅ **App-basierte Rollenverwaltung:** Rollen werden NUR in der App vergeben (nicht via Entra)
- ✅ **Admin-Features:** Konditionen, User-Rollen, Tenant-Verwaltung
- ✅ **Audit-Trail:** Vollständige Nachvollziehbarkeit

**Wichtig:**
- Authentication VIA Entra, aber Authorization IN App
- Primary Tenant ist hardcoded (medialine.ag)
- Weitere Tenants dynamisch konfigurierbar

---

## Tech-Stack

### Backend
- FastAPI (Python 3.11+)
- PostgreSQL 15+ mit SQLAlchemy 2.0
- MSAL für Multi-Tenant OAuth
- python-jose für JWT
- cryptography für Tenant-Secret-Encryption

### Frontend
- React 18 + TypeScript
- @azure/msal-react (Multi-Tenant Config)
- Material-UI
- React Hook Form + Zustand

---

## 👥 Rollen-System

### Role: none (Neu registriert)

**Status:** Inaktiv, wartet auf Admin-Freigabe

**Kann:**
- ✅ Einloggen
- ❌ Sonst nichts (Warteseite wird angezeigt)

**UI:** "Ihr Account wurde erstellt. Ein Administrator wird Ihnen bald Zugriff gewähren."

### Role: user (Standard)

**Kann:**
- ✅ Kalkulationen erstellen
- ✅ Eigene Kalkulationen anzeigen/bearbeiten
- ✅ PDF exportieren
- ❌ Keine Admin-Funktionen

### Role: admin (Privilegiert)

**Kann alles was User kann, PLUS:**
- ✅ **Tenant-Verwaltung:** Weitere Entra-Tenants hinzufügen/konfigurieren
- ✅ **User-Verwaltung:** Alle User sehen, Rollen vergeben
- ✅ **Konditionen verwalten:** Leasingfaktoren, Aufschläge, Discounts
- ✅ **App-Einstellungen:** Logo, PDF-Templates, Integration-Settings
- ✅ **Alle Kalkulationen sehen:** Auch von anderen Usern
- ✅ **Audit-Logs:** Settings-History, User-Aktivitäten

---

## 🏢 Multi-Tenant Architecture

### Primary Tenant (hardcoded)

```python
# config.py
PRIMARY_TENANT = {
    'tenant_id': 'medialine.ag',
    'tenant_name': 'Medialine AG',
    'client_id': os.getenv('PRIMARY_CLIENT_ID'),
    'client_secret': os.getenv('PRIMARY_CLIENT_SECRET'),
    'is_primary': True
}
```

**Besonderheiten:**
- Immer verfügbar
- Kann nicht gelöscht werden
- Erste User wird automatisch Admin
- Config aus Environment-Variablen

### Zusätzliche Tenants (dynamisch)

```python
# models.py
class Tenant(Base):
    __tablename__ = "tenants"
    
    id = Column(UUID, primary_key=True, default=uuid.uuid4)
    tenant_id = Column(String(255), unique=True, nullable=False)  # z.B. "firma-b.onmicrosoft.com"
    tenant_name = Column(String(255))  # z.B. "Firma B GmbH"
    client_id = Column(String(255), nullable=False)
    client_secret_encrypted = Column(Text, nullable=False)  # VERSCHLÜSSELT!
    is_active = Column(Boolean, default=True)
    is_primary = Column(Boolean, default=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    created_by_id = Column(UUID, ForeignKey("users.id"))
```

**Admin kann hinzufügen:**
1. Tenant-ID (z.B. "firma-b.onmicrosoft.com")
2. Client-ID (aus App-Registration)
3. Client-Secret (wird verschlüsselt gespeichert)
4. Optional: Display-Name

---

## 🔐 Authentication Flow (Multi-Tenant)

### Login-Flow

```python
# 1. User geht zu /login
@router.get("/login")
async def login_page(db: Session = Depends(get_db)):
    # Hole alle aktiven Tenants
    tenants = get_all_active_tenants(db)  # Primary + DB-Tenants
    
    if len(tenants) == 1:
        # Nur ein Tenant → Direkt redirect
        return redirect_to_oauth(tenants[0])
    else:
        # Mehrere Tenants → Zeige Auswahl-Seite
        return {"tenants": tenants}

# 2. User wählt Tenant → Redirect zu OAuth
@router.get("/login/{tenant_id}")
async def login_tenant(tenant_id: str, db: Session = Depends(get_db)):
    tenant = get_tenant(db, tenant_id)
    
    # Build OAuth URL
    auth_url = (
        f"https://login.microsoftonline.com/{tenant.tenant_id}/oauth2/v2.0/authorize"
        f"?client_id={tenant.client_id}"
        f"&response_type=code"
        f"&redirect_uri={REDIRECT_URI}"
        f"&scope=openid profile email User.Read"
        f"&state={tenant.id}"  # Tenant-ID im State!
    )
    return RedirectResponse(auth_url)

# 3. Callback von Microsoft
@router.get("/callback")
async def callback(code: str, state: str, db: Session = Depends(get_db)):
    # State enthält Tenant-ID
    tenant = db.query(Tenant).filter(Tenant.id == state).first()
    
    # Exchange code for token (mit Tenant-spezifischen Credentials!)
    token_data = await exchange_code_for_token(
        code=code,
        tenant_id=tenant.tenant_id,
        client_id=tenant.client_id,
        client_secret=decrypt_secret(tenant.client_secret_encrypted)
    )
    
    # Hole User-Info von Microsoft Graph
    user_info = await get_user_info(token_data['access_token'])
    
    # Erstelle/Update User in DB
    user = upsert_user(
        db=db,
        tenant_id=tenant.id,
        entra_user_id=user_info['id'],
        email=user_info['mail'],
        full_name=user_info['displayName']
    )
    
    # Rolle-Logik:
    if user.role is None:  # Neu erstellt
        if tenant.is_primary and is_first_user(db, tenant.id):
            user.role = 'admin'  # Erster User im Primary-Tenant
        else:
            user.role = 'none'  # Muss von Admin freigeschaltet werden
        db.commit()
    
    # JWT erstellen
    jwt_token = create_jwt(user.id, user.role, tenant.id)
    
    # Cookie setzen + Redirect
    response = RedirectResponse("/dashboard")
    response.set_cookie(
        "session",
        jwt_token,
        httponly=True,
        secure=True,
        samesite="lax",
        max_age=28800  # 8h
    )
    return response
```

### Tenant-Secret Encryption

```python
from cryptography.fernet import Fernet

# Encryption Key aus Environment
ENCRYPTION_KEY = os.getenv('ENCRYPTION_KEY')  # Base64-encoded
fernet = Fernet(ENCRYPTION_KEY)

def encrypt_secret(plaintext: str) -> str:
    """Verschlüsselt Tenant Client-Secret"""
    return fernet.encrypt(plaintext.encode()).decode()

def decrypt_secret(encrypted: str) -> str:
    """Entschlüsselt Tenant Client-Secret"""
    return fernet.decrypt(encrypted.encode()).decode()

# Verwendung beim Tenant-Erstellen:
@router.post("/api/tenants")
async def create_tenant(
    tenant_data: TenantCreate,
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db)
):
    # Validiere Credentials erst
    is_valid = await test_tenant_credentials(
        tenant_data.tenant_id,
        tenant_data.client_id,
        tenant_data.client_secret
    )
    
    if not is_valid:
        raise HTTPException(400, "Invalid tenant credentials")
    
    # Erstelle mit verschlüsseltem Secret
    tenant = Tenant(
        tenant_id=tenant_data.tenant_id,
        tenant_name=tenant_data.tenant_name,
        client_id=tenant_data.client_id,
        client_secret_encrypted=encrypt_secret(tenant_data.client_secret),
        created_by_id=admin.id
    )
    db.add(tenant)
    db.commit()
    
    # Audit-Log
    log_audit(admin.id, 'create_tenant', details={'tenant_id': tenant.tenant_id})
    
    return tenant
```

---

## 🎯 User-Verwaltung (App-basiert)

### User-Model

```python
class User(Base):
    __tablename__ = "users"
    
    id = Column(UUID, primary_key=True, default=uuid.uuid4)
    tenant_id = Column(UUID, ForeignKey("tenants.id"), nullable=False)
    entra_user_id = Column(String(255), nullable=False)  # Azure Object ID
    email = Column(String(255), nullable=False)
    full_name = Column(String(255))
    
    # ROLLE wird NUR hier gespeichert!
    role = Column(String(50), default='none')  # 'none', 'user', 'admin'
    
    is_active = Column(Boolean, default=True)
    last_login = Column(DateTime)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    tenant = relationship("Tenant")
    
    # Unique: Ein Entra-User pro Tenant
    __table_args__ = (
        UniqueConstraint('tenant_id', 'entra_user_id', name='uq_tenant_user'),
    )
```

### Rollen-Verwaltung API

```python
@router.put("/api/users/{user_id}/role")
async def change_user_role(
    user_id: UUID,
    new_role: Literal['none', 'user', 'admin'],
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db)
):
    """Admin ändert User-Rolle"""
    
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(404, "User not found")
    
    # Validierung: Admin kann sich nicht selbst downgraden
    if user.id == admin.id and new_role != 'admin':
        raise HTTPException(400, "Cannot downgrade your own role")
    
    # Validierung: Mindestens 1 Admin muss bleiben
    if user.role == 'admin' and new_role != 'admin':
        admin_count = db.query(User).filter(
            User.role == 'admin',
            User.tenant_id == user.tenant_id,
            User.is_active == True
        ).count()
        
        if admin_count <= 1:
            raise HTTPException(400, "Cannot remove last admin")
    
    old_role = user.role
    user.role = new_role
    
    # Audit-Log
    audit = AuditLog(
        user_id=admin.id,
        action='change_user_role',
        entity_type='user',
        entity_id=user.id,
        details={
            'target_user': user.email,
            'old_role': old_role,
            'new_role': new_role
        }
    )
    db.add(audit)
    db.commit()
    
    # Optional: Email-Notification an User
    # send_email(user.email, f"Your role changed to {new_role}")
    
    return {"success": True, "user": user}
```

### Authorization Middleware

```python
def get_current_user(
    request: Request,
    db: Session = Depends(get_db)
) -> User:
    """Extrahiert User aus JWT Cookie"""
    
    session_cookie = request.cookies.get("session")
    if not session_cookie:
        raise HTTPException(401, "Not authenticated")
    
    try:
        payload = jwt.decode(session_cookie, JWT_SECRET, algorithms=["HS256"])
        user_id = payload.get("sub")
        user_role = payload.get("role")
        tenant_id = payload.get("tenant_id")
        
        user = db.query(User).filter(User.id == user_id).first()
        
        if not user or not user.is_active:
            raise HTTPException(401, "User not found or inactive")
        
        # Prüfe ob Rolle sich geändert hat (dann Token invalid)
        if user.role != user_role:
            raise HTTPException(401, "Role changed, please login again")
        
        return user
        
    except JWTError:
        raise HTTPException(401, "Invalid token")

def require_role(required_role: str):
    """Dependency für Rolle-Check"""
    def role_checker(user: User = Depends(get_current_user)) -> User:
        if user.role == 'none':
            raise HTTPException(403, "Account pending approval")
        
        if required_role == 'admin' and user.role != 'admin':
            raise HTTPException(403, "Admin privileges required")
        
        if required_role == 'user' and user.role not in ['user', 'admin']:
            raise HTTPException(403, "User role required")
        
        return user
    
    return role_checker

# Verwendung:
require_admin = require_role('admin')
require_user = require_role('user')

@router.get("/api/users")
async def list_users(admin: User = Depends(require_admin)):
    # Nur Admins kommen hier rein
    pass

@router.post("/api/calculations")
async def create_calculation(user: User = Depends(require_user)):
    # User und Admins können Kalkulationen erstellen
    pass
```

---

## 🎨 Frontend: Multi-Tenant & Roles

### Login-Page mit Tenant-Auswahl

```typescript
// LoginPage.tsx
const LoginPage = () => {
  const [tenants, setTenants] = useState<Tenant[]>([]);
  
  useEffect(() => {
    // Fetch available tenants
    fetch('/api/auth/tenants')
      .then(r => r.json())
      .then(data => setTenants(data));
  }, []);
  
  const handleTenantSelect = (tenantId: string) => {
    // Redirect to tenant-specific OAuth
    window.location.href = `/api/auth/login/${tenantId}`;
  };
  
  if (tenants.length === 0) return <LoadingSpinner />;
  
  if (tenants.length === 1) {
    // Auto-redirect
    useEffect(() => {
      handleTenantSelect(tenants[0].id);
    }, []);
    return <LoadingSpinner />;
  }
  
  return (
    <Box>
      <Typography variant="h4">Anmelden</Typography>
      <Typography>Wählen Sie Ihre Organisation:</Typography>
      
      <List>
        {tenants.map(tenant => (
          <ListItem
            key={tenant.id}
            button
            onClick={() => handleTenantSelect(tenant.id)}
          >
            <ListItemText
              primary={tenant.tenant_name}
              secondary={tenant.tenant_id}
            />
            <ChevronRight />
          </ListItem>
        ))}
      </List>
    </Box>
  );
};
```

### AuthContext mit Role-Handling

```typescript
// AuthContext.tsx
interface User {
  id: string;
  email: string;
  name: string;
  role: 'none' | 'user' | 'admin';
  tenant: {
    id: string;
    name: string;
  };
}

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState<User | null>(null);
  
  useEffect(() => {
    fetch('/api/auth/me')
      .then(r => r.json())
      .then(data => setUser(data))
      .catch(() => setUser(null));
  }, []);
  
  const isAdmin = user?.role === 'admin';
  const isUser = user?.role === 'user' || user?.role === 'admin';
  const isPending = user?.role === 'none';
  
  return (
    <AuthContext.Provider value={{ user, isAdmin, isUser, isPending, ... }}>
      {children}
    </AuthContext.Provider>
  );
};

// PendingApprovalPage.tsx
const PendingApprovalPage = () => {
  const { user } = useAuth();
  
  return (
    <Box textAlign="center" p={4}>
      <HourglassEmpty fontSize="large" color="warning" />
      <Typography variant="h5">Account wartet auf Freigabe</Typography>
      <Typography color="text.secondary">
        Ihr Account ({user.email}) wurde erstellt. 
        Ein Administrator wird Ihnen bald Zugriff gewähren.
      </Typography>
      <Button onClick={logout}>Ausloggen</Button>
    </Box>
  );
};
```

### Admin: User-Verwaltung

```typescript
// AdminUsersPage.tsx
const AdminUsersPage = () => {
  const [users, setUsers] = useState([]);
  const [filterTenant, setFilterTenant] = useState('all');
  
  const handleRoleChange = async (userId: string, newRole: string) => {
    const confirmed = await confirm(
      'Rolle ändern?',
      `Möchten Sie die Rolle wirklich auf "${newRole}" ändern?`
    );
    
    if (confirmed) {
      await fetch(`/api/users/${userId}/role`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ role: newRole })
      });
      
      toast.success('Rolle erfolgreich geändert');
      fetchUsers();  // Reload
    }
  };
  
  return (
    <AdminLayout>
      <PageHeader>User-Verwaltung</PageHeader>
      
      <FilterBar>
        <TenantFilter value={filterTenant} onChange={setFilterTenant} />
        <RoleFilter />
        <SearchField />
      </FilterBar>
      
      <Table>
        <TableHead>
          <TableRow>
            <TableCell>Name</TableCell>
            <TableCell>Email</TableCell>
            <TableCell>Tenant</TableCell>
            <TableCell>Rolle</TableCell>
            <TableCell>Status</TableCell>
            <TableCell>Letzter Login</TableCell>
            <TableCell>Aktionen</TableCell>
          </TableRow>
        </TableHead>
        <TableBody>
          {users.map(user => (
            <TableRow key={user.id}>
              <TableCell>{user.full_name}</TableCell>
              <TableCell>{user.email}</TableCell>
              <TableCell>
                <Chip label={user.tenant.name} size="small" />
              </TableCell>
              <TableCell>
                <Select
                  value={user.role}
                  onChange={(e) => handleRoleChange(user.id, e.target.value)}
                  size="small"
                >
                  <MenuItem value="none">Keine Rechte</MenuItem>
                  <MenuItem value="user">User</MenuItem>
                  <MenuItem value="admin">Admin</MenuItem>
                </Select>
              </TableCell>
              <TableCell>
                {user.is_active ? (
                  <Chip label="Aktiv" color="success" size="small" />
                ) : (
                  <Chip label="Inaktiv" color="error" size="small" />
                )}
              </TableCell>
              <TableCell>
                {user.last_login && formatDate(user.last_login)}
              </TableCell>
              <TableCell>
                <IconButton onClick={() => viewUserDetails(user.id)}>
                  <Visibility />
                </IconButton>
                <IconButton onClick={() => toggleUserActive(user.id)}>
                  {user.is_active ? <Block /> : <CheckCircle />}
                </IconButton>
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </AdminLayout>
  );
};
```

### Admin: Tenant-Verwaltung

```typescript
// AdminTenantsPage.tsx
const AdminTenantsPage = () => {
  const [tenants, setTenants] = useState([]);
  const [showAddDialog, setShowAddDialog] = useState(false);
  
  const handleAddTenant = async (data: TenantForm) => {
    // Test credentials first
    const testResult = await fetch('/api/tenants/test', {
      method: 'POST',
      body: JSON.stringify(data)
    });
    
    if (!testResult.ok) {
      toast.error('Tenant-Credentials sind ungültig');
      return;
    }
    
    // Create tenant
    await fetch('/api/tenants', {
      method: 'POST',
      body: JSON.stringify(data)
    });
    
    toast.success('Tenant erfolgreich hinzugefügt');
    setShowAddDialog(false);
    fetchTenants();
  };
  
  return (
    <AdminLayout>
      <PageHeader>
        Tenant-Verwaltung
        <Button onClick={() => setShowAddDialog(true)}>
          + Tenant hinzufügen
        </Button>
      </PageHeader>
      
      <List>
        {tenants.map(tenant => (
          <ListItem key={tenant.id}>
            <ListItemIcon>
              <Business />
            </ListItemIcon>
            <ListItemText
              primary={
                <Box display="flex" alignItems="center" gap={1}>
                  {tenant.tenant_name}
                  {tenant.is_primary && (
                    <Chip label="Primary" size="small" color="primary" />
                  )}
                </Box>
              }
              secondary={tenant.tenant_id}
            />
            <Switch
              checked={tenant.is_active}
              onChange={() => toggleTenant(tenant.id)}
              disabled={tenant.is_primary}
            />
            <IconButton
              onClick={() => editTenant(tenant.id)}
              disabled={tenant.is_primary}
            >
              <Edit />
            </IconButton>
            <IconButton
              onClick={() => deleteTenant(tenant.id)}
              disabled={tenant.is_primary}
            >
              <Delete />
            </IconButton>
          </ListItem>
        ))}
      </List>
      
      <AddTenantDialog
        open={showAddDialog}
        onClose={() => setShowAddDialog(false)}
        onSubmit={handleAddTenant}
      />
    </AdminLayout>
  );
};
```

---

## 🧪 Testing

### Multi-Tenant Auth Tests

```python
def test_primary_tenant_always_available(client):
    response = client.get("/api/auth/tenants")
    tenants = response.json()
    
    assert any(t['is_primary'] for t in tenants)
    assert any(t['tenant_id'] == 'medialine.ag' for t in tenants)

def test_first_user_in_primary_is_admin(client, db):
    # Login als erster User im Primary-Tenant
    user = simulate_oauth_login(tenant='medialine.ag')
    
    assert user.role == 'admin'

def test_new_user_in_secondary_is_none(client, db):
    # Füge Secondary-Tenant hinzu
    add_tenant(db, 'firma-b.onmicrosoft.com')
    
    # Login als neuer User
    user = simulate_oauth_login(tenant='firma-b.onmicrosoft.com')
    
    assert user.role == 'none'
```

### Role-Management Tests

```python
def test_admin_can_change_user_role(client, admin_token, user_id):
    response = client.put(
        f"/api/users/{user_id}/role",
        headers={"Authorization": f"Bearer {admin_token}"},
        json={"role": "admin"}
    )
    assert response.status_code == 200

def test_user_cannot_change_roles(client, user_token, user_id):
    response = client.put(
        f"/api/users/{user_id}/role",
        headers={"Authorization": f"Bearer {user_token}"},
        json={"role": "admin"}
    )
    assert response.status_code == 403

def test_admin_cannot_downgrade_self(client, admin_token, admin_id):
    response = client.put(
        f"/api/users/{admin_id}/role",
        headers={"Authorization": f"Bearer {admin_token}"},
        json={"role": "user"}
    )
    assert response.status_code == 400
```

---

## ⚠️ Kritische Sicherheitsaspekte

### 1. Tenant-Secret-Verschlüsselung

```python
# ❌ NIEMALS so!
tenant.client_secret = request.client_secret

# ✅ IMMER verschlüsseln
tenant.client_secret_encrypted = encrypt_secret(request.client_secret)
```

### 2. Cross-Tenant Data Leaks verhindern

```python
# Bei JEDEM Query: Tenant-Filter!
@router.get("/api/calculations")
async def list_calculations(user: User = Depends(get_current_user)):
    # ✅ RICHTIG: Nur Kalkulationen des User-Tenants
    calculations = db.query(Calculation).join(User).filter(
        User.tenant_id == user.tenant_id
    ).all()
    
    # ❌ FALSCH: Alle Kalkulationen (Cross-Tenant Leak!)
    # calculations = db.query(Calculation).all()
```

### 3. Primary Tenant schützen

```python
@router.delete("/api/tenants/{tenant_id}")
async def delete_tenant(tenant_id: UUID, admin: User = Depends(require_admin)):
    tenant = db.query(Tenant).filter(Tenant.id == tenant_id).first()
    
    # ✅ Primary kann nicht gelöscht werden
    if tenant.is_primary:
        raise HTTPException(400, "Cannot delete primary tenant")
    
    db.delete(tenant)
    db.commit()
```

---

## 🎯 Development-Prioritäten

**Week 1:** Multi-Tenant Foundation
- Tenants-Model
- Primary Tenant aus Config
- Multi-Tenant OAuth
- Secret-Encryption

**Week 2:** App-Rollenverwaltung
- User-Model mit role='none' als Default
- Role-Check Middleware
- User-Verwaltung API
- Erste-User-ist-Admin-Logik

**Week 3:** Admin-UI
- Tenant-Verwaltung
- User-Verwaltung & Rollen
- Tenant-Credentials-Test

**Week 4+:** Rest wie geplant

---

**Wichtigste Regeln:**
1. **Tenant-Secrets IMMER verschlüsseln**
2. **Cross-Tenant Queries VERHINDERN**
3. **Primary Tenant ist UNANTASTBAR**
4. **Rollen nur via App-UI änderbar**
5. **Backend validiert IMMER Rechte**
