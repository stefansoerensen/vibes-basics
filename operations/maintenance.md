# Operations & Maintenance Guide

Leitfaden für die laufende Pflege von deployed Komponenten.

---

## 🔄 Dependency Management

### Automatisierte Vulnerability Scanning

**Tools-Setup für kontinuierliche Überwachung:**

#### Python / FastAPI

```yaml
# .github/workflows/security-scan.yml
name: Security Scan

on:
  schedule:
    - cron: '0 8 * * 1'  # Jeden Montag um 8 Uhr
  push:
    branches: [main]
  pull_request:

jobs:
  dependency-check:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    # 1. Safety - prüft bekannte Vulnerabilities
    - name: Install Safety
      run: pip install safety
    
    - name: Check dependencies
      run: |
        pip install -r requirements.txt
        safety check --json --output safety-report.json
      continue-on-error: true
    
    # 2. Bandit - SAST für Python
    - name: Run Bandit
      run: |
        pip install bandit
        bandit -r . -f json -o bandit-report.json
      continue-on-error: true
    
    # 3. Upload Reports
    - name: Upload Security Reports
      uses: actions/upload-artifact@v3
      with:
        name: security-reports
        path: |
          safety-report.json
          bandit-report.json
    
    # 4. Dependabot alerts prüfen
    - name: Check Dependabot Alerts
      run: gh api repos/${{ github.repository }}/dependabot/alerts
      env:
        GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  # Alternative: Snyk
  snyk-scan:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - name: Run Snyk
      uses: snyk/actions/python@master
      env:
        SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
      with:
        args: --severity-threshold=high
```

#### Node.js / React

```yaml
# .github/workflows/npm-audit.yml
name: NPM Security Audit

on:
  schedule:
    - cron: '0 8 * * 1'
  push:
    branches: [main]

jobs:
  audit:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    - uses: actions/setup-node@v3
      with:
        node-version: '18'
    
    # NPM Audit
    - name: NPM Audit
      run: |
        npm audit --json > npm-audit.json
        npm audit --audit-level=moderate
      continue-on-error: true
    
    # Upload Report
    - name: Upload Audit Report
      uses: actions/upload-artifact@v3
      with:
        name: npm-audit-report
        path: npm-audit.json
```

### Dependency Update-Strategie

**Kategorien:**

#### 1. Critical Security Updates (SOFORT)
```bash
# Beispiel: PostgreSQL-Treiber hat Critical CVE
# Action: Innerhalb 24h patchen

# 1. Test in Development
pip install --upgrade psycopg2-binary==2.9.9
pytest

# 2. Deploy to Staging
# 3. Smoke Tests
# 4. Deploy to Production (mit Rollback-Plan)
```

**Checklist:**
- [ ] Update in requirements.txt
- [ ] Tests laufen durch
- [ ] Staging-Deployment
- [ ] Smoke Tests
- [ ] Production-Deployment
- [ ] Monitoring prüfen (15 Min)
- [ ] Rollback-Plan bereit

#### 2. High Severity Updates (innerhalb 1 Woche)
```bash
# Beispiel: FastAPI hat High Severity Bug
# Action: Innerhalb 7 Tagen patchen

# 1. Issue erstellen
# 2. Branch erstellen
# 3. Update + Tests
# 4. PR + Review
# 5. Deploy
```

#### 3. Minor Updates (monatlich)
```bash
# Beispiel: Dependencies updates ohne Security-Issues
# Action: Monatlicher Maintenance-Cycle

# 1. Alle Updates sammeln
pip list --outdated

# 2. Batch-Update in Dev
pip install --upgrade package1 package2 ...

# 3. Umfangreiche Tests
# 4. Staging-Deploy
# 5. Production-Deploy (mit größerem Zeitfenster)
```

#### 4. Major Version Updates (geplant)
```bash
# Beispiel: Python 3.11 → 3.12, React 17 → 18
# Action: Geplante Migration mit Test-Phase

# 1. Breaking Changes dokumentieren
# 2. Migration-Plan erstellen
# 3. Feature-Branch
# 4. Anpassungen + Tests
# 5. Extended Staging-Phase (2 Wochen)
# 6. Production-Migration
```

