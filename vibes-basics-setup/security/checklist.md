# Security Checklist für App-Entwicklung

Nutze diese Checklist für jedes Projekt um sicherzustellen, dass grundlegende Sicherheitsaspekte abgedeckt sind.

## 🔒 Phase 1: Anforderungsanalyse & Design

### Threat Modeling
- [ ] Welche sensiblen Daten werden verarbeitet?
- [ ] Wer hat Zugriff auf die App? (intern/extern)
- [ ] Welche externen Services/APIs werden genutzt?
- [ ] Gibt es Compliance-Anforderungen? (GDPR, ISO, etc.)
- [ ] Welche sind die größten Sicherheitsrisiken für diese App?

### Access Control Design
- [ ] Braucht die App Authentifizierung?
- [ ] Werden verschiedene User-Rollen benötigt?
- [ ] Principle of Least Privilege umgesetzt?
- [ ] Session-Management geplant?

### Data Security Design
- [ ] Welche Daten müssen verschlüsselt werden?
- [ ] Wo werden Secrets gespeichert?
- [ ] Backup-Strategie definiert?
- [ ] Data Retention Policy klar?

---

## 🛡️ Phase 2: Entwicklung

### Input-Validierung
- [ ] **ALLE** User-Inputs validiert (Frontend UND Backend)
- [ ] Whitelist-Approach statt Blacklist
- [ ] Längen-Limits für Strings definiert
- [ ] Numeric Inputs auf Range geprüft
- [ ] File-Uploads validiert (Typ, Größe, Inhalt)
- [ ] Keine `eval()` oder ähnliche gefährliche Funktionen

**Beispiel Python:**
```python
from pydantic import BaseModel, validator

class UserInput(BaseModel):
    username: str
    age: int
    
    @validator('username')
    def username_validation(cls, v):
        if not v.isalnum() or len(v) > 50:
            raise ValueError('Invalid username')
        return v
    
    @validator('age')
    def age_validation(cls, v):
        if v < 0 or v > 150:
            raise ValueError('Invalid age')
        return v
```

### SQL-Injection Prevention
- [ ] Prepared Statements / Parameterized Queries genutzt
- [ ] ORM (SQLAlchemy, Django ORM) mit Parameterisierung
- [ ] **NIEMALS** String-Konkatenation für SQL-Queries
- [ ] Database-User mit minimalen Rechten

**Beispiel mit SQLAlchemy:**
```python
# ✅ Sicher
session.query(User).filter(User.username == user_input).first()

# ❌ NICHT sicher
session.execute(f"SELECT * FROM users WHERE username = '{user_input}'")
```

### XSS (Cross-Site-Scripting) Prevention
- [ ] Output Encoding für alle User-Generierten Inhalte
- [ ] Content Security Policy (CSP) Headers gesetzt
- [ ] Template Engine mit Auto-Escaping (Jinja2, React)
- [ ] Keine `innerHTML` mit unvalidiertem Content

### Authentication & Authorization
- [ ] Passwörter mit bcrypt/argon2 gehasht (NIEMALS plain text)
- [ ] Multi-Factor Authentication erwogen?
- [ ] Session-Timeout implementiert
- [ ] Sichere Session-IDs (kryptographisch zufällig)
- [ ] Authorization-Checks in jeder relevanten Funktion
- [ ] JWT Tokens: Signatur validiert, Expiration geprüft

**Beispiel Python (bcrypt):**
```python
import bcrypt

# Passwort hashen
hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())

# Passwort prüfen
if bcrypt.checkpw(user_input.encode('utf-8'), stored_hash):
    # Login erfolgreich
```

### Secrets Management
- [ ] **KEINE** Secrets im Code (API-Keys, Passwords, Tokens)
- [ ] Environment-Variablen genutzt (.env Dateien)
- [ ] `.env` in `.gitignore`
- [ ] `.env.example` mit Dummy-Werten im Repo
- [ ] Produktions-Secrets in Vault/Secrets-Manager
- [ ] Secrets rotiert nach Deployment

**Beispiel .env:**
```bash
# .env (NICHT committen!)
DATABASE_URL=postgresql://user:password@localhost/dbname
API_KEY=sk-real-api-key-here

# .env.example (committen!)
DATABASE_URL=postgresql://user:password@localhost/dbname
API_KEY=your-api-key-here
```

### CSRF Protection
- [ ] CSRF-Tokens für State-Changing Requests
- [ ] SameSite Cookies gesetzt
- [ ] Referer-Header geprüft (zusätzlich)

### API Security
- [ ] Rate Limiting implementiert
- [ ] API-Keys rotierbar
- [ ] HTTPS erzwungen (kein HTTP)
- [ ] CORS korrekt konfiguriert
- [ ] Input-Size-Limits gesetzt
- [ ] Timeout für externe API-Calls

### Logging & Monitoring
- [ ] Security-Events geloggt (Login-Versuche, Failed Auth)
- [ ] **KEINE** Secrets in Logs
- [ ] **KEINE** Passwörter/Tokens in Logs
- [ ] Logging-Level production-ready (INFO statt DEBUG)
- [ ] Log-Rotation aktiviert

**Beispiel Python:**
```python
import logging

logger = logging.getLogger(__name__)

# ✅ Gut
logger.info(f"Login attempt for user: {username}")

# ❌ NIEMALS
logger.info(f"User logged in with password: {password}")
```

### Error Handling
- [ ] Keine Stack-Traces in Production an User
- [ ] Generic Error Messages für User
- [ ] Detaillierte Errors nur in Server-Logs
- [ ] Keine Datenbankstruktur in Error-Messages preisgeben

