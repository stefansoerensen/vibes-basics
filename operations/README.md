# Operations & Maintenance

Alles rund um den **laufenden Betrieb** und die **Pflege** von deployed Komponenten.

---

## 📁 Dokumentation

### [maintenance.md](./maintenance.md)
Umfassender Guide für:
- **Dependency Management** (automatisierte Vulnerability-Scans)
- **PostgreSQL Maintenance** (VACUUM, Updates, Performance)
- **Container Image Updates** (Base Images, Security Scanning)
- **Code Reviews & Security Audits** (quarterly Reviews)
- **Incident Response** (Runbooks, Severity-Levels)
- **Maintenance Calendar** (Weekly, Monthly, Quarterly Tasks)
- **Metrics & KPIs** (Health-Scores, Tracking)

---

## 🎯 Quick Start

### Sofort umsetzen (< 30 Min):

```bash
# 1. Dependabot aktivieren (GitHub)
# Settings → Security → Dependabot alerts ✅

# 2. Safety Check in CI/CD
cat >> .github/workflows/security.yml << 'EOF'
name: Security Check
on: [push, pull_request]
jobs:
  security:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - run: pip install safety
      - run: safety check
EOF

# 3. Container Scanning
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image your-image:latest

# 4. Certificate Monitoring
echo | openssl s_client -servername your-domain.com -connect your-domain.com:443 2>/dev/null | openssl x509 -noout -dates
```

### Diese Woche (< 2 Stunden):

1. **Weekly Maintenance Script** (siehe [maintenance.md](./maintenance.md#weekly-tasks-montags))
2. **PostgreSQL VACUUM Cronjob** einrichten
3. **Erste Security Review** durchführen
4. **Backup-Restore-Test** machen

### Dieser Monat:

1. Alle **outdated dependencies** reviewen
2. **Quarterly Audit** terminieren
3. **Incident-Response-Runbook** schreiben
4. **Maintenance-Dashboard** in Grafana

---

## 🔄 Regelmäßige Tasks

### Wöchentlich (Montags)
- [ ] Security-Updates prüfen (Critical/High)
- [ ] Monitoring-Alerts reviewen
- [ ] Disk Space Check
- [ ] PostgreSQL VACUUM ANALYZE
- [ ] Log-Errors reviewen
- [ ] Certificate-Expiry Check

### Monatlich (1. Montag)
- [ ] Dependency Updates (batched)
- [ ] Performance Review
- [ ] Inactive Users deaktivieren
- [ ] Backup-Restore-Test
- [ ] Dokumentation updaten

### Vierteljährlich (Q1, Q2, Q3, Q4)
- [ ] **Security Audit** (siehe [maintenance.md](./maintenance.md#periodic-security-reviews))
  - Full Dependency Audit
  - Code Review (Sample 10%)
  - Penetration Testing
  - Infrastructure Review
  - Compliance Check

---

## 🚨 Incident Response

### Severity-Levels

| Level | Beispiel | Response Time | Team |
|-------|----------|---------------|------|
| **P0** | Active Data Breach | 15 Min | On-call + Lead + Security |
| **P1** | Known CVE Exploit | 1 Hour | On-call + Lead |
| **P2** | Vulnerability Found | 24 Hours | Lead Dev |

### Runbook

Siehe [maintenance.md - Incident Response](./maintenance.md#-incident-response)

---

## 📊 Tools & Automation

### Dependency Scanning
- **Python:** `safety`, Snyk, Dependabot
- **Node.js:** `npm audit`, Dependabot
- **Container:** Trivy, Snyk Container

### CI/CD Integration

```yaml
# Beispiel GitHub Actions Workflow
# (siehe maintenance.md für vollständige Workflows)

name: Security Scan
on:
  schedule:
    - cron: '0 8 * * 1'  # Montags um 8 Uhr
  push:
    branches: [main]

jobs:
  scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - run: pip install safety
      - run: safety check --json
```

### PostgreSQL Maintenance

```bash
# Cronjob (wöchentlich)
0 3 * * 0 /opt/scripts/postgres-maintenance.sh

# Script: maintenance.sh
psql -d dbname -c "VACUUM ANALYZE;"
psql -d dbname -c "REINDEX DATABASE dbname;"
```

---

## 📈 Metrics

### Health-Score Tracking

**Monatlich erfassen:**
- Total Dependencies vs. Outdated
- Critical/High Vulnerabilities
- Security Updates Applied
- Incidents & Rollbacks
- Uptime & Performance

**Beispiel:**
```python
metrics = MaintenanceMetrics(
    month="2025-01",
    total_dependencies=45,
    outdated_dependencies=8,
    critical_vulnerabilities=0,  # ✅ Gut!
    high_vulnerabilities=2,      # ⚠️ Review
    uptime_percent=99.98         # ✅ Sehr gut!
)
# Health Score: GREEN
```

---

## 🎓 Best Practices

1. **Automatisiere Scans** - Wöchentlich in CI/CD
2. **Prioritäre Critical** - Security-Updates < 24h
3. **Test vor Production** - Dev → Staging → Prod
4. **Backup-Tests** - Monatlich Restore testen
5. **Dokumentiere Incidents** - Post-Mortems schreiben
6. **Review regelmäßig** - Quarterly Security Audits

---

## 📚 Weiterführende Ressourcen

### Guides
- [maintenance.md](./maintenance.md) - Vollständiger Operations-Guide
- [../security/checklist.md](../security/checklist.md) - Security-Basics
- [../infrastructure/monitoring.md](../infrastructure/monitoring.md) - Monitoring-Setup

### Externe Links
- [OWASP Dependency Check](https://owasp.org/www-project-dependency-check/)
- [PostgreSQL Maintenance](https://www.postgresql.org/docs/current/maintenance.html)
- [Docker Security Best Practices](https://docs.docker.com/engine/security/)
- [Google SRE Book - Monitoring](https://sre.google/sre-book/monitoring-distributed-systems/)

---

**Wichtig:** Operations & Maintenance sind **kein Nice-to-Have**, sondern **essentiell** für Production-Ready Apps!