---

## 🐘 PostgreSQL Maintenance

### Regelmäßige Tasks

```bash
# maintenance.sh - Weekly Cronjob
#!/bin/bash

DB_NAME="mietkalkulator"
BACKUP_DIR="/backups"
LOG_FILE="/var/log/db-maintenance.log"

echo "$(date): Starting maintenance" >> $LOG_FILE

# 1. VACUUM ANALYZE (Performance)
echo "Running VACUUM ANALYZE..." >> $LOG_FILE
psql -U postgres -d $DB_NAME -c "VACUUM ANALYZE;" >> $LOG_FILE 2>&1

# 2. Reindex (monatlich, nur Sonntags)
if [ $(date +%u) -eq 7 ]; then
    echo "Running REINDEX..." >> $LOG_FILE
    psql -U postgres -d $DB_NAME -c "REINDEX DATABASE $DB_NAME;" >> $LOG_FILE 2>&1
fi

# 3. Check for bloat
echo "Checking table bloat..." >> $LOG_FILE
psql -U postgres -d $DB_NAME << EOF >> $LOG_FILE
SELECT
  schemaname, tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename) - pg_relation_size(schemaname||'.'||tablename)) AS external_size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC
LIMIT 10;
EOF

# 4. Check slow queries (>1s)
echo "Checking slow queries..." >> $LOG_FILE
psql -U postgres -d $DB_NAME << EOF >> $LOG_FILE
SELECT
  query,
  calls,
  total_exec_time / 1000 as total_time_sec,
  mean_exec_time / 1000 as avg_time_sec
FROM pg_stat_statements
WHERE mean_exec_time > 1000
ORDER BY mean_exec_time DESC
LIMIT 10;
EOF

# 5. Connection Stats
echo "Connection stats..." >> $LOG_FILE
psql -U postgres -d $DB_NAME -c "SELECT count(*) as connections, state FROM pg_stat_activity GROUP BY state;" >> $LOG_FILE

echo "$(date): Maintenance completed" >> $LOG_FILE
```

**Crontab-Eintrag:**
```bash
# Jeden Sonntag um 3 Uhr morgens
0 3 * * 0 /opt/scripts/maintenance.sh
```

### PostgreSQL Version Updates

**Update-Strategie (z.B. PostgreSQL 15 → 16):**

```bash
# 1. Read Release Notes
# https://www.postgresql.org/docs/16/release-16.html

# 2. Test in Development
docker run -d --name postgres16-test \
  -e POSTGRES_PASSWORD=test \
  postgres:16

# 3. Dump von Production
pg_dump -h prod-db -U postgres -d mietkalkulator -F c -f backup.dump

# 4. Restore in Test-DB
pg_restore -h localhost -U postgres -d mietkalkulator backup.dump

# 5. Compatibility-Tests
pytest tests/

# 6. Performance-Tests
pgbench -i -s 50 mietkalkulator
pgbench -c 10 -j 2 -t 1000 mietkalkulator

# 7. Staging-Deployment
# 8. Production-Maintenance-Window (z.B. Sonntag 2-4 Uhr)

# Rollback-Plan:
# - Backup vor Update
# - Alte Version ready to start
# - DNS-Switch möglich
```

---

## 📦 Container Image Updates

### Base Image Security Scanning

```yaml
# .github/workflows/container-scan.yml
name: Container Security Scan

on:
  schedule:
    - cron: '0 9 * * *'  # Täglich um 9 Uhr
  push:
    paths:
      - 'Dockerfile'
      - '.dockerignore'

jobs:
  scan:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    # Build image
    - name: Build Docker Image
      run: docker build -t myapp:latest .
    
    # Trivy Scan
    - name: Run Trivy Scanner
      uses: aquasecurity/trivy-action@master
      with:
        image-ref: 'myapp:latest'
        format: 'sarif'
        output: 'trivy-results.sarif'
        severity: 'CRITICAL,HIGH'
    
    # Upload zu GitHub Security
    - name: Upload Trivy Results
      uses: github/codeql-action/upload-sarif@v2
      with:
        sarif_file: 'trivy-results.sarif'
    
    # Fail bei Critical Vulnerabilities
    - name: Check for Critical Issues
      run: |
        docker run --rm \
          -v /var/run/docker.sock:/var/run/docker.sock \
          aquasec/trivy image --severity CRITICAL --exit-code 1 myapp:latest
```

