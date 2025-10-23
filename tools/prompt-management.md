# Prompt Management für Claude Code

Strategien für effizientes Management von Prompts und System-Instruktionen.

## 🎯 Warum Prompt Management?

**Probleme ohne Management:**
- ❌ Prompts verstreut in Slack, Docs, Köpfen
- ❌ Keine Versionierung (Was hat funktioniert?)
- ❌ Inkonsistente Results über Zeit
- ❌ Schwer zu teilen im Team
- ❌ Kein Learning-Capture

**Mit strukturiertem Management:**
- ✅ Single Source of Truth
- ✅ Versioniert und nachvollziehbar
- ✅ Team-weites Wissen
- ✅ Continuous Improvement
- ✅ Schnellerer Onboarding

---

## 📁 Lightweight Ansatz: Git-basiert

### Struktur

```
prompts/
├── system-prompts/           # Claude Code System Prompts
│   ├── base.md
│   ├── web-app.md
│   ├── data-processing.md
│   └── README.md
├── templates/                # Wiederverwendbare Templates
│   ├── feature-request.md
│   ├── bug-fix.md
│   └── code-review.md
├── examples/                 # Real-World Beispiele
│   ├── successful-prompts.md
│   └── lessons-learned.md
└── versions/                 # Versionshistorie (via Git)
    └── CHANGELOG.md
```

### Versionierung mit Git

**Warum Git?**
- ✅ Kostenlos, etabliert
- ✅ Diff-ing und History
- ✅ Branch-based Experimentation
- ✅ Pull Request Workflow
- ✅ Integration mit CI/CD möglich

**Workflow:**
```bash
# Neuen Prompt erstellen/anpassen
git checkout -b feature/improve-api-prompt
# ... edit prompts/system-prompts/api-service.md ...
git add prompts/system-prompts/api-service.md
git commit -m "Improve API prompt: Add rate limiting guidance"

# Review
# ... create PR, review ...

# Merge
git checkout main
git merge feature/improve-api-prompt

# Tag Version
git tag v1.2.0
git push --tags
```

**CHANGELOG.md:**
```markdown
# Changelog

## [v1.2.0] - 2025-10-23
### Changed
- API Service Prompt: Enhanced rate limiting guidance
- Base Prompt: Clarified error handling expectations

### Added
- New template: Data migration script

## [v1.1.0] - 2025-10-15
### Added
- Web Dashboard prompt
- Security-specific instructions

### Fixed
- Base prompt: Fixed typo in Docker section
```

---

## 📝 Prompt-Metadaten

### Frontmatter für Prompts

```markdown
---
version: 1.2.0
author: team@company.com
created: 2025-10-01
updated: 2025-10-23
tags: [api, security, python]
success_rate: 85%
avg_iterations: 2.3
use_cases:
  - REST API development
  - Microservices
tested_with:
  - claude-sonnet-4-5
status: production
---

# API Service System Prompt

[Prompt content here...]
```

**Warum Metadaten?**
- Tracking von Erfolgsraten
- Filterung nach Use-Case
- Verantwortlichkeit
- Lifecycle Management

---

## 🔄 Prompt Lifecycle

```
1. DRAFT
   └─> Neuer Prompt, noch in Erprobung
   
2. TESTING
   └─> Wird aktiv getestet, Feedback gesammelt
   
3. PRODUCTION
   └─> Bewährt, empfohlen für Nutzung
   
4. DEPRECATED
   └─> Veraltet, bessere Alternative existiert
   
5. ARCHIVED
   └─> Nicht mehr relevant, nur für Historie
```

### Status-Tracking

**prompts/STATUS.md:**
```markdown
# Prompt Status Overview

## Production (Empfohlen)
- `system-prompts/base.md` (v1.2.0)
- `system-prompts/web-app.md` (v1.1.0)
- `templates/feature-request.md` (v1.0.0)

## Testing (Feedback erwünscht)
- `system-prompts/ml-pipeline.md` (v0.9.0)

## Draft (Work in Progress)
- `system-prompts/mobile-app.md` (v0.1.0)

## Deprecated (Nicht mehr nutzen)
- `system-prompts/old-base.md` → Use `base.md` instead
```

---

## 📊 Prompt Performance Tracking

### Feedback-System

**Einfacher Ansatz: Markdown-basiert**

