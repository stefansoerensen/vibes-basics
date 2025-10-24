# Code-Repo Setup - Mietkalkulator

Setup-Anleitung für das separate Code-Repository.

## 📂 Schritt 1: Code-Repo erstellen

```bash
cd ~/Dev
mkdir mietkalkulator
cd mietkalkulator
git init

# README
cat > README.md << 'EOFREADME'
# Mietkalkulator - Implementation

Web-App für Hardware/Software-Mietkalkulationen mit SSO und Admin-Dashboard.

## Documentation
**Requirements:** `~/Projekte/vibes-basics/projects/mietkalkulator`

## Tech-Stack
- Backend: FastAPI + PostgreSQL + Entra ID
- Frontend: React 18 + TypeScript + MSAL
- Hosting: GCP Cloud Run

## Development

```bash
# Backend
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload

# Frontend
cd frontend
npm install
npm run dev
```
EOFREADME

# .gitignore
cat > .gitignore << 'EOFIGNORE'
# Python
__pycache__/
*.pyc
venv/
env/
*.egg-info/
.pytest_cache/

# Environment
.env
.env.local
*.env

# Node
node_modules/
dist/
build/
.next/

# IDEs
.vscode/
.idea/
*.swp

# OS
.DS_Store

# Database
*.db
*.sqlite

# Secrets
secrets/
*.pem
*.key
EOFIGNORE

# Backend-Struktur
mkdir -p backend/app/{models,schemas,api/v1,services,auth,utils,tests}
mkdir -p backend/alembic

# Backend requirements.txt
cat > backend/requirements.txt << 'EOFREQ'
# Core
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
pydantic-settings==2.1.0

# Database
sqlalchemy==2.0.23
psycopg2-binary==2.9.9
alembic==1.12.1

# Auth
msal==1.25.0
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
python-multipart==0.0.6

# PDF & APIs
reportlab==4.0.7
httpx==0.25.2

# Testing
pytest==7.4.3
pytest-asyncio==0.21.1
pytest-cov==4.1.0
EOFREQ

# Frontend-Struktur
mkdir -p frontend/src/{components,services,hooks,types,utils,pages}

# Frontend package.json (basic)
cat > frontend/package.json << 'EOFPKG'
{
  "name": "mietkalkulator-frontend",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "@azure/msal-react": "^2.0.0",
    "@azure/msal-browser": "^3.0.0",
    "@mui/material": "^5.14.0",
    "@emotion/react": "^11.11.0",
    "@emotion/styled": "^11.11.0",
    "react-hook-form": "^7.48.0",
    "zustand": "^4.4.0",
    "axios": "^1.6.0",
    "react-router-dom": "^6.18.0"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "@vitejs/plugin-react": "^4.2.0",
    "typescript": "^5.2.0",
    "vite": "^5.0.0"
  }
}
EOFPKG

# Erster Commit
git add .
git commit -m "Initial commit: Project structure with SSO/Roles setup"
```

## 🔗 Schritt 2: Mit vibes-basics verlinken

```bash
# In vibes-basics README aktualisieren
cd ~/Projekte/vibes-basics/projects/mietkalkulator
# Oben im README.md ergänzen:
# **Code Repository:** `~/Dev/mietkalkulator`
# **GitHub:** https://github.com/username/mietkalkulator (nach Erstellung)
```

## 🔧 Schritt 3: Entra ID Setup (wichtig!)

### Azure Portal Konfiguration

1. **App Registration erstellen**
   - Portal: https://portal.azure.com
   - Azure Active Directory → App registrations → New registration
   - Name: "Mietkalkulator"
   - Redirect URI: `http://localhost:3000/auth/callback` (Development)

2. **API Permissions**
   - Microsoft Graph → Delegated permissions:
     - `User.Read` (Basis-Profil)
     - `GroupMember.Read.All` (Group-Membership)
   - Admin consent gewähren

3. **Client Secret erstellen**
   - Certificates & secrets → New client secret
   - **WICHTIG:** Secret NUR EINMAL sichtbar → kopieren!

4. **Groups erstellen**
   - Azure AD → Groups → New group
   - Names:
     - `Mietkalkulator-Admins`
     - `Mietkalkulator-Users`
   - Members hinzufügen

### Environment-Variablen