### Image Update-Workflow

```dockerfile
# Dockerfile mit Versions-Pinning
FROM python:3.11.9-slim  # Nicht 'latest'!

# Specific Version installieren
RUN pip install --no-cache-dir \
    fastapi==0.109.0 \
    uvicorn==0.27.0 \
    sqlalchemy==2.0.25

# Rest des Builds...
```

**Update-Prozess:**

```bash
# 1. Check for new base image
docker pull python:3.11.9-slim
docker image inspect python:3.11.9-slim | grep -i "created"

# 2. Update Dockerfile
sed -i 's/python:3.11.8-slim/python:3.11.9-slim/' Dockerfile

# 3. Build + Test
docker build -t myapp:test .
docker run --rm myapp:test pytest

# 4. Scan
trivy image myapp:test

# 5. Deploy to Staging
docker tag myapp:test gcr.io/project/myapp:staging
docker push gcr.io/project/myapp:staging

# 6. Production (nach Validation)
docker tag myapp:test gcr.io/project/myapp:latest
docker push gcr.io/project/myapp:latest
```

---

## 🔍 Code Reviews & Security Audits

### Periodic Security Reviews

**Quarterly (Vierteljährlich):**

#### Q1, Q2, Q3, Q4 Checklist

```markdown
# Security Audit Q1 2025

**Datum:** 2025-01-15
**Reviewer:** Stefan Soerensen
**Scope:** Mietkalkulator App

## 1. Dependency Review

- [ ] Alle Dependencies auf neueste sichere Version?
- [ ] Bekannte CVEs in Dependencies?
  - `safety check` laufen lassen
  - `npm audit` laufen lassen
  - GitHub Dependabot-Alerts prüfen
- [ ] Deprecated Packages ersetzen?

**Findings:**
- [X] FastAPI 0.108 → 0.109 (Security Fix)
- [ ] SQLAlchemy 2.0.23 → 2.0.25 (Minor Update)

**Actions:**
- Create issue: "Update FastAPI to 0.109" (Priority: High)
- Schedule: Update in Sprint 23

## 2. Access Control Review

- [ ] User-Rollen noch aktuell?
- [ ] Gibt es User mit zu vielen Rechten?
- [ ] Inactive User deaktiviert?
- [ ] Admin-Liste reviewed?

**Findings:**
- 3 inactive Users (last login > 6 months)

**Actions:**
- Deactivate inactive users
- Review mit HR: Sind die Leute noch im Unternehmen?

## 3. Secrets & Credentials

- [ ] Secrets rotiert? (Empfehlung: alle 90 Tage)
- [ ] Keine Secrets in Logs?
- [ ] Encryption-Keys aktuell?
- [ ] API-Keys mit minimalen Permissions?

**Findings:**
- Database Password seit 8 Monaten nicht rotiert

**Actions:**
- Schedule DB password rotation (Maintenance-Window)

## 4. Code Review (Sample)

- [ ] SQL-Injection Risks?
- [ ] XSS Vulnerabilities?
- [ ] Unsafe Deserialization?
- [ ] Hardcoded Secrets? (git log review)

**Findings:**
- No critical issues

## 5. Infrastructure Review

- [ ] OS-Updates auf Servern?
- [ ] PostgreSQL Version aktuell?
- [ ] TLS-Certificates validity?
- [ ] Firewall-Rules still appropriate?

**Findings:**
- PostgreSQL 15.3 → 15.5 available (minor update)
- TLS Cert expires in 45 days (auto-renew via certbot OK)

## 6. Incident Response

- [ ] Incident-Response-Plan aktuell?
- [ ] Kontakt-Infos up-to-date?
- [ ] Backup-Restores getestet (letzte 3 Monate)?

**Findings:**
- Backup-Restore-Test OK (letzter Test: 2024-12-15)

## 7. Monitoring & Alerts

- [ ] Alerts funktionieren? (Test senden)
- [ ] False-Positive Rate OK?
- [ ] Neue Alerts nötig?

**Findings:**
- 2 Alerts mit hoher False-Positive-Rate
- Missing: Alert für Tenant-Secret-Decryption-Failures

**Actions:**
- Tune alert thresholds
- Add new alert for crypto failures

---

**Overall Status:** 🟢 Good

**High-Priority Actions:**
1. Update FastAPI (Security)
2. Rotate DB password
3. Deactivate inactive users

**Sign-Off:** Stefan Soerensen, 2025-01-15
```

