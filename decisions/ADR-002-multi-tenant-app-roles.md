# ADR-002: Multi-Tenant SSO mit App-basierter Rollenverwaltung

**Status:** ✅ Accepted  
**Datum:** 2025-10-24  
**Entscheider:** Stefan Soerensen  
**Kontext:** Mietkalkulator Authentication & Authorization

---

## Kontext und Problem

Die Mietkalkulator Web-App benötigt:
1. **Authentication:** User-Login über Firmen-Accounts
2. **Authorization:** Unterschiedliche Rechte (User vs. Admin)
3. **Multi-Tenant:** Hauptfirma (medialine.ag) + weitere Kunden
4. **Flexibilität:** Rollen sollen einfach anpassbar sein

**Anforderungen:**
- Nur Firmen-Mitarbeiter mit Entra-Account
- Haupttenant: medialine.ag (hardcoded)
- Weitere Tenants dynamisch hinzufügbar
- Admins vergeben Rollen in der App (nicht via Entra Groups)

---

## Entscheidung

### Authentication: Multi-Tenant Entra ID SSO

- **Primary Tenant:** medialine.ag (hardcoded in Config)
- **Secondary Tenants:** Dynamisch über Admin-UI konfigurierbar
- **OAuth 2.0 Flow:** Pro Tenant separate Credentials
- **Session:** JWT-Tokens (HTTP-only Cookies)

### Authorization: App-basierte Rollen

**3 Rollen:**
1. **none:** Neu registriert, keine Rechte (wartet auf Admin-Freigabe)
2. **user:** Kann Kalkulationen erstellen und verwalten
3. **admin:** User-Rechte + Konditionen + App-Settings + Rollen-Verwaltung

**Rollen-Vergabe:**
- Wird NUR in App-Datenbank gespeichert
- Admins vergeben Rollen über UI
- Keine Entra-Groups verwendet
- Erste User im Primary-Tenant wird automatisch Admin

### Tenant-Management

- Admins können weitere Entra-Tenants hinzufügen
- Pro Tenant: Tenant-ID, Client-ID, Client-Secret
- Secrets werden verschlüsselt in DB gespeichert
- Credentials-Test vor Aktivierung

---

## Rationale

### Warum Multi-Tenant?

**Business-Anforderung:**
- medialine.ag ist Hauptnutzer
- Weitere Kunden (z.B. Partner-Firmen) sollen auch nutzen können
- Jeder Kunde hat eigenen Entra-Tenant

**Technische Lösung:**
- Primary Tenant hardcoded (medialine.ag)
- Weitere Tenants zur Laufzeit hinzufügbar
- Kein Deployment nötig für neuen Tenant

**Pro:**
✅ Skalierbar auf beliebig viele Kunden  
✅ Jeder Kunde nutzt eigene Entra-Identitäten  
✅ Keine Vermischung von Accounts  
✅ Tenant-Isolation für Daten-Security  

**Contra:**
❌ Komplexer als Single-Tenant  
❌ Mehr Setup-Aufwand (jeder Tenant braucht App-Registration)  

**Mitigation:** Admin-UI macht Setup einfach

---

### Warum App-basierte Rollenverwaltung?

**Alternativen erwogen:**

#### Alternative 1: Entra Groups (ursprünglicher Plan)
```
Entra Group "Mietkalkulator-Admins" → App-Rolle: admin
```

**Pro:**
- Zentrale Verwaltung in Entra
- IT-Admins kennen das System

**Contra:**
- ❌ Jeder Tenant braucht eigene Groups
- ❌ Koordination zwischen IT-Admin und App-Admin nötig
- ❌ Entra-Admin-Rechte für App-Admins nötig
- ❌ Keine Flexibilität (z.B. "Probe-User" für 2 Wochen)
- ❌ Multi-Tenant macht es komplexer (verschiedene Tenants, verschiedene Groups)

**Warum abgelehnt:** Zu inflexibel, zu viel Koordinationsaufwand

---

#### Alternative 2: Hybrid (Groups für Primary, App für Secondary)
```
Primary (medialine.ag): Entra Groups
Secondary: App-Rollen
```

**Pro:**
- Kombination aus beidem

**Contra:**
- ❌ Inkonsistent
- ❌ Verwirrend für User
- ❌ Mehr Code-Komplexität

**Warum abgelehnt:** Inkonsistenz ist schlimmer als mehr Setup

---

#### Gewählte Lösung: App-basierte Rollen

```
Alle Rollen werden NUR in App-DB gespeichert
Admins vergeben Rollen über UI
```