```bash
# backend/.env
DATABASE_URL=postgresql://user:pass@localhost:5432/mietkalkulator
SECRET_KEY=generate-strong-secret-key-here

# Entra ID
ENTRA_TENANT_ID=your-tenant-id-from-azure
ENTRA_CLIENT_ID=your-client-id-from-app-registration
ENTRA_CLIENT_SECRET=your-client-secret-created-above
ENTRA_REDIRECT_URI=http://localhost:3000/auth/callback

# Frontend
# frontend/.env
VITE_ENTRA_CLIENT_ID=your-client-id
VITE_ENTRA_TENANT_ID=your-tenant-id
VITE_ENTRA_REDIRECT_URI=http://localhost:3000/auth/callback
VITE_API_URL=http://localhost:8000
```

## 🎯 Schritt 4: Mit Claude Code starten

### System-Prompt bereitstellen

```bash
# Kopiere System-Prompt
cp ~/Projekte/vibes-basics/projects/mietkalkulator/prompts/system-prompt-v2.md \
   ~/Dev/mietkalkulator/SYSTEM_PROMPT.md

# Kopiere Requirements
cp ~/Projekte/vibes-basics/projects/mietkalkulator/README.md \
   ~/Dev/mietkalkulator/PROJECT_REQUIREMENTS.md
```

### Erster Prompt an Claude Code

```markdown
Kontext: Mietkalkulator Web-App mit SSO (Entra ID) und Rollenmanagement

Ich möchte mit Phase 1 starten: Auth & Backend Foundation

Lies zuerst:
- SYSTEM_PROMPT.md (vollständig!)
- PROJECT_REQUIREMENTS.md

Dann erstelle:

1. FastAPI Basis-Setup
   - app/main.py mit FastAPI-App
   - app/config.py mit Pydantic Settings
   - app/database.py mit SQLAlchemy-Setup

2. Database Models (SQLAlchemy)
   - app/models/user.py (mit role: USER/ADMIN)
   - app/models/app_setting.py
   - app/models/settings_history.py
   - app/models/calculation.py
   - app/models/calculation_item.py
   - app/models/audit_log.py

3. Pydantic Schemas
   - app/schemas/user.py
   - app/schemas/settings.py
   - app/schemas/calculation.py

4. Auth-Setup
   - app/auth/entra.py (Entra ID Integration mit msal)
   - app/auth/jwt.py (JWT-Token-Management)
   - app/dependencies.py (get_current_user, require_role)

5. Settings-Service (KRITISCH!)
   - app/services/settings_service.py
   - Mit Cache, get_setting(), update_setting()
   - History-Logging!

6. Alembic Migration
   - Initial Migration mit allen Tabellen
   - Seed-Data für app_settings (Default-Werte)

WICHTIG:
- Settings als Snapshot in Kalkulationen!
- RBAC in allen Endpoints!
- History für Settings-Änderungen!

Fang mit 1-3 an, dann besprechen wir vor Auth-Setup weiter.
```

## 📋 Schritt 5: VSCode Multi-Root Workspace (Optional)

```bash
# Im Home-Verzeichnis
cat > ~/mietkalkulator.code-workspace << 'EOFWS'
{
  "folders": [
    {
      "name": "📚 Docs (vibes-basics)",
      "path": "Projekte/vibes-basics/projects/mietkalkulator"
    },
    {
      "name": "💻 Code (Implementation)",
      "path": "Dev/mietkalkulator"
    }
  ],
  "settings": {
    "python.defaultInterpreterPath": "${workspaceFolder:💻 Code (Implementation)}/backend/venv/bin/python",
    "files.exclude": {
      "**/__pycache__": true,
      "**/node_modules": true
    }
  },
  "extensions": {
    "recommendations": [
      "ms-python.python",
      "dbaeumer.vscode-eslint",
      "esbenp.prettier-vscode",
      "ms-azuretools.vscode-docker"
    ]
  }
}
EOFWS

# Öffnen
code ~/mietkalkulator.code-workspace
```

## ✅ Checkliste

Nach Setup:
- [ ] Code-Repo erstellt (`~/Dev/mietkalkulator`)
- [ ] Git initialisiert, erster Commit
- [ ] Basis-Struktur (backend/, frontend/)
- [ ] .gitignore konfiguriert
- [ ] Entra ID App Registration erstellt
- [ ] Groups erstellt (Admins, Users)
- [ ] .env Dateien angelegt (mit Entra-Credentials)
- [ ] System-Prompt kopiert
- [ ] Verlinkung dokumentiert
- [ ] Bereit für Claude Code! 🚀

---

**Nächster Schritt:** Backend-Entwicklung starten mit Claude Code!
