# Quick Start Guide

Schnellstart für die Nutzung dieses Claude Code Workspace.

## 🎯 In 5 Minuten loslegen

### 1. Projekt erstellen

```bash
# Kopiere das Template
cp -r projects/_TEMPLATE projects/meine-app

# Öffne und fülle aus
cd projects/meine-app
# Bearbeite README.md mit deinen Projekt-Details
```

### 2. Passenden Prompt wählen

**Welcher Prompt passt zu deinem Projekt?**

- **Web-Dashboard:** → `prompts/system-prompts/01-base-system-prompt.md` (anpassen für Web)
- **REST API:** → `prompts/system-prompts/01-base-system-prompt.md` (anpassen für API)
- **Data Processing:** → `prompts/system-prompts/01-base-system-prompt.md` (anpassen für ETL)
- **CLI Tool:** → `prompts/system-prompts/01-base-system-prompt.md` (anpassen für CLI)

Unsicher? Starte mit dem Base-Prompt!

### 3. In Claude Code nutzen

**Option A: Lokal mit Claude Code CLI**
```bash
# System Prompt als Kontext
claude-code --system-prompt "$(cat prompts/system-prompts/01-base-system-prompt.md)"

# Projekt-Kontext hinzufügen
claude-code --context "$(cat projects/meine-app/README.md)" \
            --system-prompt "$(cat prompts/system-prompts/01-base-system-prompt.md)"
```

**Option B: In Claude.ai Project**
1. Erstelle neues Claude Project
2. Upload `prompts/system-prompts/01-base-system-prompt.md` als Projekt-Wissen
3. Upload `projects/meine-app/README.md` wenn erstellt
4. Starte Chat mit Feature-Request

### 4. Entwicklung starten

Nutze ein Template aus `prompts/templates/`:

```markdown
[Kopiere Template in Chat]

Feature: User Authentication

Beschreibung: 
Nutzer sollen sich mit Email/Password einloggen können

User Story:
Als Nutzer möchte ich mich einloggen um auf geschützte Bereiche zuzugreifen

Akzeptanzkriterien:
- [ ] Email + Password Login
- [ ] Passwörter sicher gehasht (bcrypt)
- [ ] Session-Management
- [ ] "Remember Me" Funktion

Bitte implementiere mit:
- Python FastAPI
- PostgreSQL
- JWT für Sessions
```

### 5. Security prüfen

**Vor Deployment:**
```bash
# Checke Security Checklist
cat security/checklist.md

# Besonders relevant für Vibe Coding
cat security/vibe-coding-guidelines.md
```

---

## 🗂️ Workspace-Struktur verstehen

```
claude-code-workspace/
│
├── README.md                    ← Du bist hier!
├── QUICK_START.md              ← Diese Datei
│
├── prompts/                     ← Alle Prompt-Ressourcen
│   ├── system-prompts/         ← Claude Code System Prompts
│   ├── templates/              ← Wiederverwendbare Templates
│   └── examples/               ← Erfolgreiche Beispiele
│
├── security/                    ← Security-Dokumentation
│   ├── checklist.md            ← Pre-Deployment Checklist
│   ├── vibe-coding-guidelines.md
│   └── threat-model-template.md
│
├── infrastructure/              ← Deployment & Hosting
│   ├── deployment.md           ← Deployment-Strategien
│   └── monitoring.md           ← Monitoring-Setup
│
├── projects/                    ← Deine App-Projekte
│   ├── _TEMPLATE/              ← Template für neue Projekte
│   └── [deine-apps]/           ← Projekt-Ordner
│
└── tools/                       ← Management-Tools
    └── prompt-management.md    ← Prompt-Management-Guide
```

---

## 💡 Häufige Workflows

### Workflow 1: Neue App von Scratch

```
1. Copy Project Template
   → projects/_TEMPLATE → projects/meine-app

2. Fülle Requirements aus
   → projects/meine-app/README.md

3. Wähle System Prompt
   → prompts/system-prompts/01-base-system-prompt.md

4. Threat Model ausfüllen
   → security/threat-model-template.md

5. Claude Code mit Kontext starten
   → Entwicklung beginnen

6. Security Checklist durchgehen
   → security/checklist.md

7. Deployment planen
   → infrastructure/deployment.md
```