**Pro:**
✅ **Flexibel:** Admin kann Rollen sofort ändern  
✅ **Einfach:** Keine Entra-Admin-Rechte nötig  
✅ **Konsistent:** Gleich für alle Tenants  
✅ **UI-basiert:** Self-Service für App-Admins  
✅ **Audit-Trail:** Alle Rollen-Änderungen geloggt  
✅ **Granular:** Mehr Rollen später einfach hinzufügbar  

**Contra:**
❌ Separate Verwaltung (nicht in Entra)  
❌ Keine zentrale IT-Kontrolle  

**Mitigation:**
- Erste User aus Primary-Tenant ist automatisch Admin
- Email-Notifications bei Rollen-Änderungen
- Audit-Log für Compliance

---

### Warum Tenant-Secrets in DB (verschlüsselt)?

**Alternativen:**

1. **Alle Secrets in Environment-Variablen**
   - Contra: Deployment für jeden neuen Tenant
   - Contra: Nicht skalierbar

2. **Secrets in externem Vault (HashiCorp, Azure Key Vault)**
   - Pro: Sehr sicher
   - Contra: Mehr Infrastruktur
   - Contra: Komplexer Setup

3. **Secrets verschlüsselt in DB** ← Gewählt
   - Pro: Dynamisch hinzufügbar
   - Pro: Einfacher als externe Vault
   - Pro: Encryption-Key in Environment (Secrets-Manager)
   - Pro: Kein Deployment für neuen Tenant

**Sicherheitsmaßnahmen:**
- Encryption mit Fernet (symmetrisch)
- Encryption-Key in Google Secret Manager
- Tenant-Secrets niemals in Logs
- Nur Admins können Tenants anlegen
- Credentials-Test vor Speicherung

---

## Implementierungs-Details

### Primary Tenant Config

```python
# config.py (aus Environment)
PRIMARY_TENANT = {
    'tenant_id': 'medialine.ag',
    'tenant_name': 'Medialine AG',
    'client_id': os.getenv('PRIMARY_CLIENT_ID'),
    'client_secret': os.getenv('PRIMARY_CLIENT_SECRET'),
    'is_primary': True
}

# Wird bei App-Start in DB gesichert (falls nicht vorhanden)
def ensure_primary_tenant(db: Session):
    tenant = db.query(Tenant).filter(
        Tenant.tenant_id == PRIMARY_TENANT['tenant_id']
    ).first()
    
    if not tenant:
        tenant = Tenant(
            tenant_id=PRIMARY_TENANT['tenant_id'],
            tenant_name=PRIMARY_TENANT['tenant_name'],
            client_id=PRIMARY_TENANT['client_id'],
            client_secret_encrypted=encrypt_secret(PRIMARY_TENANT['client_secret']),
            is_primary=True
        )
        db.add(tenant)
        db.commit()
```

### Multi-Tenant OAuth Flow

```
User → /login

Falls mehrere Tenants:
  → Zeige Tenant-Auswahl-Seite
  → User klickt auf "Medialine AG"

Redirect zu:
  https://login.microsoftonline.com/medialine.ag/oauth2/v2.0/authorize
  ?client_id=PRIMARY_CLIENT_ID
  &redirect_uri=https://app.com/callback
  &state=TENANT_UUID

User loggt sich bei Microsoft ein

Microsoft redirected:
  https://app.com/callback?code=XXX&state=TENANT_UUID

Backend:
  → Extrahiert Tenant aus state
  → Holt Tenant-Credentials aus DB
  → Entschlüsselt Client-Secret
  → Tauscht Code gegen Token (mit Tenant-Credentials)
  → Holt User-Info
  → Erstellt/Updated User in DB
  → Prüft Rolle (none für neue User)
  → Erstellt JWT
  → Redirect zu /dashboard
```

### Rollen-Vergabe

```python
# Bei erstem Login
if not user_exists:
    if tenant.is_primary and is_first_user_in_tenant():
        role = 'admin'  # Erster User im Primary-Tenant
    else:
        role = 'none'   # Alle anderen erstmal ohne Rechte
    
    user = User(
        tenant_id=tenant.id,
        entra_user_id=entra_id,
        email=email,
        role=role
    )
    db.add(user)

# Admin ändert Rolle in UI
@router.put("/api/users/{user_id}/role")
async def change_role(user_id: UUID, new_role: str, admin: User = ...):
    user.role = new_role
    db.commit()
    
    # Audit-Log
    log_audit(admin.id, 'change_user_role', {
        'user': user.email,
        'old_role': old_role,
        'new_role': new_role
    })
```

---

## Konsequenzen

### Positiv

✅ **Flexibilität:** Rollen können sofort geändert werden  
✅ **Skalierbarkeit:** Beliebig viele Tenants hinzufügbar  
✅ **Self-Service:** App-Admins brauchen keine IT-Admins  
✅ **Audit-Trail:** Vollständige Nachvollziehbarkeit  
✅ **Tenant-Isolation:** Daten sind pro Tenant getrennt  
✅ **Einfacher Onboarding:** Neuer Tenant in < 5 Minuten  

