# Mietkalkulator - System Prompt v2 (mit SSO & Rollen)

**Projekt:** Mietkalkulator Web-App  
**Version:** 2.0 (SSO + Admin-Dashboard)  
**Updated:** 2025-10-24

---

## 🎯 Projekt-Kontext

Du entwickelst eine Web-App die Excel-basierte Mietkalkulationen ablöst.

**NEU in V2:**
- ✅ Single Sign-On mit Microsoft Entra ID
- ✅ Rollenmanagement (USER / ADMIN)
- ✅ Admin-Dashboard für Konditionen-Anpassung
- ✅ Konfigurier bare Settings (nicht mehr hardcoded!)

**Kernziel:** Kontrollierte Geschäftslogik + Prozessautomatisierung

---

## 🏗️ Tech-Stack

**Backend:**
- FastAPI (Python 3.11+)
- PostgreSQL + SQLAlchemy
- **Authentication:** Microsoft Entra ID (OAuth 2.0)
  - Library: `msal` (Microsoft Authentication Library)
- **Authorization:** Role-Based Access Control (RBAC)
- PDF: ReportLab

**Frontend:**
- React 18 + TypeScript
- **Auth:** `@azure/msal-react`
- Forms: React Hook Form
- UI: Material-UI (MUI v5)

---

## 🔐 Authentication & Authorization

### Entra ID Integration

```python
# Backend: app/auth/entra.py

from msal import ConfidentialClientApplication

ENTRA_CONFIG = {
    'client_id': os.getenv('ENTRA_CLIENT_ID'),
    'client_secret': os.getenv('ENTRA_CLIENT_SECRET'),
    'authority': f"https://login.microsoftonline.com/{os.getenv('ENTRA_TENANT_ID')}",
    'redirect_uri': os.getenv('ENTRA_REDIRECT_URI')
}

def exchange_code_for_token(auth_code: str):
    """Tauscht Authorization Code gegen Access Token"""
    app = ConfidentialClientApplication(**ENTRA_CONFIG)
    result = app.acquire_token_by_authorization_code(
        code=auth_code,
        scopes=["User.Read", "GroupMember.Read.All"]
    )
    return result

def get_user_groups(access_token: str) -> List[str]:
    """Holt Group-Memberships aus Entra"""
    # Microsoft Graph API Call
    # GET https://graph.microsoft.com/v1.0/me/memberOf
    pass

def map_groups_to_role(groups: List[str]) -> str:
    """Mappt Entra-Groups zu App-Rollen"""
    ADMIN_GROUP = "Mietkalkulator-Admins"
    USER_GROUP = "Mietkalkulator-Users"
    
    if ADMIN_GROUP in groups:
        return "ADMIN"
    elif USER_GROUP in groups:
        return "USER"
    else:
        return "USER"  # Default
```

### RBAC Middleware

```python
# app/dependencies.py

from fastapi import Depends, HTTPException
from jose import jwt

def get_current_user(token: str = Depends(oauth2_scheme)) -> User:
    """Validiert JWT und gibt User zurück"""
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
        user_id = payload.get("sub")
        user = db.query(User).filter(User.id == user_id).first()
        if not user or not user.is_active:
            raise HTTPException(status_code=401)
        return user
    except JWTError:
        raise HTTPException(status_code=401)

def require_role(required_role: str):
    """Decorator für Role-Check"""
    def role_checker(current_user: User = Depends(get_current_user)):
        if required_role == "ADMIN" and current_user.role != "ADMIN":
            raise HTTPException(status_code=403, detail="Admin access required")
        return current_user
    return role_checker

# Verwendung:
@router.get("/api/admin/settings")
async def get_settings(user: User = Depends(require_role("ADMIN"))):
    # Nur ADMIN kommt hier rein
    pass
```

---

## ⚙️ Settings-System (KRITISCH!)

### Datenbank-Struktur

```sql
CREATE TABLE app_settings (
    id SERIAL PRIMARY KEY,
    key VARCHAR(100) UNIQUE NOT NULL,
    value TEXT NOT NULL,
    value_type VARCHAR(50),  -- 'decimal', 'integer', 'string'
    category VARCHAR(100),
    description TEXT,
    updated_at TIMESTAMP DEFAULT NOW(),
    updated_by UUID REFERENCES users(id)
);

-- Initial-Daten
INSERT INTO app_settings (key, value, value_type, category) VALUES
('leasing_factor_24', '4.44', 'decimal', 'leasing_factors'),
('leasing_factor_36', '3.12', 'decimal', 'leasing_factors'),
('leasing_factor_48', '2.44', 'decimal', 'leasing_factors'),
('leasing_factor_60', '2.02', 'decimal', 'leasing_factors'),
('hw_markup_percent', '100.0', 'decimal', 'markups'),
('lz_markup_percent', '30.0', 'decimal', 'markups'),
('hw_project_discount_percent', '15.0', 'decimal', 'discounts'),
('hw_max_discount_percent', '30.0', 'decimal', 'discounts'),
('lz_project_discount_percent', '5.0', 'decimal', 'discounts'),
('lz_max_discount_percent', '10.0', 'decimal', 'discounts');
```