### Workflow 2: Feature zu existierender App hinzufügen

```
1. Nutze Feature Template
   → prompts/templates/prompt-templates.md

2. In Claude Code eingeben
   → Mit System Prompt aus deinem Projekt

3. Implementieren & Testen

4. Security-Review
   → security/checklist.md (relevante Abschnitte)

5. Deployment
```

### Workflow 3: Bug Fix

```
1. Nutze Bug-Fix Template
   → prompts/templates/prompt-templates.md

2. Root Cause Analysis mit Claude Code

3. Fix implementieren

4. Tests hinzufügen

5. Code Review
```

---

## 🎓 Learning Path

### Tag 1: Basics
- [ ] Lies README.md
- [ ] Schau dir System Prompts an
- [ ] Verstehe Struktur

### Woche 1: First Project
- [ ] Erstelle erstes Projekt mit Template
- [ ] Nutze Base System Prompt
- [ ] Entwickle einfache Feature
- [ ] Checke Security Checklist

### Monat 1: Mastery
- [ ] Passe System Prompts an deine Needs an
- [ ] Teile Learnings (prompts/examples/)
- [ ] Verbessere Templates basierend auf Erfahrung
- [ ] Etabliere Team-Workflow

---

## 🔧 Konfiguration & Anpassung

### System Prompts anpassen

**Für dein Team/Unternehmen:**

```markdown
# Ergänze in prompts/system-prompts/01-base-system-prompt.md

## Firmen-spezifische Guidelines

### Code-Style
- Wir nutzen Black (Python) / Prettier (JS)
- Max Line Length: 88 (Python) / 80 (JS)
- ...

### Bevorzugte Libraries
- DB: SQLAlchemy (nicht raw SQL)
- Testing: pytest
- ...

### Deployment
- Alle Apps als Docker Container
- Deploy auf GCP Cloud Run
- ...
```

### Eigene Templates erstellen

```markdown
# prompts/templates/mein-template.md

# [Template Name]

## Wann nutzen?
[Beschreibung]

## Template:
```
[Template Text hier]
```

## Beispiel:
[Konkretes Beispiel]
```

---

## 🆘 Troubleshooting

### Problem: Claude versteht Context nicht

**Lösung:**
- Mache Prompts spezifischer
- Füge mehr Kontext hinzu (Projekt-README)
- Nutze Beispiele aus `prompts/examples/`

### Problem: Code entspricht nicht Security-Standards

**Lösung:**
- System Prompt mit Security-Abschnitt aus `security/checklist.md` erweitern
- Explizit nach Security-Review fragen
- Nutze `security/vibe-coding-guidelines.md`

### Problem: Zu viele Iterationen nötig

**Lösung:**
- System Prompt zu generisch? → Spezialisiere
- Requirements unklar? → Fülle Projekt-Template detaillierter aus
- Falscher Prompt? → Probiere anderen aus `system-prompts/`

### Problem: Deployment klappt nicht

**Lösung:**
- Folge `infrastructure/deployment.md` Step-by-Step
- Checke Logs für spezifische Errors
- Vergleiche mit Beispiel-Setup

---

## 📚 Nächste Schritte

**Nach dem Quick Start:**

1. **Deep Dive in Prompts**
   → Lies `prompts/examples/effective-prompts.md`

2. **Security verstehen**
   → Arbeite durch `security/` Ordner

3. **Deployment planen**
   → Studiere `infrastructure/deployment.md`

4. **Team-Adoption**
   → Setup `tools/prompt-management.md`

5. **Feedback geben**
   → Verbessere dieses Workspace basierend auf deinen Erfahrungen!

---

## 💬 Support

**Fragen?**
- Check die README-Dateien in jedem Unterordner
- Schau in `prompts/examples/` für Real-World Beispiele
- Nutze Claude.ai um Fragen zu den Guides zu stellen

**Verbesserungsvorschläge?**
- Dieses Repo ist für euch! Ergänzt, verbessert, teilt Learnings
- Pull Requests willkommen

---

**Viel Erfolg beim Entwickeln! 🚀**
