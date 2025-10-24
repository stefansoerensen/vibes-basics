# ADR-001: Separation of Knowledge and Code Repositories

**Status:** ✅ Accepted  
**Datum:** 2025-10-24  
**Entscheider:** Stefan Soerensen  
**Kontext:** Strukturierung von Projekten bei LLM-gestützter Entwicklung

---

## Kontext und Problem

Bei der Entwicklung von Apps mit Claude Code entstehen zwei Arten von Artefakten:

1. **Wissen & Prozess:** Requirements, Prompts, Design-Decisions, Learnings
2. **Code & Implementation:** Source Code, Tests, Deployment-Configs

**Fragestellung:** Sollen diese zusammen oder getrennt verwaltet werden?

---

## Entscheidung

Wir nutzen **zwei separate Repository-Strukturen:**

### Repository 1: `vibes-basics` (Wissens-Repo)
**Zweck:** Zentrale Wissensdatenbank für ALLE Projekte

**Inhalt:**
- Prompt-Bibliothek (System Prompts, Templates)
- Security Guidelines
- Infrastructure Guides
- Projekt-Dokumentation (Requirements, Decisions, Learnings)
- Prompt Management

**Location:** `~/Projekte/vibes-basics/`

### Repository 2: `[projekt-name]` (Code-Repo)
**Zweck:** Spezifischer Code für EIN Projekt

**Inhalt:**
- Source Code
- Tests
- Dependencies
- Deployment-Configs
- Tech-Dokumentation

**Location:** `~/Dev/[projekt-name]/`

---

## Struktur im Detail

```
📂 vibes-basics/                      # Shared Knowledge
└── projects/
    └── mein-projekt/
        ├── README.md                 # Requirements, Design
        ├── prompts/                  # Projekt-spezifische Prompts
        │   ├── system-prompt.md
        │   └── iterations/           # Prompt-Iteration-History
        ├── decisions/                # Architecture Decision Records
        │   └── 001-tech-stack.md
        ├── learnings.md              # Was haben wir gelernt?
        ├── threat-model.md           # Security Analysis
        └── metrics.md                # Success Metrics

📂 ~/Dev/mein-projekt/                # Project-Specific Code
├── .git/
├── src/
├── tests/
├── docker/
├── .github/
├── README.md                         # Tech Setup & API Docs
└── ...
```

---

## Rationale

### Vorteile der Trennung

**1. Wissens-Wiederverwendung**
- Prompts und Learnings helfen bei ALLEN zukünftigen Projekten
- Team kann von collective Knowledge profitieren
- Reduziert "Rad neu erfinden"

**2. Unterschiedliche Git-Workflows**
- **vibes-basics:** 
  - Langsame, bedachte Updates
  - Code Reviews für Qualität
  - Selten gepusht (wenn Learnings reif sind)
- **Code-Repos:** 
  - Schnelle Iteration
  - Häufige Commits
  - CI/CD Integration

**3. Klare Separation of Concerns**
- Wissen vs. Implementation getrennt
- Einfacher zu navigieren
- Weniger Merge-Conflicts

**4. Team-Sharing**
- vibes-basics = Shared Team-Resource
- Code-Repos = Projekt-spezifisch (unterschiedliche Access-Rights möglich)

**5. Skalierbarkeit**
- Bei 10+ Projekten: vibes-basics bleibt übersichtlich
- Jedes Code-Repo unabhängig

### Nachteile (akzeptiert)

**1. Komplexität**
- Zwei Repos statt einem
- **Mitigation:** Klare Linking-Konventionen (siehe unten)

**2. Context-Switch**
- Wechsel zwischen Repos nötig
- **Mitigation:** 
  - VSCode Multi-Root Workspaces
  - Klare Workflow-Definition

**3. Duplikation möglich**
- Tech-Docs könnten an beiden Orten sein
- **Mitigation:** Klare Regel: 
  - "Was" und "Warum" → vibes-basics
  - "Wie" (technisch) → Code-Repo

---

## Linking-Konventionen

### In vibes-basics Projekt-README:

