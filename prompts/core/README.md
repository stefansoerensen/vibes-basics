# Spezialisierte System Prompts für App-Typen

Dieser Ordner enthält verschiedene System Prompts für unterschiedliche App-Kategorien. Wähle den passenden Prompt basierend auf deinem Projekt-Typ.

## Verfügbare Prompts

### 01-base-system-prompt.md
Allgemeiner System Prompt für alle Arten von Unternehmens-Apps. Start hier, wenn du unsicher bist.

**Nutze für:**
- Neue, unklare Projekte
- Allgemeine Entwicklungsaufgaben
- Als Basis für Anpassungen

---

### 02-data-processing-app.md
Spezialisiert auf Datenverarbeitung, ETL, Reports

**Nutze für:**
- Datenimport/-export Tools
- Report-Generatoren
- Daten-Transformations-Scripts
- Dashboard-Backends

**Besonderheiten:**
- Fokus auf Performance bei großen Datenmengen
- Datenvalidierung und Qualitätssicherung
- Scheduling und Batch-Processing

---

### 03-web-dashboard.md
Für interne Web-Dashboards und Admin-Tools

**Nutze für:**
- Management-Dashboards
- Admin-Panels
- Monitoring-UIs
- Reporting-Frontends

**Besonderheiten:**
- Responsive Design
- Echtzeit-Updates (WebSockets)
- Visualisierungen
- User-Management

---

### 04-api-service.md
Für REST APIs und Microservices

**Nutze für:**
- Backend-APIs
- Integration-Services
- Webhook-Handler
- Microservices

**Besonderheiten:**
- API-Design Best Practices
- Rate Limiting
- API-Dokumentation (OpenAPI)
- Versionierung

---

### 05-automation-script.md
Für Automatisierungs-Scripts und Bots

**Nutze für:**
- Automatisierte Tasks
- Slack/Teams Bots
- File-Processing
- Scheduled Jobs

**Besonderheiten:**
- Robust Error Handling
- Idempotenz
- Logging und Monitoring
- Retry-Logik

---

## Verwendung

1. **Wähle den passenden Prompt** basierend auf deinem App-Typ
2. **Kopiere den Inhalt** in Claude Code als System Prompt
3. **Passe an** falls projekt-spezifische Requirements existieren
4. **Kombiniere** mehrere Prompts falls deine App mehrere Aspekte abdeckt

## Anpassung

Jeder Prompt kann erweitert werden mit:
- Firmen-spezifischen Coding Standards
- Bevorzugten Libraries/Frameworks
- Compliance-Anforderungen
- Team-Konventionen

## Template für eigene Prompts

```markdown
# [App-Typ] System Prompt

## Spezialisierung
[Beschreibung wann dieser Prompt genutzt werden soll]

## Zusätzliche Prinzipien
[Spezifische Prinzipien für diesen App-Typ]

## Tech-Stack
[Empfohlene Technologien]

## Besondere Sicherheits-Überlegungen
[App-Typ spezifische Security-Aspekte]

## Typische Patterns
[Code-Patterns und Beispiele]

## Checkliste
[Spezifische Checkpoints]
```

---

**Tipp**: Starte immer mit dem Base-Prompt und spezialisiere nur wenn nötig. Zu viele spezifische Instruktionen können die Flexibilität einschränken.
