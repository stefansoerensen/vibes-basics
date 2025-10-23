# Deployment Strategien für kleine Unternehmens-Apps

Praktische Deployment-Optionen für intern entwickelte Apps mit Claude Code.

## 🎯 Deployment-Entscheidungsbaum

```
Ist es eine interne App für < 50 User?
├─ Ja: Einfaches Deployment (Docker + Cloud Run / Heroku)
└─ Nein: Braucht die App 99.9% Uptime?
    ├─ Ja: Kubernetes / Cloud-Native
    └─ Nein: Docker + Cloud VM
```

---

## 📦 Option 1: Lightweight (Empfohlen für Start)

**Ideal für:**
- Interne Tools
- PoCs und MVPs
- < 50 User
- Unkritische Apps

### Tech-Stack
- **Containerization:** Docker
- **Hosting:** Cloud Run (GCP) / Cloud Functions / Heroku
- **Database:** Managed DB (Cloud SQL, Heroku Postgres)
- **CI/CD:** GitHub Actions (kostenlos)

### Setup-Schritte

#### 1. Dockerize deine App

**Dockerfile (Python/FastAPI Beispiel):**
```dockerfile
FROM python:3.11-slim

# Non-root user für Sicherheit
RUN useradd -m -u 1000 appuser
WORKDIR /app

# Dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# App-Code
COPY --chown=appuser:appuser . .
USER appuser

# Port und Startup
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

**docker-compose.yml (für lokale Entwicklung):**
```yaml
version: '3.8'

services:
  app:
    build: .
    ports:
      - "8000:8000"
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - API_KEY=${API_KEY}
    env_file:
      - .env
    depends_on:
      - db
  
  db:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: appdb
      POSTGRES_USER: appuser
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

volumes:
  postgres_data:
```

#### 2. Cloud Run Deployment (GCP)

**Warum Cloud Run:**
- ✅ Auto-Scaling (0 bis N Instanzen)
- ✅ Pay-per-use (nur für Requests zahlen)
- ✅ HTTPS automatisch
- ✅ Einfaches Setup

**Deploy-Befehle:**
```bash
# Authentifizierung
gcloud auth login

# Docker Image bauen und pushen
gcloud builds submit --tag gcr.io/PROJECT_ID/app-name

# Auf Cloud Run deployen
gcloud run deploy app-name \
  --image gcr.io/PROJECT_ID/app-name \
  --platform managed \
  --region europe-west1 \
  --allow-unauthenticated \
  --set-env-vars DATABASE_URL="..." \
  --max-instances 10
```

**GitHub Actions CI/CD:**
```yaml
# .github/workflows/deploy.yml
name: Deploy to Cloud Run

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - id: 'auth'
      uses: 'google-github-actions/auth@v1'
      with:
        credentials_json: '${{ secrets.GCP_CREDENTIALS }}'
    
    - name: 'Set up Cloud SDK'
      uses: 'google-github-actions/setup-gcloud@v1'
    
    - name: 'Build and Push'
      run: |
        gcloud builds submit --tag gcr.io/${{ secrets.GCP_PROJECT }}/app-name
    
    - name: 'Deploy to Cloud Run'
      run: |
        gcloud run deploy app-name \
          --image gcr.io/${{ secrets.GCP_PROJECT }}/app-name \
          --platform managed \
          --region europe-west1
```

#### 3. Environment Variables & Secrets

**Niemals im Code:**
```python
# ❌ NICHT so
api_key = "sk-prod-12345"
```

**Mit Environment-Variablen:**
```python
# ✅ Richtig
import os
api_key = os.getenv("API_KEY")
if not api_key:
    raise ValueError("API_KEY nicht gesetzt!")