### Automated Security Scanning in CI/CD

```yaml
# .github/workflows/security-full.yml
name: Comprehensive Security Scan

on:
  schedule:
    - cron: '0 4 * * 1'  # Montags um 4 Uhr
  workflow_dispatch:  # Manuell triggerbar

jobs:
  
  # 1. Dependency Scanning
  dependencies:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Python Dependencies
        run: |
          pip install safety
          safety check --json --output safety.json
      
      - name: Node Dependencies
        working-directory: ./frontend
        run: npm audit --json > npm-audit.json
      
      - name: Upload Reports
        uses: actions/upload-artifact@v3
        with:
          name: dependency-reports
          path: |
            safety.json
            frontend/npm-audit.json
  
  # 2. SAST (Static Application Security Testing)
  sast:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Bandit (Python)
        run: |
          pip install bandit
          bandit -r app/ -f json -o bandit.json
      
      - name: ESLint Security (JavaScript)
        working-directory: ./frontend
        run: |
          npm install
          npx eslint . --ext .js,.jsx,.ts,.tsx -f json -o eslint.json
  
  # 3. Secret Scanning
  secrets:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
        with:
          fetch-depth: 0  # Alle History für git-secrets
      
      - name: TruffleHog
        uses: trufflesecurity/trufflehog@main
        with:
          path: ./
          base: ${{ github.event.repository.default_branch }}
          head: HEAD
  
  # 4. Container Scanning
  container:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Build Image
        run: docker build -t app:scan .
      
      - name: Trivy Scan
        run: |
          docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            aquasec/trivy image \
            --severity CRITICAL,HIGH \
            --format json \
            --output trivy.json \
            app:scan
      
      - name: Upload Trivy Report
        uses: actions/upload-artifact@v3
        with:
          name: trivy-report
          path: trivy.json
  
  # 5. Infrastructure-as-Code Scanning (falls vorhanden)
  iac:
    runs-on: ubuntu-latest
    if: ${{ hashFiles('terraform/**') != '' }}
    steps:
      - uses: actions/checkout@v3
      
      - name: tfsec
        run: |
          docker run --rm \
            -v "$(pwd):/src" \
            aquasec/tfsec /src \
            --format json \
            --out /src/tfsec.json
      
      - name: Upload Report
        uses: actions/upload-artifact@v3
        with:
          name: tfsec-report
          path: tfsec.json
  
  # 6. Aggregate & Notify
  report:
    needs: [dependencies, sast, secrets, container]
    runs-on: ubuntu-latest
    steps:
      - name: Download All Reports
        uses: actions/download-artifact@v3
      
      - name: Generate Summary
        run: |
          echo "# Security Scan Summary" > summary.md
          echo "" >> summary.md
          echo "Date: $(date)" >> summary.md
          echo "" >> summary.md
          
          # Parse reports and summarize
          # ... (custom script)
      
      - name: Send to Slack
        if: failure()
        uses: slackapi/slack-github-action@v1
        with:
          webhook-url: ${{ secrets.SLACK_WEBHOOK }}
          payload: |
            {
              "text": "⚠️ Security Scan hat Probleme gefunden!",
              "blocks": [
                {
                  "type": "section",
                  "text": {
                    "type": "mrkdwn",
                    "text": "Security Scan Report: <${{ github.server_url }}/${{ github.repository }}/actions/runs/${{ github.run_id }}|View Details>"
                  }
                }
              ]
            }
```

---

## 📅 Maintenance Calendar

### Weekly Tasks (Montags)

