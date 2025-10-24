# Mietkalkulator - Web-App

**Status:** 🟡 Planning  
**Code Repository:** `~/Dev/mietkalkulator`  
**GitHub:** (noch zu erstellen)

**Team:**
- Product Owner: _________________
- Lead Developer: Stefan Soerensen
- Stakeholders: _________________

**Timeline:**
- Start: 2025-10-24
- Target Launch MVP: ____-__-__ (ca. 8 Wochen)
- Target Launch V2: ____-__-__

---

## 🎯 Problem Statement

### Was ist das Problem?

**Aktuell:** Kalkulationen für Hardware/Software-Miete werden in Excel durchgeführt.

**Probleme:**
1. ❌ Individuelle Anpassungen im Kalkulator durch Nutzer möglich
2. ❌ Keine zentrale Versionskontrolle der Konditionen
3. ❌ Keine strukturierte Ablage der Kalkulationen
4. ❌ Keine Referenzierung zu EK-Angeboten
5. ❌ Manuelle Prozesse (PDF-Export, Ablage in ELO)
6. ❌ Keine Integration mit bestehenden Systemen (Winline)
7. ❌ Keine Zugriffskontrolle oder Audit-Trail

### Wer hat das Problem?

- **Primär:** Vertriebsmitarbeiter die Mietkalkulationen erstellen
- **Sekundär:** Management (Auswertungen, Kontrolle, Konditions-Anpassungen)
- **Anzahl Nutzer:** ca. [X] Personen

### Erwarteter Nutzen

- **Zeit-Ersparnis:** Schnellere Kalkulations-Erstellung
- **Fehlerreduktion:** Keine individuellen Anpassungen durch User
- **Kontrolle:** Nur Admins können Konditionen ändern
- **Transparenz:** Zentrale Ablage, Audit-Log
- **Automatisierung:** Export in nachgelagerte Systeme
- **Compliance:** SSO, Zugriffskontrolle

---

## 💡 Lösung

### High-Level Konzept

Web-basierte Kalkulationsanwendung mit SSO und App-basierter Rollenverwaltung:

**Kernfunktionen:**
1. **SSO mit Microsoft Entra ID** - Nahtlose Anmeldung (medialine.ag + weitere Tenants)
2. **App-basierte Rollenverwaltung** - Admins vergeben Rollen in der App
3. **Formular für Kalkulations-Input** - Wie Excel, aber kontrolliert
4. **Automatische Berechnung** - Nach Admin-konfigurierten Regeln
5. **Admin-Bereich** - Konditionen, App-Einstellungen, User-Verwaltung
6. **PDF-Export** - Mit Firmen-Branding
7. **Multi-Tenant Support** - Haupttenant + konfigurierbare Tenants

**Integration:**
- Einbindung in OneCentral (als Link mit SSO)
- Automatisierte Ablage in ELO via REST API (V2)
- Erstellung Winline-Angebot via REST API (Optional)

---

## 👥 User Stories - MVP

### Authentication & Authorization

**US-001: Login mit Entra SSO (Multi-Tenant)**
```
Als Mitarbeiter möchte ich mich mit meinem Firmen-Account anmelden

Akzeptanzkriterien:
- [ ] Microsoft Entra ID (Azure AD) Integration
- [ ] OAuth 2.0 / OpenID Connect Flow
- [ ] Haupt-Tenant: medialine.ag (hardcoded)
- [ ] Weitere Tenants über Admin-UI konfigurierbar
- [ ] Automatische User-Erstellung bei erstem Login
- [ ] Session-Management (JWT Tokens)
- [ ] Logout-Funktion
- [ ] Token-Refresh automatisch
```

**US-002: App-basierte Rollenverwaltung**
```
Als System möchte ich Rollen in der App verwalten

Rollen:
- **User (Standard):** Kalkulationen erstellen, eigene anzeigen, PDF export
- **Admin:** Alle User-Rechte + Konditionen verwalten + App-Settings + Rollen vergeben

Akzeptanzkriterien:
- [ ] Rollen werden NUR in der App-Datenbank gespeichert
- [ ] Erste User aus medialine.ag wird automatisch Admin
- [ ] Weitere User sind erstmal "User" (keine Rolle)
- [ ] Admins können User-Rollen in UI ändern
- [ ] UI zeigt nur erlaubte Funktionen
- [ ] API prüft Rechte bei jedem Request
- [ ] 403 Forbidden bei unerlaubtem Zugriff
```