### Neutral

⚠️ **Mehr Code:** Multi-Tenant + Encryption + Rollen-UI  
⚠️ **Setup pro Tenant:** Jeder Tenant braucht App-Registration in Entra  

### Negativ

❌ **Keine zentrale IT-Kontrolle:** Rollen nicht in Entra  
❌ **Secrets in DB:** Auch wenn verschlüsselt, mehr Risk als Vault  

**Mitigation:**
- Audit-Log für Compliance
- Encryption-Key rotierbar
- Monitoring für unbefugte Rollen-Änderungen
- Email-Notifications

---

## Security-Aspekte

### Tenant-Isolation

**Kritisch:** Cross-Tenant Data-Leaks verhindern

```python
# Bei JEDEM Query: Tenant-Filter!
def get_calculations(user: User):
    return db.query(Calculation).join(User).filter(
        User.tenant_id == user.tenant_id  # WICHTIG!
    ).all()
```

**Tests:**
- User aus Tenant A kann keine Daten von Tenant B sehen
- Admin aus Tenant A kann keine User aus Tenant B verwalten

### Encryption

**Fernet (AES-128):**
```python
from cryptography.fernet import Fernet

# Key generieren (einmalig)
key = Fernet.generate_key()  # In Secret Manager speichern!

# Verschlüsseln
fernet = Fernet(key)
encrypted = fernet.encrypt(plaintext.encode())

# Entschlüsseln
plaintext = fernet.decrypt(encrypted).decode()
```

**Key-Management:**
- Encryption-Key in Google Secret Manager
- Nie im Code oder Environment-Variablen committen
- Key-Rotation: Alle 12 Monate

### Role-Escalation Prevention

**Checks:**
- Admin kann sich nicht selbst downgraden
- Mindestens 1 Admin muss immer bleiben (pro Tenant)
- User mit role='none' können nichts tun
- Backend validiert Rolle bei JEDEM Request

---

## Migration & Rollback

### Initiales Setup

1. **Deployment mit Primary-Tenant**
   - medialine.ag Credentials in Environment
   - App startet, erstellt Primary-Tenant in DB
   - Erster Login → User wird Admin

2. **Weitere Tenants hinzufügen**
   - Admin loggt sich ein
   - Admin-UI: Tenant hinzufügen
   - Credentials-Test
   - Tenant aktivieren
   - User aus diesem Tenant können sich einloggen

### Rollback zu Single-Tenant

Falls Multi-Tenant Probleme macht:
- Deaktiviere alle Secondary-Tenants
- Nur Primary-Tenant bleibt aktiv
- Keine Code-Änderungen nötig

---

## Testing-Strategie

### Unit Tests
- Encryption/Decryption
- Tenant-CRUD
- Role-Change-Logik
- First-User-is-Admin

### Integration Tests
- Multi-Tenant OAuth Flow
- Tenant-Credentials-Validation
- Cross-Tenant Data-Isolation

### E2E Tests
- User aus Tenant A loggt ein
- Admin aus Tenant A verwaltet Rollen
- Admin fügt Tenant B hinzu
- User aus Tenant B loggt ein
- User A kann Daten von User B nicht sehen

---

## Compliance & Audit

### GDPR

- ✅ User-Daten minimal (nur ID, Email, Name, Rolle)
- ✅ User kann Auskunft verlangen
- ✅ User kann gelöscht werden (Soft-Delete)
- ✅ Tenant-Secrets verschlüsselt

### Audit-Trail

**Geloggt werden:**
- Tenant-Hinzufügen/Ändern/Löschen
- Rollen-Änderungen (inkl. alte/neue Rolle)
- Login-Events
- Settings-Änderungen

**Audit-Log-Aufbewahrung:** 2 Jahre

---

## Review-Trigger

- Nach 3 Monaten: Funktioniert Multi-Tenant gut?
- Nach 5 Tenants: Performance-Review
- Bei Security-Incident
- Jährlich: Security- & Compliance-Review
- Wenn neue Auth-Anforderungen

---

## Referenzen

- [Microsoft Multi-Tenant Apps](https://learn.microsoft.com/en-us/azure/active-directory/develop/howto-convert-app-to-be-multi-tenant)
- [OWASP Multi-Tenancy](https://cheatsheetseries.owasp.org/cheatsheets/Multitenant_Security_Cheat_Sheet.html)
- [Cryptography Fernet](https://cryptography.io/en/latest/fernet/)

---

## Changelog

- **2025-10-24:** Initial decision (Stefan Soerensen)
  - Multi-Tenant SSO
  - App-basierte Rollenverwaltung
  - Tenant-Secrets verschlüsselt in DB