**prompts/feedback/2025-10-23-api-service.md:**
```markdown
# Feedback: API Service Prompt

**Datum:** 2025-10-23
**Prompt Version:** v1.2.0
**User:** @developer1

## Use Case
Erstellen eines FastAPI Service mit Authentication

## Bewertung
⭐⭐⭐⭐⭐ (5/5)

## Was funktionierte gut
- Rate Limiting wurde korrekt implementiert
- Security Best Practices beachtet
- Code war direkt lauffähig

## Was könnte besser sein
- Mehr Guidance zu Async-Patterns wäre hilfreich
- Testing-Section könnte detaillierter sein

## Iterationen benötigt
2 (First draft war 90% gut, kleine Anpassungen)

## Würdest du es wieder nutzen?
Ja, definitiv!
```

### Quantitative Metriken

**prompts/metrics/README.md:**
```markdown
# Prompt Performance Metrics

## Success Rate Definition
- 5 Stars: Perfekt, 0-1 Iterationen
- 4 Stars: Gut, 2-3 Iterationen
- 3 Stars: OK, 4-5 Iterationen
- 2 Stars: Schwierig, 6+ Iterationen
- 1 Star: Nicht hilfreich

## Aktueller Stand (Q4 2025)

| Prompt | Nutzungen | Avg Rating | Avg Iterations |
|--------|-----------|------------|----------------|
| base.md | 45 | 4.2 | 2.5 |
| api-service.md | 23 | 4.6 | 2.1 |
| web-app.md | 18 | 3.9 | 3.2 |
```

---

## 🧪 A/B Testing von Prompts

### Experiment-Framework

**prompts/experiments/rate-limiting-guidance.md:**
```markdown
# Experiment: Rate Limiting Guidance

**Hypothesis:** 
Detailliertere Rate-Limiting-Anweisungen führen zu besserer 
first-iteration Implementierung.

**Variants:**

**A (Control):** 
"Implementiere Rate Limiting für API-Endpoints"

**B (Treatment):** 
"Implementiere Rate Limiting:
- Nutze Token-Bucket Algorithmus
- Default: 100 req/min pro User
- Unterschiedliche Limits für verschiedene Endpoints
- Exponential Backoff bei Limit-Überschreitung"

**Test Plan:**
- 10 Entwickler, je 5 nutzen A oder B
- Gleicher Use Case
- Messen: Iterationen bis funktionierender Code, Code-Qualität

**Results:**
| Metric | A (Control) | B (Treatment) |
|--------|-------------|---------------|
| Avg Iterations | 3.8 | 2.2 |
| Code Quality | 3.5/5 | 4.3/5 |
| Time to Done | 45min | 28min |

**Conclusion:**
B ist signifikant besser → Update Prompts mit detaillierterer Guidance.

**Action Items:**
- [ ] Update base prompt mit detailed rate limiting section
- [ ] Create dedicated rate-limiting template
- [ ] Document in team meeting
```

---

## 🔧 Tooling-Optionen

### Option 1: Rein Git-basiert (Empfohlen für Start)

**Tools:**
- Git/GitHub
- Markdown Editor (VS Code)
- Optional: GitHub Pages für Dokumentation

**Pros:**
- ✅ Keine neue Software
- ✅ Versionierung native
- ✅ Kostenlos
- ✅ Flexibel

**Cons:**
- ❌ Kein Search/Filter UI
- ❌ Metriken manuell
- ❌ Keine Collaboration-Features

### Option 2: Notion/Confluence (für Teams)

**Setup:**
- Workspace für Prompts
- Hierarchische Struktur
- Versionierung über Page-History
- Comments für Feedback

**Pros:**
- ✅ Schöne UI
- ✅ Team-Collaboration
- ✅ Search/Filter
- ✅ Templates

**Cons:**
- ❌ Kosten (bei größeren Teams)
- ❌ Vendor Lock-in
- ❌ Versionierung nicht so robust wie Git

### Option 3: Custom Tool (für Advanced Use)

**Nur wenn:**
- Großes Team (> 20 Entwickler)
- Viele Prompts (> 100)
- Automatisierung wichtig

**Features:**
- Prompt Library UI
- Versioning & Diff
- Usage Analytics
- A/B Testing Framework
- Integration mit Claude API

**Tech-Stack:**
- Frontend: React
- Backend: FastAPI
- DB: PostgreSQL
- Storage: Git (als Backend)

---

## 📚 Prompt Library Best Practices

### 1. Naming Convention

**Format:** `[category]-[use-case]-[variant].md`

**Beispiele:**
- `system-prompts/base.md`
- `system-prompts/api-rest-secure.md`
- `templates/feature-fullstack.md`
- `examples/success-dashboard-2025-10.md`