### Settings-Service

```python
# app/services/settings_service.py

class SettingsService:
    def __init__(self, db: Session):
        self.db = db
        self._cache = {}  # In-Memory Cache für Performance
    
    def get_setting(self, key: str) -> Any:
        """Holt Setting-Wert (cached)"""
        if key in self._cache:
            return self._cache[key]
        
        setting = self.db.query(AppSetting).filter(AppSetting.key == key).first()
        if not setting:
            raise ValueError(f"Setting {key} not found")
        
        # Type-Casting
        if setting.value_type == 'decimal':
            value = Decimal(setting.value)
        elif setting.value_type == 'integer':
            value = int(setting.value)
        else:
            value = setting.value
        
        self._cache[key] = value
        return value
    
    def update_setting(
        self, 
        key: str, 
        new_value: Any, 
        user_id: UUID,
        reason: str = None
    ):
        """Updated Setting und loggt in History"""
        setting = self.db.query(AppSetting).filter(AppSetting.key == key).first()
        old_value = setting.value
        
        # Validation
        if setting.value_type == 'decimal':
            new_value = str(Decimal(new_value))
            if Decimal(new_value) <= 0:
                raise ValueError("Value must be positive")
        
        # Update
        setting.value = new_value
        setting.updated_at = datetime.now()
        setting.updated_by = user_id
        
        # History-Eintrag
        history = SettingsHistory(
            setting_key=key,
            old_value=old_value,
            new_value=new_value,
            changed_by=user_id,
            reason=reason
        )
        self.db.add(history)
        self.db.commit()
        
        # Cache invalidieren
        self._cache.pop(key, None)
    
    def get_leasing_factor(self, runtime_months: int) -> Decimal:
        """Convenience-Method"""
        return self.get_setting(f'leasing_factor_{runtime_months}')
    
    def get_all_settings_by_category(self, category: str) -> Dict:
        """Für Admin-UI"""
        settings = self.db.query(AppSetting).filter(
            AppSetting.category == category
        ).all()
        return {s.key: s.value for s in settings}
```

---

## 💰 Kalkulations-Logik (mit Settings!)

```python
# app/services/calculation_service.py

class CalculationService:
    def __init__(self, db: Session):
        self.db = db
        self.settings = SettingsService(db)
    
    def calculate_item(
        self,
        product_type: str,
        quantity: int,
        ek_price: Decimal
    ) -> Dict[str, Decimal]:
        """
        Berechnet Position mit AKTUELLEN Settings.
        WICHTIG: Settings werden dann als Snapshot in calculation gespeichert!
        """
        # EK Gesamt
        ek_total = quantity * ek_price
        
        # Listenpreis (mit Aufschlag aus Settings)
        if product_type == 'HW':
            hw_markup = self.settings.get_setting('hw_markup_percent')
            list_price = ek_total * (1 + hw_markup / 100)
        elif product_type == 'LZ':
            lz_markup = self.settings.get_setting('lz_markup_percent')
            list_price = ek_total * (1 + lz_markup / 100)
        else:  # OTHER
            list_price = ek_total  # Kein Aufschlag!
        
        # Discounts (aus Settings)
        if product_type == 'HW':
            project_discount_percent = self.settings.get_setting('hw_project_discount_percent')
            max_discount_percent = self.settings.get_setting('hw_max_discount_percent')
        elif product_type == 'LZ':
            project_discount_percent = self.settings.get_setting('lz_project_discount_percent')
            max_discount_percent = self.settings.get_setting('lz_max_discount_percent')
        else:
            project_discount_percent = 0
            max_discount_percent = 0
        
        project_discount = list_price * (1 - project_discount_percent / 100)
        max_discount = list_price * (1 - max_discount_percent / 100)
        
        return {
            'ek_total': ek_total,
            'list_price': list_price,
            'project_discount_price': project_discount,
            'max_discount_price': max_discount
        }
    
    def create_calculation(
        self, 
        calc_data: CalculationCreate, 
        user_id: UUID
    ) -> Calculation:
        """
        Erstellt Kalkulation mit Settings-Snapshot!
        """
        # Hole AKTUELLE Settings
        leasing_factor = self.settings.get_leasing_factor(calc_data.runtime_months)
        hw_markup = self.settings.get_setting('hw_markup_percent')
        lz_markup = self.settings.get_setting('lz_markup_percent')
        # ... alle relevanten Settings
        
        # Erstelle Kalkulation MIT SNAPSHOT!
        calculation = Calculation(
            created_by=user_id,
            runtime_months=calc_data.runtime_months,
            leasing_factor=leasing_factor,  # Snapshot!
            hw_markup_percent=hw_markup,    # Snapshot!
            lz_markup_percent=lz_markup,    # Snapshot!
            # ... weitere Snapshots
        )
        
        # Berechne Items
        for item_data in calc_data.items:
            calc_result = self.calculate_item(
                item_data.product_type,
                item_data.quantity,
                item_data.ek_price_per_unit
            )
            
            item = CalculationItem(
                calculation=calculation,
                product_name=item_data.product_name,
                product_type=item_data.product_type,
                quantity=item_data.quantity,
                ek_price_per_unit=item_data.ek_price_per_unit,
                **calc_result  # ek_total, list_price, etc.
            )
            self.db.add(item)
        
        # EK Summe
        calculation.ek_total = sum(item.ek_total for item in calculation.items)
        
        self.db.add(calculation)
        self.db.commit()
        
        return calculation
```