```markdown
## Links

**Code Repository:** `~/Dev/mein-projekt`  
**GitHub:** https://github.com/username/mein-projekt  
**Production:** https://app.example.com  
**Staging:** https://staging.example.com
```

### In Code-Repo README:

```markdown
## Documentation

**Requirements & Design Decisions:** `~/Projekte/vibes-basics/projects/mein-projekt`

Für Business-Requirements, Architektur-Decisions und Learnings siehe vibes-basics Repository.
```

### VSCode Multi-Root Workspace (Optional)

Erstelle `mein-projekt.code-workspace`:
```json
{
  "folders": [
    {
      "name": "📚 Documentation",
      "path": "~/Projekte/vibes-basics/projects/mein-projekt"
    },
    {
      "name": "💻 Code",
      "path": "~/Dev/mein-projekt"
    }
  ]
}
```

---

## Workflow

### Neues Projekt starten

```bash
# 1. Dokumentation in vibes-basics
cd ~/Projekte/vibes-basics/projects
cp -r _TEMPLATE neues-projekt
cd neues-projekt
# Fülle README.md aus

# 2. Code-Repo erstellen
cd ~/Dev
mkdir neues-projekt
cd neues-projekt
git init

# 3. Beide verlinken (siehe Linking-Konventionen oben)
```

### Während Entwicklung

```bash
# Terminal 1: Code entwickeln
cd ~/Dev/mein-projekt
# Claude Code, normal coding, testing

# Terminal 2 (bei Bedarf): Doku aktualisieren
cd ~/Projekte/vibes-basics
# Update Prompts, Learnings nach wichtigen Milestones
```

### Nach Meilenstein / Sprint

```bash
# In vibes-basics
cd ~/Projekte/vibes-basics/projects/mein-projekt

# Update:
# - learnings.md: Was haben wir gelernt?
# - prompts/iterations/: Welche Prompts waren erfolgreich?
# - decisions/: Neue ADRs für wichtige Entscheidungen
# - metrics.md: Performance, Time-to-Market, etc.

git add .
git commit -m "docs: Add learnings from sprint 1"
git push
```

---

## Alternativen erwogen

### Alternative 1: Alles zusammen im Code-Repo

```
mein-projekt/
├── docs/          # Aus vibes-basics kopiert
├── src/
└── tests/
```

**Pro:** Einfacher, alles an einem Ort  
**Contra:** Keine Wiederverwendung, Vermischung von Concerns  
**Warum abgelehnt:** Skaliert nicht bei mehreren Projekten

### Alternative 2: Nur vibes-basics, kein Code-Tracking

**Pro:** Maximal einfach  
**Contra:** Code geht verloren, kein Deployment-History  
**Warum abgelehnt:** Code sollte versioniert sein

---

## Konsequenzen

### Positiv
✅ Klare Struktur für Wissen und Code  
✅ Wiederverwendung von Prompts und Learnings  
✅ Skaliert bei vielen Projekten  
✅ Team-Knowledge-Sharing einfach  

### Neutral
⚠️ Zwei Repos zu managen (akzeptiert)  
⚠️ Disziplin nötig für Linking (durch Konventionen gelöst)  

### Negativ
❌ Initiale Setup-Komplexität (einmalig)  
❌ Context-Switch nötig (durch Tooling minimiert)  

---

## Compliance & Review

**Review Trigger:**
- Nach 3 Projekten: Funktioniert die Struktur?
- Quarterly: Ist Linking noch sauber?
- Bei Team-Wachstum: Brauchen wir Anpassungen?

**Success Metrics:**
- Wiederverwendungsrate von Prompts
- Time-to-Start für neue Projekte
- Team-Feedback zur Struktur

---

## Referenzen

- [12-Factor App](https://12factor.net/)
- [Architecture Decision Records](https://adr.github.io/)
- [Separation of Concerns Principle](https://en.wikipedia.org/wiki/Separation_of_concerns)

---

## Changelog

- **2025-10-24:** Initial decision (Stefan Soerensen)