### 2. Documentation Standards

**Jeder Prompt sollte haben:**
```markdown
# [Prompt Title]

## Purpose
Was macht dieser Prompt? Wann sollte er genutzt werden?

## Use Cases
- Use Case 1
- Use Case 2

## Prerequisites
Was muss der User wissen/haben vor Nutzung?

## Expected Output
Was sollte Claude generieren?

## Known Limitations
Was funktioniert nicht gut?

## Version History
- v1.0.0: Initial version
- v1.1.0: Added XYZ

## Related Prompts
- See also: [other-prompt.md]

---

[Actual prompt content here]
```

### 3. Kategorisierung

**Tags:**
- `tech-stack`: python, javascript, react, docker
- `app-type`: web-app, api, cli, script
- `domain`: finance, ecommerce, internal-tool
- `complexity`: simple, medium, complex
- `security-level`: basic, standard, high

### 4. Review Process

**Vor Production:**
1. Draft erstellen
2. Mit 2-3 Use Cases testen
3. Feedback einholen
4. Iterieren
5. Team Review
6. Promote to Production

---

## 🎓 Team Enablement

### Onboarding neuer Teammitglieder

**Day 1: Prompt Library Tour**
- Zeige Struktur
- Erkläre Status-System
- Demo: Wie nutze ich einen Prompt?
- Demo: Wie gebe ich Feedback?

**Week 1: Hands-on**
- Nutze Production Prompts für erste Aufgaben
- Gib Feedback zu Prompts
- Lerne von Examples

**Month 1: Contribution**
- Erstelle ersten eigenen Prompt (Draft)
- Iteriere basierend auf Feedback
- Teile Learnings mit Team

### Team Rituals

**Weekly: Prompt Review**
- 30min Meeting
- Review neue Prompts
- Diskutiere Feedback
- Entscheide über Promotions/Deprecations

**Monthly: Retrospective**
- Was funktioniert gut?
- Was kann verbessert werden?
- Metriken Review
- Roadmap Update

---

## 📈 Metrics Dashboard

**Wichtige KPIs:**

1. **Prompt Usage**
   - Wie oft wird jeder Prompt genutzt?
   - Trends über Zeit

2. **Success Rate**
   - Durchschnittliche Rating
   - Anzahl Iterationen

3. **Time to Value**
   - Von Prompt-Start bis funktionierender Code
   - Vergleich über Prompts

4. **Team Adoption**
   - Wieviel % nutzen Prompt Library?
   - Feedback-Rate

5. **Library Health**
   - Anzahl Production Prompts
   - Durchschnittliches Alter
   - Update-Frequenz

**Einfaches Tracking (Spreadsheet):**
```
Date | Prompt | User | Rating | Iterations | Time | Comments
-----|--------|------|--------|------------|------|----------
2025-10-23 | base.md | dev1 | 4 | 2 | 25min | Great!
2025-10-23 | api.md | dev2 | 5 | 1 | 15min | Perfect
```

---

## 🚀 Getting Started

### Woche 1: Foundation
- [ ] Erstelle Basis-Struktur (Ordner)
- [ ] Migriere existierende Prompts zu Markdown
- [ ] Setup Git Repository
- [ ] Dokumentiere Nutzung im Team-Wiki

### Woche 2-4: Standardisierung
- [ ] Definiere Naming Convention
- [ ] Erstelle Templates für neue Prompts
- [ ] Implementiere Feedback-System
- [ ] Erste Team-Review Session

### Monat 2-3: Optimization
- [ ] Sammle erste Metriken
- [ ] A/B Testing für wichtige Prompts
- [ ] Automatisiere wo sinnvoll
- [ ] Onboarding-Docs erstellen

---

## 💡 Pro-Tips

1. **Start Simple**
   Nicht alles auf einmal. Git + Markdown reicht für Start.

2. **Capture Wins**
   Wenn ein Prompt super funktioniert, dokumentiere es sofort!

3. **Iterate Often**
   Prompts sind living documents. Update basierend auf Learnings.

4. **Share Widely**
   Je mehr das Team nutzt, desto besser die Prompts.

5. **Measure What Matters**
   Track nur Metriken die du auch nutzt für Entscheidungen.

---

**Bottom Line:** Ein gutes Prompt Management System ist der Unterschied zwischen "jeder macht sein Ding" und "wir lernen als Team". Keep it simple, aber structured!