### Admin-Funktionen

**US-003: Admin - Tenant-Verwaltung**
```
Als Admin möchte ich weitere Entra-Tenants konfigurieren können

Akzeptanzkriterien:
- [ ] Liste aller konfigurierten Tenants
- [ ] Haupt-Tenant "medialine.ag" ist immer sichtbar (read-only)
- [ ] "Tenant hinzufügen" Button:
  * Tenant-ID eingeben
  * Tenant-Name (optional)
  * App-Client-ID für diesen Tenant
  * App-Client-Secret
  * Testen-Button (validiert Credentials)
- [ ] Tenant aktivieren/deaktivieren
- [ ] User sehen beim Login Tenant-Auswahl (wenn mehrere)
- [ ] Audit-Log für Tenant-Änderungen
```

**US-004: Admin - User-Verwaltung & Rollen**
```
Als Admin möchte ich User-Rollen verwalten

Akzeptanzkriterien:
- [ ] Liste aller User die sich eingeloggt haben
- [ ] Anzeige: Name, Email, Tenant, Rolle, Letzter Login, Status
- [ ] Rolle ändern (User ↔ Admin) via Dropdown
- [ ] User aktivieren/deaktivieren
- [ ] Filter nach Tenant, Rolle, Status
- [ ] Suche nach Name/Email
- [ ] Aktivitäts-Log pro User
- [ ] Anzahl Kalkulationen pro User
- [ ] Bestätigung bei Rollen-Änderung
```

**US-005: Admin - Konditionen verwalten**
```
Als Admin möchte ich Kalkulationsregeln anpassen

Akzeptanzkriterien:
- [ ] Admin-Bereich in UI (nur für Admins)
- [ ] Seite "Konditionen" mit Formular für:
  * Leasingfaktoren (24/36/48/60 Monate)
  * Hardware-Aufschlag % (Standard: 100)
  * Lizenz-Aufschlag % (Standard: 30)
  * Cost-Add % (Standard: 15)
  * Projekt-Discount HW % (Standard: 15)
  * Projekt-Discount LZ % (Standard: 5)
  * Max-Discount HW % (Standard: 30)
  * Max-Discount LZ % (Standard: 10)
- [ ] "Speichern" mit Bestätigung
- [ ] Validierung (positive Werte, sinnvolle Ranges)
- [ ] Änderungen sofort aktiv
- [ ] Bestehende Kalkulationen behalten ihre Werte (Snapshot)
- [ ] Audit-Log
- [ ] History-Ansicht
```

**US-006: Admin - App-Einstellungen**
```
Als Admin möchte ich app-weite Einstellungen vornehmen

Akzeptanzkriterien:
- [ ] Seite "Einstellungen" im Admin-Bereich
- [ ] Firmen-Branding:
  * Logo hochladen
  * Firmenname
  * Adresse
  * Kontakt-Details
- [ ] PDF-Konfiguration
- [ ] Integration-Settings (ELO, Winline)
- [ ] Feature-Flags
```

**US-007: Admin - Alle Kalkulationen sehen**
```
Als Admin möchte ich alle Kalkulationen sehen

Akzeptanzkriterien:
- [ ] Dashboard mit allen Kalkulationen
- [ ] Filter: User, Tenant, Datum, Status
- [ ] Statistiken
```

### User-Funktionen

**US-101: Kalkulation erstellen**
```
Als User möchte ich eine neue Mietkalkulation erstellen

Akzeptanzkriterien:
- [ ] Formular mit Laufzeit, Produkte, Mengen, Preise
- [ ] Live-Berechnung mit aktuellen Konditionen
- [ ] Summen
- [ ] Speichern (Draft) oder Finalisieren & PDF
```

**US-102: Eigene Kalkulationen anzeigen**
```
Als User möchte ich meine Kalkulationen sehen

Akzeptanzkriterien:
- [ ] Liste meiner Kalkulationen
- [ ] Filter, Suche
- [ ] Nur eigene (außer Admin)
```

**US-103: PDF exportieren**
```
Als User möchte ich PDF exportieren

Akzeptanzkriterien:
- [ ] PDF mit Firmen-Logo und Details
- [ ] Download
- [ ] Kalkulation wird finalisiert
```