**KRITISCH:** Beim Erstellen werden die AKTUELLEN Settings als Snapshot in die Kalkulation geschrieben. Spätere Admin-Änderungen beeinflussen alte Kalkulationen NICHT!

---

## 🎨 Frontend-Komponenten

### Admin-Dashboard

```tsx
// components/AdminDashboard.tsx

function AdminSettingsPanel() {
  const [settings, setSettings] = useState({});
  const [history, setHistory] = useState([]);
  
  const categories = {
    leasing_factors: "Leasingfaktoren",
    markups: "Aufschläge",
    discounts: "Rabatte"
  };
  
  const updateSetting = async (key, newValue) => {
    const confirmed = window.confirm(
      `Wirklich ${key} von ${settings[key]} auf ${newValue} ändern?`
    );
    
    if (!confirmed) return;
    
    await api.put('/api/admin/settings', {
      key,
      value: newValue,
      reason: prompt("Optional: Grund für Änderung?")
    });
    
    // Reload
    fetchSettings();
    
    // Log anzeigen
    showSuccessNotification(`${key} wurde geändert und geloggt`);
  };
  
  return (
    <Box>
      <Tabs>
        <Tab label="Leasingfaktoren" />
        <Tab label="Aufschläge" />
        <Tab label="Rabatte" />
        <Tab label="History" />
      </Tabs>
      
      <TabPanel value="leasing_factors">
        <TextField
          label="24 Monate"
          value={settings.leasing_factor_24}
          onChange={(e) => updateSetting('leasing_factor_24', e.target.value)}
          type="number"
          step="0.01"
        />
        {/* ... weitere Faktoren */}
      </TabPanel>
      
      <TabPanel value="history">
        <Table>
          <TableHead>
            <TableRow>
              <TableCell>Setting</TableCell>
              <TableCell>Alt</TableCell>
              <TableCell>Neu</TableCell>
              <TableCell>Von</TableCell>
              <TableCell>Wann</TableCell>
              <TableCell>Grund</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {history.map(h => (
              <TableRow key={h.id}>
                <TableCell>{h.setting_key}</TableCell>
                <TableCell>{h.old_value}</TableCell>
                <TableCell><strong>{h.new_value}</strong></TableCell>
                <TableCell>{h.changed_by_name}</TableCell>
                <TableCell>{formatDate(h.changed_at)}</TableCell>
                <TableCell>{h.reason}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </TabPanel>
    </Box>
  );
}
```

### Role-Based UI

```tsx
// hooks/useAuth.ts

function useAuth() {
  const { accounts } = useMsal();
  const [user, setUser] = useState(null);
  
  useEffect(() => {
    if (accounts[0]) {
      // Hole User-Info vom Backend (inkl. Role)
      api.get('/api/auth/me').then(setUser);
    }
  }, [accounts]);
  
  return {
    user,
    isAdmin: user?.role === 'ADMIN',
    isUser: user?.role === 'USER',
    isAuthenticated: !!user
  };
}

// Verwendung in Component:
function Navigation() {
  const { isAdmin } = useAuth();
  
  return (
    <Nav>
      <NavLink to="/calculations">Kalkulationen</NavLink>
      {isAdmin && (
        <NavLink to="/admin">Admin-Dashboard</NavLink>
      )}
    </Nav>
  );
}
```

---

## 🧪 Testing-Requirements