```bash
#!/bin/bash
# weekly-maintenance.sh

echo "=== Weekly Maintenance $(date) ===" | tee -a maintenance.log

# 1. Check for Critical Security Updates
echo "Checking for security updates..." | tee -a maintenance.log
pip list --outdated | grep -E "(critical|high)" | tee -a maintenance.log
npm audit --json | jq '.metadata.vulnerabilities' | tee -a maintenance.log

# 2. Review Monitoring Alerts (letzte Woche)
echo "Reviewing last week's alerts..." | tee -a maintenance.log
# (curl zu Prometheus/Grafana API)

# 3. Check Disk Space
echo "Checking disk space..." | tee -a maintenance.log
df -h | grep -E "(/$|/var)" | tee -a maintenance.log

# 4. Database Maintenance
echo "Running VACUUM ANALYZE..." | tee -a maintenance.log
psql -U postgres -d mietkalkulator -c "VACUUM ANALYZE;"

# 5. Review Logs for Errors
echo "Checking for errors in logs..." | tee -a maintenance.log
grep -i "error\|critical" /var/log/app/*.log | tail -20 | tee -a maintenance.log

# 6. Certificate Expiry Check
echo "Checking TLS certificate..." | tee -a maintenance.log
echo | openssl s_client -servername mietkalkulator.company.com -connect mietkalkulator.company.com:443 2>/dev/null | openssl x509 -noout -dates | tee -a maintenance.log

echo "=== Maintenance completed ===" | tee -a maintenance.log
```

### Monthly Tasks (1. Montag im Monat)

```markdown
# Monthly Maintenance Checklist

## 1. Dependency Updates
- [ ] `pip list --outdated` reviewed
- [ ] Non-critical updates batched
- [ ] Update in Dev → Staging → Production
- [ ] Changelog dokumentiert

## 2. Performance Review
- [ ] Database slow query review
- [ ] API endpoint latency review (P95)
- [ ] Memory usage trend
- [ ] Disk usage forecast

## 3. User Management
- [ ] Inactive users deactivated (>3 months)
- [ ] Admin-Liste reviewed
- [ ] Access-Logs reviewed für Anomalies

## 4. Backup Testing
- [ ] Random backup restored to test-environment
- [ ] Restore-Zeit gemessen
- [ ] Data-Integrity validated

## 5. Documentation Update
- [ ] README aktuell?
- [ ] API-Docs aktuell?
- [ ] Runbooks aktuell?
```

### Quarterly Tasks

```markdown
# Quarterly Security Audit (Q1 2025)

## Deep Dive

1. **Full Dependency Audit**
   - All dependencies reviewed for latest stable
   - License compliance check
   - End-of-Life check (deprecated packages)

2. **Code Review (Sample)**
   - 10% of codebase reviewed for security
   - Focus on:
     - Auth/Authorization code
     - Database queries
     - External API calls
     - File handling

3. **Penetration Testing**
   - OWASP Top 10 manual testing
   - Automated scan (OWASP ZAP, Burp Suite)

4. **Infrastructure Review**
   - Cloud security best practices
   - Network segmentation
   - IAM roles & permissions

5. **Compliance Check**
   - GDPR compliance (data retention, consent)
   - Logging & audit requirements
   - Backup & disaster recovery
```

---

## 🚨 Incident Response

### Security Incident Runbook

```markdown
# Security Incident Response

## Severity Levels

### P0 - Critical (Sofort)
- Active data breach
- Production system compromised
- Credentials leaked publicly

**Response Time:** 15 minutes
**Team:** On-call + Lead Dev + Security

### P1 - High (< 1 Stunde)
- Known exploit in dependency (CVE published)
- Unauthorized access detected
- DDoS attack

**Response Time:** 1 hour
**Team:** On-call + Lead Dev

### P2 - Medium (< 1 Tag)
- Security vulnerability discovered (not exploited)
- Audit log anomaly
- Failed security scan

**Response Time:** 24 hours
**Team:** Lead Dev

## Response Steps

### 1. Detect & Alert
- Monitoring alerts
- User reports
- External notification (e.g. GitHub Dependabot)

### 2. Assess
- [ ] What is compromised?
- [ ] How many users affected?
- [ ] Is data exfiltrated?
- [ ] Is attacker still active?

### 3. Contain
- [ ] Isolate affected systems
- [ ] Rotate credentials
- [ ] Block malicious IPs
- [ ] Disable compromised accounts

### 4. Remediate
- [ ] Patch vulnerability
- [ ] Deploy fix
- [ ] Validate fix

### 5. Communicate
- [ ] Stakeholders informed
- [ ] Users notified (if GDPR relevant)
- [ ] Incident documented

### 6. Post-Mortem
- [ ] Root cause analysis
- [ ] Timeline documented
- [ ] Lessons learned
- [ ] Process improvements
```

