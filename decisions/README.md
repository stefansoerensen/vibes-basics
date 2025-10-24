# Architecture Decision Records (ADRs)

Dokumentation wichtiger Entscheidungen für das vibes-basics Workspace-Setup.

## Was sind ADRs?

Architecture Decision Records dokumentieren wichtige Entscheidungen inklusive:
- **Kontext:** Warum musste entschieden werden?
- **Entscheidung:** Was wurde entschieden?
- **Rationale:** Warum diese Wahl?
- **Konsequenzen:** Was bedeutet das?
- **Alternativen:** Was wurde erwogen und warum abgelehnt?

## Format

Jeder ADR folgt diesem Template:
```markdown
# ADR-XXX: [Titel]

**Status:** Draft / Accepted / Deprecated / Superseded  
**Datum:** YYYY-MM-DD  
**Entscheider:** [Name(n)]

## Kontext und Problem
[Beschreibung]

## Entscheidung
[Was wurde entschieden]

## Rationale
[Warum]

## Alternativen erwogen
[Was sonst noch möglich war]

## Konsequenzen
[Auswirkungen]
```

## Aktuelle ADRs

| ID | Titel | Status | Datum |
|----|-------|--------|-------|
| [001](ADR-001-repo-structure.md) | Separation of Knowledge and Code Repositories | ✅ Accepted | 2025-10-24 |

## Wann einen ADR erstellen?

**Erstelle einen ADR wenn:**
- ✅ Die Entscheidung schwer rückgängig zu machen ist
- ✅ Mehrere Optionen existieren mit Trade-offs
- ✅ Die Entscheidung das Team/Projekt signifikant beeinflusst
- ✅ Zukünftige Entwickler den Context brauchen

**Beispiele:**
- Tech-Stack Wahl
- Architektur-Patterns
- Deployment-Strategie
- Security-Ansatz
- Workflow-Definitionen

**Kein ADR nötig für:**
- Routine-Entscheidungen
- Leicht reversible Choices
- Tool-Präferenzen ohne große Auswirkung

## Lifecycle

```
Draft → Accepted → (ggf.) Superseded / Deprecated
```

- **Draft:** Wird noch diskutiert
- **Accepted:** Aktiv genutzt
- **Superseded:** Durch neueren ADR ersetzt
- **Deprecated:** Nicht mehr relevant

## Nummern-Schema

- ADR-001 bis ADR-099: Workspace-Setup Entscheidungen
- ADR-100 bis ADR-199: Prompt-Engineering Entscheidungen
- ADR-200 bis ADR-299: Security-Related Entscheidungen
- ADR-300 bis ADR-399: Infrastructure Entscheidungen
- ADR-400+: Project-Specific (in project-folders)

---

**Tipp:** Dokumentiere Entscheidungen WÄHREND du sie triffst, nicht später!