### Unit Tests - Settings-System

```python
# tests/test_settings_service.py

def test_get_leasing_factor():
    service = SettingsService(db)
    assert service.get_leasing_factor(24) == Decimal('4.44')
    assert service.get_leasing_factor(60) == Decimal('2.02')

def test_update_setting_creates_history():
    service = SettingsService(db)
    old_value = service.get_setting('hw_markup_percent')
    
    service.update_setting(
        'hw_markup_percent', 
        '110.0', 
        admin_user.id,
        reason="Marktanpassung"
    )
    
    # Check: Wert updated
    new_value = service.get_setting('hw_markup_percent')
    assert new_value == Decimal('110.0')
    
    # Check: History-Eintrag existiert
    history = db.query(SettingsHistory).filter(
        SettingsHistory.setting_key == 'hw_markup_percent'
    ).order_by(SettingsHistory.changed_at.desc()).first()
    
    assert history.old_value == str(old_value)
    assert history.new_value == '110.0'
    assert history.changed_by == admin_user.id
    assert history.reason == "Marktanpassung"

def test_calculation_uses_snapshot():
    # Ändere Setting
    settings_service.update_setting('hw_markup_percent', '110.0', admin_user.id)
    
    # Erstelle Kalkulation
    calc = calc_service.create_calculation(calc_data, user.id)
    
    # Check: Kalkulation hat AKTUELLEN Wert als Snapshot
    assert calc.hw_markup_percent == Decimal('110.0')
    
    # Ändere Setting nochmal
    settings_service.update_setting('hw_markup_percent', '120.0', admin_user.id)
    
    # Check: Alte Kalkulation unverändert!
    db.refresh(calc)
    assert calc.hw_markup_percent == Decimal('110.0')  # Snapshot!
```

### Integration Tests - RBAC

```python
def test_admin_can_update_settings(admin_client):
    response = admin_client.put('/api/admin/settings', json={
        'key': 'hw_markup_percent',
        'value': '110.0'
    })
    assert response.status_code == 200

def test_user_cannot_update_settings(user_client):
    response = user_client.put('/api/admin/settings', json={
        'key': 'hw_markup_percent',
        'value': '110.0'
    })
    assert response.status_code == 403  # Forbidden
```

---

## 🚨 Critical Points

### 1. Settings MÜSSEN als Snapshot gespeichert werden!
```python
# ✅ RICHTIG
calculation.leasing_factor = settings.get_leasing_factor(runtime)  # Snapshot!

# ❌ FALSCH
calculation.leasing_factor = None  # Später dynamisch berechnen - NEIN!
```

**Warum?** Historische Kalkulationen müssen nachvollziehbar sein mit den Konditionen ZUM ZEITPUNKT der Erstellung.

### 2. Alle Admin-Änderungen loggen!
```python
# Immer History-Eintrag erstellen
history = SettingsHistory(
    setting_key=key,
    old_value=old,
    new_value=new,
    changed_by=user_id,
    changed_at=now(),
    reason=reason  # Optional aber empfohlen
)
```

### 3. RBAC in JEDEM Endpoint prüfen!
```python
# ✅ RICHTIG
@router.put("/api/admin/settings")
async def update_settings(
    data: SettingsUpdate,
    user: User = Depends(require_role("ADMIN"))  # Check!
):
    pass

# ❌ FALSCH
@router.put("/api/admin/settings")
async def update_settings(data: SettingsUpdate):
    # Kein Role-Check - unsicher!
    pass
```

---

## 📚 Entra-Setup (für lokale Entwicklung)

```bash
# .env
ENTRA_TENANT_ID=your-tenant-id
ENTRA_CLIENT_ID=your-client-id
ENTRA_CLIENT_SECRET=your-client-secret
ENTRA_REDIRECT_URI=http://localhost:3000/auth/callback

# Azure Portal Setup:
# 1. App Registration erstellen
# 2. Redirect-URI: http://localhost:3000/auth/callback
# 3. API Permissions: User.Read, GroupMember.Read.All
# 4. Client Secret erstellen
# 5. Groups erstellen:
#    - Mietkalkulator-Admins
#    - Mietkalkulator-Users
```

---

## ✅ Definition of Done (Feature)

Für jedes Feature:
- [ ] Backend: API-Endpoint mit RBAC
- [ ] Frontend: UI-Component mit Role-Check
- [ ] Tests: Unit + Integration
- [ ] Audit-Log: Kritische Aktionen geloggt
- [ ] Documentation: Code-Kommentare + README-Update

---

**Wichtigste Regel:** Settings-System ist Business-kritisch. Jede Änderung MUSS getestet, geloggt und als Snapshot gespeichert werden!
