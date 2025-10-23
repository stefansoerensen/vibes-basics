# Contributing Guide

Danke fürs Interesse an der Verbesserung dieses Workspaces! 🎉

## 🔄 Workflow für Updates

### Prompts verbessern

1. **Branch erstellen**
   ```bash
   git checkout -b improve/system-prompt-api
   ```

2. **Änderungen machen**
   - Editiere relevante Dateien
   - Teste mit echtem Projekt
   - Dokumentiere Learnings

3. **Commit mit Context**
   ```bash
   git add prompts/system-prompts/01-base-system-prompt.md
   git commit -m "improve: Add detailed API rate limiting guidance
   
   - Added token-bucket algorithm explanation
   - Included code examples
   - Tested with 3 API projects
   - Reduced iterations from 3.2 to 2.1 avg"
   ```

4. **Push & Review**
   ```bash
   git push origin improve/system-prompt-api
   # Create Pull Request on GitHub
   ```

## 📝 Commit Message Convention

**Format:** `<type>: <subject>`

**Types:**
- `feat`: Neuer Prompt/Template/Guide
- `improve`: Verbesserung existierender Dateien
- `fix`: Bug-Fix in Dokumentation/Prompts
- `docs`: Dokumentations-Updates
- `chore`: Maintenance (Struktur, etc.)

**Beispiele:**
```
feat: Add mobile app system prompt
improve: Enhance security checklist with XSS examples
fix: Correct Docker example in deployment guide
docs: Update QUICK_START with new workflows
```

## 🎯 Was zu beitragen?

### High Value Contributions

1. **Real-World Beispiele**
   - Dokumentiere erfolgreiche Prompts
   - Teile Learnings in `prompts/examples/`
   - Metriken: Iterationen, Zeit, Rating

2. **Prompt-Verbesserungen**
   - Teste mit echten Projekten
   - A/B Tests dokumentieren
   - Vorher/Nachher Vergleich

3. **Security Updates**
   - Neue Threats dokumentieren
   - Best Practices ergänzen
   - Tool-Empfehlungen aktualisieren

4. **Templates**
   - Neue Use Cases
   - Spezialisierte Workflows
   - Code-Beispiele

## 📊 Feedback zu Prompts geben

**Erstelle Feedback-File:**
```bash
# Format: prompts/feedback/YYYY-MM-DD-prompt-name.md
```

**Template:**
```markdown
# Feedback: [Prompt Name]

**Datum:** YYYY-MM-DD
**Prompt Version:** v1.2.0
**User:** @username

## Use Case
[Was wolltest du bauen?]

## Rating
⭐⭐⭐⭐⭐ (X/5)

## Was funktionierte gut
- ...

## Was könnte besser sein
- ...

## Iterationen benötigt
X

## Würdest du es wieder nutzen?
Ja/Nein, weil...
```

## 🔍 Review-Prozess

**Pull Requests sollten:**
- [ ] Klare Beschreibung der Änderung
- [ ] Kontext/Rationale erklären
- [ ] Bei Prompts: Test-Ergebnisse zeigen
- [ ] Dokumentation aktualisiert (wenn nötig)
- [ ] Keine Secrets/Credentials enthalten

**Review-Kriterien:**
- Ist die Änderung klar dokumentiert?
- Verbessert es die Nutzbarkeit?
- Wurden Tests gemacht?
- Passt es zur bestehenden Struktur?

## 🎓 Best Practices

### Für Prompt-Updates
1. Teste mit mind. 2-3 realen Use Cases
2. Dokumentiere Metriken (Iterationen, Zeit)
3. Vergleiche mit vorheriger Version
4. Hole Feedback von Teammates ein

### Für Dokumentation
1. Nutze konkrete Beispiele
2. Halte es praktisch und actionable
3. Vermeide zu viel Theorie
4. Code-Beispiele wo möglich

### Für Security-Inhalte
1. Verifiziere mit offiziellen Quellen
2. Zeige sowohl richtige als auch falsche Beispiele
3. Aktualisiere regelmäßig (Threats ändern sich)
4. Priorisiere nach Relevanz

## 📅 Maintenance

**Regelmäßige Reviews:**
- Monatlich: Feedback durchgehen
- Quarterly: Prompts auf Aktualität prüfen
- Nach Major-Updates: Compatibility checken

## 💬 Fragen?

- Öffne ein GitHub Issue für Diskussionen
- Nutze Draft PRs für Work-in-Progress
- Tag relevante Personen für Review

---

**Happy Contributing! 🚀**
