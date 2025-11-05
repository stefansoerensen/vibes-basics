# VIBES-BASICS Bestandsaufnahme & Bewertung

## 📋 Datei-Review Checklist

### Bewertungskriterien:
- **KEEP**: Funktioniert gut, evtl. kleine Updates
- **REVISE**: Grundidee gut, braucht Überarbeitung
- **DELETE**: Veraltet oder redundant
- **MERGE**: Mit anderer Datei kombinieren

---

## 📁 Root-Ebene

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| README.md | REVISE | Update mit v3 Features | ADR-System, Context Management erwähnen |
| LICENSE | KEEP | - | MIT bleibt |
| QUICK_START.md | REVISE | Neuer Prozess-Flow | Von Requirements bis Production |
| CONTRIBUTING.md | KEEP | Minor updates | ADR-Prozess hinzufügen |

## 📁 /prompts

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| /system-prompts/01-base-system-prompt.md | REVISE | ADR-Referenzen einbauen | Muss Kontext-aware sein |
| /system-prompts/02-docker-development.md | KEEP | Erweitern | Docker-First verstärken |
| /system-prompts/03-claude-integration.md | REVISE | Context-Management | Session-Handling |
| /templates/* | REVIEW | Einzeln prüfen | Welche werden genutzt? |
| /examples/* | REVIEW | Aktualisieren | Mit realen Beispielen |

## 📁 /security

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| checklist.md | KEEP | Erweitern | Claude-spezifische Risiken |
| vibe-coding-guidelines.md | REVISE | Umbenennen? | Klarerer Titel |
| threat-model-template.md | KEEP | - | Gut wie es ist |

## 📁 /infrastructure

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| deployment.md | REVISE | Phasen einbauen | Dev->Test->Staging->Prod |
| monitoring.md | KEEP | Erweitern | Docker-Monitoring |

## 📁 /docker

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| /templates/nextjs/* | KEEP | Testen | Funktioniert es? |
| /templates/fastapi/* | KEEP | Testen | Funktioniert es? |
| /templates/fullstack/* | REVIEW | Vereinfachen? | Zu komplex? |
| README.md | REVISE | Best Practices | Multi-stage erklärt |

## 📁 /scripts

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| setup-project.sh | REVISE | ADR init einbauen | Projekt-ADRs anlegen |
| update-framework.sh | REVISE | Sicherer machen | Backup, Validation |
| sync-to-projects.sh | REVIEW | Nötig? | Oder einzeln updaten? |
| contribute-back.sh | KEEP | - | Gute Idee |

## 📁 /.claude

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| project.md | REVISE | Template verbessern | Für Framework selbst |
| conventions.md | KEEP | Erweitern | ADR-Konventionen |

## 📁 /.github

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| /workflows/framework-sync.yml | REVIEW | Funktioniert? | Oder entfernen |

## 📁 /tools

| Datei | Status | Aktion | Notizen |
|-------|--------|--------|---------|
| prompt-management.md | REVISE | Context-aware | Session-Management |

---

## 🆕 Neue Strukturen die fehlen:

### Für Framework:
- [ ] `/adr-framework/` - Framework-eigene ADRs
- [ ] `/process/` - Entwicklungsprozess-Dokumentation
- [ ] `/context-management/` - Session-Handling

### Für Projekte (via setup-project.sh):
- [ ] `/adr/` - Projekt-spezifische ADRs
- [ ] `/sessions/` - Context-Window Management
- [ ] `/requirements/` - Anforderungs-Dokumentation

---

## 🔧 System Prompt Automatisierung

### Problem:
Claude vergisst Kontext (z.B. "nutze Docker")

### Lösungsansatz:
```bash
# .claude/active-context.md (dynamisch)
CURRENT_PHASE: development
USE_DOCKER: always
PROJECT_TYPE: nextjs
ADR_REFS: [001, 003, 007]
```

### Auto-Prompt-Injection:
```bash
# Vor jedem Claude Code Aufruf:
cat .claude/active-context.md >> prompt.md
cat prompts/system-prompts/[phase].md >> prompt.md
```

---

## 📝 Nächste Schritte:

1. **Gemeinsam diese Liste durchgehen**
2. **Entscheidungen treffen (KEEP/REVISE/DELETE)**
3. **Prioritäten setzen (was zuerst?)**
4. **Erste ADRs schreiben**