**US-104: OneCentral Integration**
```
Als User möchte ich aus OneCentral öffnen

Akzeptanzkriterien:
- [ ] SSO funktioniert
- [ ] Deep-Links möglich
```

---

## 🏗️ Technische Architektur

### Tech-Stack

**Backend:**
- **Framework:** FastAPI (Python 3.11+)
- **Database:** PostgreSQL 15+
- **Auth:** MSAL (Microsoft Authentication Library)
- **ORM:** SQLAlchemy 2.0
- **PDF:** ReportLab
- **API-Client:** httpx
- **JWT:** python-jose

**Frontend:**
- **Framework:** React 18 + TypeScript
- **Auth:** @azure/msal-react (mit Multi-Tenant Support)
- **Forms:** React Hook Form
- **State:** Zustand
- **UI:** Material-UI (MUI)
- **Build:** Vite

**Infrastructure:**
- **Hosting:** GCP Cloud Run
- **Database:** Cloud SQL (PostgreSQL)
- **Secrets:** Google Secret Manager
- **CI/CD:** GitHub Actions

### Datenbank-Schema

```sql
-- Tenants (konfigurierbare Entra Tenants)
CREATE TABLE tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id VARCHAR(255) UNIQUE NOT NULL,  -- Azure Tenant ID
    tenant_name VARCHAR(255),
    client_id VARCHAR(255) NOT NULL,         -- App Registration Client ID
    client_secret_encrypted TEXT NOT NULL,   -- Verschlüsselt!
    is_active BOOLEAN DEFAULT TRUE,
    is_primary BOOLEAN DEFAULT FALSE,        -- medialine.ag = true
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    created_by UUID REFERENCES users(id)
);

-- Users (aus Entra ID, Rollen in App verwaltet)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID REFERENCES tenants(id) NOT NULL,
    entra_user_id VARCHAR(255) NOT NULL,     -- Azure AD Object ID
    email VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) DEFAULT 'user' CHECK (role IN ('user', 'admin', 'none')),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(tenant_id, entra_user_id)
);

-- Settings (Konditionen und App-Einstellungen)
CREATE TABLE settings (
    id SERIAL PRIMARY KEY,
    key VARCHAR(100) UNIQUE NOT NULL,
    value JSONB NOT NULL,
    updated_by UUID REFERENCES users(id),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Settings History
CREATE TABLE settings_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    setting_key VARCHAR(100) NOT NULL,
    old_value JSONB,
    new_value JSONB NOT NULL,
    changed_by UUID REFERENCES users(id),
    changed_at TIMESTAMP DEFAULT NOW()
);

-- Kalkulationen (mit Conditions-Snapshot)
CREATE TABLE calculations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    created_by UUID REFERENCES users(id) NOT NULL,
    
    -- Kalkulations-Parameter (Snapshot!)
    runtime_months INT NOT NULL CHECK (runtime_months IN (24, 36, 48, 60)),
    leasing_factor DECIMAL(5,2) NOT NULL,
    conditions_snapshot JSONB NOT NULL,
    
    -- Referenzen
    ek_offer_reference VARCHAR(255),
    winline_offer_number VARCHAR(255),
    elo_document_id VARCHAR(255),
    
    -- Summen
    ek_total DECIMAL(10,2),
    list_price_total DECIMAL(10,2),
    project_discount_total DECIMAL(10,2),
    max_discount_total DECIMAL(10,2),
    
    -- Status
    status VARCHAR(50) DEFAULT 'draft',
    finalized_at TIMESTAMP,
    
    -- PDF
    pdf_url VARCHAR(500),
    pdf_generated_at TIMESTAMP
);

-- Kalkulations-Positionen
CREATE TABLE calculation_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    calculation_id UUID REFERENCES calculations(id) ON DELETE CASCADE,
    position_order INT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    product_type VARCHAR(10) NOT NULL CHECK (product_type IN ('HW', 'LZ', 'OTHER')),
    quantity INT NOT NULL CHECK (quantity > 0),
    ek_price_per_unit DECIMAL(10,2) NOT NULL CHECK (ek_price_per_unit >= 0),
    ek_total DECIMAL(10,2) NOT NULL,
    list_price DECIMAL(10,2) NOT NULL,
    project_discount_price DECIMAL(10,2) NOT NULL,
    max_discount_price DECIMAL(10,2) NOT NULL,
    winline_article_code VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW()
);

-- Audit-Log
CREATE TABLE audit_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    timestamp TIMESTAMP DEFAULT NOW(),
    user_id UUID REFERENCES users(id),
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50),
    entity_id UUID,
    details JSONB,
    ip_address INET
);

-- Indexes
CREATE INDEX idx_tenants_tenant_id ON tenants(tenant_id);
CREATE INDEX idx_users_tenant ON users(tenant_id);
CREATE INDEX idx_users_entra_id ON users(entra_user_id);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_calculations_created_by ON calculations(created_by);
CREATE INDEX idx_calculations_status ON calculations(status);
CREATE INDEX idx_audit_log_user ON audit_log(user_id);
CREATE INDEX idx_audit_log_timestamp ON audit_log(timestamp DESC);
```