---

## 📊 Metrics & KPIs

### Maintenance-Health-Metrics

**Track monatlich:**

```python
# maintenance_metrics.py
from dataclasses import dataclass
from datetime import datetime, timedelta

@dataclass
class MaintenanceMetrics:
    month: str
    
    # Dependencies
    total_dependencies: int
    outdated_dependencies: int
    critical_vulnerabilities: int
    high_vulnerabilities: int
    
    # Updates
    security_updates_applied: int
    minor_updates_applied: int
    major_updates_planned: int
    
    # Incidents
    security_incidents: int
    downtime_minutes: int
    rollbacks: int
    
    # Reviews
    code_reviews_done: int
    quarterly_audit_done: bool
    
    # Performance
    avg_response_time_ms: float
    error_rate_percent: float
    uptime_percent: float
    
    def health_score(self) -> str:
        """Overall health: Green/Yellow/Red"""
        if self.critical_vulnerabilities > 0:
            return "RED"
        if self.high_vulnerabilities > 5:
            return "YELLOW"
        if self.outdated_dependencies > 20:
            return "YELLOW"
        if self.uptime_percent < 99.5:
            return "YELLOW"
        return "GREEN"

# Beispiel Report
metrics = MaintenanceMetrics(
    month="2025-01",
    total_dependencies=45,
    outdated_dependencies=8,
    critical_vulnerabilities=0,
    high_vulnerabilities=2,
    security_updates_applied=3,
    minor_updates_applied=5,
    major_updates_planned=1,
    security_incidents=0,
    downtime_minutes=0,
    rollbacks=0,
    code_reviews_done=12,
    quarterly_audit_done=True,
    avg_response_time_ms=245.0,
    error_rate_percent=0.3,
    uptime_percent=99.98
)

print(f"Health Score: {metrics.health_score()}")
```

---

## 🎯 Quick Win Checklist

**Heute umsetzen:**

- [ ] Dependabot in GitHub aktivieren
- [ ] `safety check` in CI/CD Pipeline
- [ ] Weekly maintenance script erstellen
- [ ] Certificate expiry monitoring (Let's Encrypt)
- [ ] Backup-Restore-Test durchführen

**Diese Woche:**

- [ ] Trivy Container-Scanning einrichten
- [ ] PostgreSQL VACUUM in Cronjob
- [ ] Incident-Response-Runbook dokumentieren
- [ ] Erste Security-Review durchführen

**Dieser Monat:**

- [ ] Quarterly Security Audit Termin setzen
- [ ] Alle outdated dependencies reviewen
- [ ] Penetration Test (OWASP ZAP)
- [ ] Maintenance-Metrics-Dashboard in Grafana

---

## 📚 Tool-Empfehlungen

### Dependency Management
- **Python:** `safety`, `pip-audit`, Snyk
- **Node.js:** `npm audit`, `yarn audit`, Snyk
- **Multi-Language:** Dependabot (GitHub), Renovate Bot

### Container Security
- **Trivy** (Open Source, sehr gut)
- **Clair** (CoreOS)
- **Snyk Container**

### SAST (Static Analysis)
- **Python:** Bandit, Semgrep
- **JavaScript:** ESLint Security Plugin
- **Multi-Language:** SonarQube

### Secret Scanning
- **TruffleHog**
- **git-secrets** (AWS)
- **GitLeaks**

### Infrastructure
- **tfsec** (Terraform)
- **checkov** (Multi-IaC)

---

**Best Practice:** Automatisiere so viel wie möglich, aber hab immer einen Menschen im Loop für kritische Entscheidungen!