```

**Secret Management:**
- Cloud Run: Nutze Secret Manager
- Heroku: Config Vars in Dashboard
- Lokal: `.env` Datei (in `.gitignore`!)

---

## 🚀 Option 2: Mid-Level (für wachsende Apps)

**Ideal für:**
- 50-500 User
- Mehrere Services
- Mehr Control gewünscht

### Tech-Stack
- **Containerization:** Docker Compose
- **Hosting:** Cloud VM (GCP Compute Engine, AWS EC2)
- **Orchestration:** Docker Compose oder einfaches Kubernetes
- **Database:** Managed DB
- **Monitoring:** Prometheus + Grafana
- **CI/CD:** GitLab CI oder GitHub Actions

### Setup

#### Docker Compose Production
```yaml
version: '3.8'

services:
  app:
    image: your-registry/app:latest
    restart: always
    ports:
      - "8000:8000"
    environment:
      - DATABASE_URL=${DATABASE_URL}
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
  
  nginx:
    image: nginx:alpine
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - app
  
  prometheus:
    image: prom/prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
  
  grafana:
    image: grafana/grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=${GRAFANA_PASSWORD}
    volumes:
      - grafana_data:/var/lib/grafana

volumes:
  prometheus_data:
  grafana_data:
```

#### Nginx Reverse Proxy
```nginx
# nginx.conf
http {
    upstream app {
        server app:8000;
    }
    
    server {
        listen 80;
        server_name your-domain.com;
        
        # HTTPS Redirect
        return 301 https://$server_name$request_uri;
    }
    
    server {
        listen 443 ssl http2;
        server_name your-domain.com;
        
        ssl_certificate /etc/nginx/ssl/cert.pem;
        ssl_certificate_key /etc/nginx/ssl/key.pem;
        
        # Security Headers
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header X-XSS-Protection "1; mode=block" always;
        
        # Rate Limiting
        limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
        
        location / {
            limit_req zone=api burst=20 nodelay;
            proxy_pass http://app;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        }
    }
}
```

---

## 🏢 Option 3: Enterprise (für kritische Apps)

**Ideal für:**
- > 500 User
- Mission-Critical Apps
- Multi-Region
- Compliance-Requirements

### Tech-Stack
- **Orchestration:** Kubernetes (GKE, EKS, AKS)
- **Service Mesh:** Istio (optional)
- **Observability:** ELK/EFK Stack, Datadog
- **CI/CD:** Jenkins, GitLab CI, ArgoCD

(Details zu Kubernetes würden den Rahmen sprengen - empfehle externer Guide)

---

## 🔧 Environment Management

### Standard-Environments

**1. Development (Local)**
- Docker Compose
- SQLite oder lokale PostgreSQL
- Hot-Reload aktiviert
- Debug-Logs

**2. Staging**
- Cloud-Deployment (identisch zu Production)
- Separate DB (Kopie von Production-Schema)
- Testing-Ground für neue Features
- Monitoring wie Production

**3. Production**
- Cloud-Deployment
- Production DB (Managed)
- Monitoring + Alerting
- Auto-Scaling
- Backups

### Environment-Config

**config.py:**
```python
import os
from enum import Enum

class Environment(Enum):
    DEVELOPMENT = "dev"
    STAGING = "staging"
    PRODUCTION = "prod"

def get_config():
    env = os.getenv("ENV", "dev")
    
    configs = {
        "dev": DevelopmentConfig,
        "staging": StagingConfig,
        "prod": ProductionConfig
    }
    
    return configs[env]()

class Config:
    """Base Config"""
    SECRET_KEY = os.getenv("SECRET_KEY")
    DATABASE_URL = os.getenv("DATABASE_URL")

class DevelopmentConfig(Config):
    DEBUG = True
    LOG_LEVEL = "DEBUG"

class StagingConfig(Config):
    DEBUG = False
    LOG_LEVEL = "INFO"

class ProductionConfig(Config):
    DEBUG = False
    LOG_LEVEL = "WARNING"
```

---

## 📊 Monitoring & Logging

### Logging Best Practices

**Strukturiertes Logging:**
```python
import logging
import json

class JSONFormatter(logging.Formatter):
    def format(self, record):
        log_obj = {
            "timestamp": self.formatTime(record),
            "level": record.levelname,
            "message": record.getMessage(),
            "module": record.module,
            "function": record.funcName
        }
        return json.dumps(log_obj)

# Setup
logger = logging.getLogger(__name__)
handler = logging.StreamHandler()
handler.setFormatter(JSONFormatter())
logger.addHandler(handler)
logger.setLevel(logging.INFO)

# Nutzung
logger.info("User login", extra={"user_id": 123})
```

### Monitoring-Metriken

**Essential Metrics:**
- Request Rate (req/s)
- Error Rate (%)
- Response Time (P50, P95, P99)
- Database Connection Pool
- Memory/CPU Usage

**Health-Check Endpoint:**
```python
from fastapi import FastAPI

app = FastAPI()

@app.get("/health")
async def health_check():
    # DB-Check
    db_healthy = await check_database()
    
    return {
        "status": "healthy" if db_healthy else "unhealthy",
        "database": "connected" if db_healthy else "disconnected",
        "version": "1.0.0"
    }
```

### Alerting

**Kritische Alerts:**
- Error Rate > 5%
- Response Time P95 > 2s
- Health Check failed
- Disk Space > 80%
- Database Connections > 90%

**Notification Channels:**
- Slack/Teams
- PagerDuty (für Critical)
- Email (für Warnings)

---

## 🔄 Deployment Workflow

### Standard-Workflow

```
1. Feature-Development (Local)
   └─> Tests lokal laufen lassen
   
2. Push to Feature-Branch
   └─> CI runs Tests
   
3. Pull Request
   └─> Code Review
   └─> Automated Tests
   └─> Security Scan
   
4. Merge to Main
   └─> Deploy to Staging
   └─> Smoke Tests
   
5. Manual Approval
   └─> Deploy to Production
   └─> Monitor for Issues
   
6. Rollback (falls nötig)
```

### Blue-Green Deployment

```
[Production - Blue (v1.0)]  <-- 100% Traffic
[Staging - Green (v1.1)]    <-- 0% Traffic

Deploy v1.1 to Green
Test Green
Switch 10% Traffic to Green
Monitor
Switch 100% Traffic to Green
Blue becomes new Staging
```

---

## 💾 Backup & Recovery

### Database Backups

**Automatisierte Backups:**
```bash
#!/bin/bash
# backup.sh

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups"

# PostgreSQL Backup
pg_dump $DATABASE_URL > $BACKUP_DIR/backup_$DATE.sql

# Alte Backups löschen (> 30 Tage)
find $BACKUP_DIR -name "backup_*.sql" -mtime +30 -delete

# Upload to Cloud Storage
gsutil cp $BACKUP_DIR/backup_$DATE.sql gs://your-bucket/backups/
```

**Cron-Job (täglich):**
```cron
0 2 * * * /path/to/backup.sh
```

### Disaster Recovery

**Recovery-Plan dokumentieren:**
1. Backup-Location identifizieren
2. Neue Instanz provisionieren
3. Datenbank wiederherstellen
4. App deployen
5. DNS umstellen
6. Smoke Tests

**RTO/RPO definieren:**
- RTO (Recovery Time Objective): Max 4 Stunden
- RPO (Recovery Point Objective): Max 24 Stunden Datenverlust

---

## 📋 Pre-Deployment Checklist

- [ ] Tests passed (Unit, Integration)
- [ ] Security Scan passed
- [ ] Environment-Variablen konfiguriert
- [ ] Database Migrations getestet
- [ ] Monitoring aktiviert
- [ ] Backups laufen
- [ ] Rollback-Plan dokumentiert
- [ ] Team informiert
- [ ] Staging-Deployment erfolgreich

---

## 🔗 Weiterführende Ressourcen

- [The Twelve-Factor App](https://12factor.net/) - Best Practices
- [Google Cloud Run Docs](https://cloud.google.com/run/docs)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