---

## 📦 Phase 3: Dependencies & Packages

### Package Security
- [ ] Nur Packages von vertrauenswürdigen Quellen (PyPI, npm)
- [ ] Packages auf bekannte Vulnerabilities geprüft
- [ ] Tools: `safety` (Python), `npm audit` (Node.js)
- [ ] Regelmäßige Dependency-Updates eingeplant
- [ ] Lock-Files committet (requirements.txt, package-lock.json)
- [ ] Minimale Anzahl Dependencies (weniger Attack Surface)

**Beispiel Check:**
```bash
# Python
pip install safety
safety check

# Node.js
npm audit
npm audit fix
```

### Supply Chain Attacks
- [ ] Package-Hashes verifiziert (wo möglich)
- [ ] Keine Packages von unbekannten Autoren
- [ ] Packages mit aktiver Maintenance gewählt
- [ ] Große Community als Indikator
- [ ] Typosquatting-Risiko beachtet (richtige Package-Namen)

---

## 🚀 Phase 4: Deployment

### Infrastructure Security
- [ ] HTTPS/TLS aktiviert (Let's Encrypt)
- [ ] Firewall-Regeln definiert
- [ ] Nur notwendige Ports offen
- [ ] SSH-Key Authentication (keine Passwörter)
- [ ] Regelmäßige OS-Security-Updates
- [ ] Nicht als Root laufen

### Container Security (Docker)
- [ ] Official/Verified Base Images genutzt
- [ ] Multi-Stage Builds (minimale finale Images)
- [ ] Non-Root User im Container
- [ ] `.dockerignore` für Secrets
- [ ] Regelmäßige Base-Image Updates
- [ ] Container-Scanning (Trivy, Clair)

**Beispiel Dockerfile:**
```dockerfile
FROM python:3.11-slim

# Non-root user
RUN useradd -m -u 1000 appuser
USER appuser

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

CMD ["python", "app.py"]
```

### Environment Separation
- [ ] Dev, Staging, Production getrennt
- [ ] Verschiedene Secrets pro Environment
- [ ] Production nicht direkt von Dev-Machine erreichbar
- [ ] Deployment über CI/CD Pipeline

### Backup & Recovery
- [ ] Backup-Strategie dokumentiert
- [ ] Regelmäßige Backups getestet (Recovery-Test)
- [ ] Backups verschlüsselt
- [ ] Off-Site Backup vorhanden

---

## 🔍 Phase 5: Testing & Review

### Security Testing
- [ ] Penetration Testing (manuell oder Tool-basiert)
- [ ] OWASP Top 10 durchgegangen
- [ ] Automated Security Scanning (SAST/DAST)
- [ ] Dependency-Scanning in CI/CD

### Code Review
- [ ] Security-fokussiertes Code Review
- [ ] 4-Augen-Prinzip für kritische Bereiche
- [ ] Security-Checklist Teil des Review-Prozesses

### Incident Response
- [ ] Incident-Response-Plan dokumentiert
- [ ] Verantwortlichkeiten geklärt
- [ ] Kommunikationswege definiert
- [ ] Rollback-Strategie vorhanden

---

## ⚠️ Kritische Vibe-Coding Risiken

### Self-Sabotage durch LLM
- [ ] **IMMER** generierten Code reviewen (nicht blind vertrauen)
- [ ] Outputs auf versteckte Backdoors prüfen
- [ ] Bei Code von unbekannten Quellen: Extra-Vorsicht

### Prompt Injection
- [ ] Wenn User-Input in LLM-Prompts: Sanitation!
- [ ] System-Prompts und User-Input klar trennen
- [ ] Keine kritischen Operationen durch LLM-Output triggern

### Over-Reliance
- [ ] Security-kritische Entscheidungen NICHT LLM überlassen
- [ ] Menschliche Expertise für finale Security-Reviews

---

## 📋 Pre-Deployment Final Check

### Kritische Items (MUST-HAVE)
- [ ] Keine Secrets im Code Repository
- [ ] Alle Inputs validiert
- [ ] Authentication & Authorization funktioniert
- [ ] HTTPS aktiviert
- [ ] Error Handling für alle kritischen Pfade
- [ ] Logging ohne Secrets
- [ ] Database Backups konfiguriert
- [ ] Monitoring funktioniert

### Nice-to-Have (Verbesserungen)
- [ ] Rate Limiting für APIs
- [ ] WAF (Web Application Firewall)
- [ ] Intrusion Detection System
- [ ] Security Headers (CSP, HSTS, X-Frame-Options)

---

## 🆘 Incident Response

### Bei Security-Incident:
1. **Sofort:** Betroffene Systeme isolieren
2. **Analysieren:** Was ist passiert? Welche Daten betroffen?
3. **Kommunizieren:** Stakeholder informieren
4. **Remediate:** Schwachstelle fixen
5. **Dokumentieren:** Post-Mortem für Learnings
6. **Verbessern:** Prozesse anpassen

---

## 📚 Weiterführende Ressourcen

- OWASP Top 10: https://owasp.org/www-project-top-ten/
- OWASP Cheat Sheets: https://cheatsheetseries.owasp.org/
- CWE Top 25: https://cwe.mitre.org/top25/
- Security-Headers: https://securityheaders.com/

---

**Wichtig:** Diese Checklist ist ein Minimum. Je nach App-Typ und Daten-Sensibilität können zusätzliche Maßnahmen nötig sein.