### Multi-Tenant OAuth Flow

```
1. User geht zu /login
   
2. Falls mehrere aktive Tenants:
   → Zeige Tenant-Auswahl
   → User wählt Firma
   
3. Redirect zu Microsoft Login für gewählten Tenant:
   → https://login.microsoftonline.com/{TENANT_ID}/oauth2/v2.0/authorize
   → Mit CLIENT_ID für diesen Tenant

4. User loggt sich ein (bei Microsoft)

5. Microsoft redirected zu /callback?code=XXX&state=TENANT_ID

6. Backend:
   → Liest Tenant aus state
   → Holt Client-Secret für diesen Tenant aus DB
   → Tauscht Code gegen Token (mit Tenant-spezifischen Credentials)
   → Holt User-Info von Microsoft Graph
   
7. Backend prüft/erstellt User in DB:
   → Suche nach (tenant_id, entra_user_id)
   → Falls neu: Erstelle mit role='user'
   → Falls medialine.ag + erster User: role='admin'
   → Sonst: Nutze existierende Rolle

8. Backend erstellt JWT Session-Token

9. Redirect zu Frontend
```

### API-Endpoints

| Method | Endpoint | Description | Auth | Role |
|--------|----------|-------------|------|------|
| **Auth** |
| GET | `/api/auth/tenants` | Liste aktiver Tenants | No | - |
| GET | `/api/auth/login/{tenant_id}` | Start OAuth für Tenant | No | - |
| GET | `/api/auth/callback` | OAuth Callback | No | - |
| POST | `/api/auth/logout` | Logout | Yes | Any |
| GET | `/api/auth/me` | Aktueller User + Rolle | Yes | Any |
| **Tenants** (Admin only) |
| GET | `/api/tenants` | Liste aller Tenants | Yes | Admin |
| POST | `/api/tenants` | Tenant hinzufügen | Yes | Admin |
| PUT | `/api/tenants/{id}` | Tenant aktualisieren | Yes | Admin |
| DELETE | `/api/tenants/{id}` | Tenant löschen (außer primary) | Yes | Admin |
| POST | `/api/tenants/{id}/test` | Tenant-Credentials testen | Yes | Admin |
| **Users** (Admin only) |
| GET | `/api/users` | Liste aller User | Yes | Admin |
| PUT | `/api/users/{id}/role` | Rolle ändern | Yes | Admin |
| PUT | `/api/users/{id}/active` | User aktivieren/deaktivieren | Yes | Admin |
| **Settings** (Admin only) |
| GET | `/api/settings` | Alle Settings | Yes | Admin |
| PUT | `/api/settings/{key}` | Setting aktualisieren | Yes | Admin |
| GET | `/api/settings/history` | Settings-Historie | Yes | Admin |
| **Public Settings** |
| GET | `/api/public-settings` | Aktuelle Konditionen | Yes | Any |
| **Calculations** |
| POST | `/api/calculations` | Neue Kalkulation | Yes | Any |
| GET | `/api/calculations` | Liste (eigene/alle) | Yes | Any |
| GET | `/api/calculations/{id}` | Details | Yes | Owner/Admin |
| PUT | `/api/calculations/{id}` | Aktualisieren | Yes | Owner/Admin |
| DELETE | `/api/calculations/{id}` | Löschen | Yes | Owner/Admin |
| POST | `/api/calculations/{id}/finalize` | Finalisieren | Yes | Owner/Admin |
| GET | `/api/calculations/{id}/pdf` | PDF download | Yes | Owner/Admin |

### Environment-Variablen

```bash
# Primary Tenant (hardcoded in App)
PRIMARY_TENANT_ID=medialine.ag
PRIMARY_CLIENT_ID=xxx
PRIMARY_CLIENT_SECRET=xxx

# Database
DATABASE_URL=postgresql://...

# JWT
JWT_SECRET_KEY=xxx
JWT_ALGORITHM=HS256
JWT_EXPIRATION_HOURS=8

# Encryption (für Tenant-Secrets)
ENCRYPTION_KEY=xxx

# App
REDIRECT_URI=https://mietkalkulator.company.com/api/auth/callback
FRONTEND_URL=https://mietkalkulator.company.com
```

---

## 🔒 Security Considerations

**Daten-Klassifizierung:** 🟡 Internal

### Authentication & Authorization

**Must-Have:**
- [x] **Entra ID SSO:** Multi-Tenant Support
- [x] **JWT Sessions:** HTTP-only cookies
- [x] **App-basierte Rollen:** 
  - Rollen NUR in App-DB
  - Admins vergeben Rollen in UI
  - Backend validiert IMMER
- [x] **Tenant-Isolation:** User sehen nur Daten ihres Tenants
- [x] **Secrets-Encryption:** Tenant Client-Secrets verschlüsselt in DB

### Tenant Security

**Kritisch:**
- Tenant Client-Secrets MÜSSEN verschlüsselt sein
- Separate Encryption-Key (nicht in DB!)
- Primary Tenant kann nicht gelöscht werden
- Tenant-Änderungen loggen

### Role-Management Security

- Nur Admins können Rollen ändern
- Admin kann sich selbst nicht downgraden (UI-Block + Backend-Validation)
- Erste User aus Primary-Tenant wird automatisch Admin
- Rollen-Änderungen werden geloggt
- Email-Notification bei Rollen-Änderung

---

## 🚀 Development Phases

### Phase 1: MVP (8 Wochen)

**Woche 1-2: Multi-Tenant Auth**
- [ ] Projekt-Setup
- [ ] Tenants-Tabelle & Model
- [ ] Primary Tenant aus Environment
- [ ] Multi-Tenant OAuth Flow
- [ ] JWT mit Tenant-Kontext
- [ ] User-Model mit Tenant + Rolle

**Woche 3-4: Rollen & Settings**
- [ ] Role-Check Middleware
- [ ] User-Verwaltung (Admin)
- [ ] Tenant-Verwaltung (Admin)
- [ ] Settings-Management
- [ ] Kalkulations-Logik mit Snapshot

**Woche 5-6: UI**
- [ ] Login mit Tenant-Auswahl
- [ ] Admin-Bereich:
  - Tenant-Verwaltung
  - User-Verwaltung & Rollen
  - Konditionen
  - App-Einstellungen
- [ ] User-Bereich:
  - Kalkulationen erstellen
  - Meine Kalkulationen

**Woche 7: PDF & Polish**
- [ ] PDF-Generierung
- [ ] UI-Verbesserungen
- [ ] Responsive Design

**Woche 8: Testing & Deploy**
- [ ] E2E-Tests mit Multi-Tenant
- [ ] Security-Review
- [ ] Production-Deployment

---

## 📊 Success Metrics

**Business:**
- Zeit pro Kalkulation: < 5 Min
- User-Adoption: 100% nach 6 Wochen
- Admin-Konditions-Änderungen: < 1x/Monat

**Technical:**
- Uptime: > 99.5%
- Response Time P95: < 500ms
- Login-Time: < 3s
- Error Rate: < 0.5%

**Security:**
- Alle Auth-Events geloggt
- Tenant-Secrets verschlüsselt
- 0 Cross-Tenant Data-Leaks

---

## 💬 Key Decisions

### Decision: App-basierte Rollenverwaltung

**Rationale:**
- Flexibler als Group-Mapping
- Keine Entra-Admin-Rechte nötig
- Einfacher für Admins
- UI für Rollen-Verwaltung

### Decision: Multi-Tenant mit Primary

**Rationale:**
- medialine.ag ist Hauptnutzer → hardcoded
- Weitere Firmen können hinzugefügt werden
- Jeder Tenant eigene App-Registration
- Skaliert besser

### Decision: Tenant-Secrets in DB (encrypted)

**Rationale:**
- Dynamisch konfigurierbar
- Kein Deployment für neuen Tenant
- Verschlüsselt für Security

---

**Status:** Planning → Ready for Development
