# VSCode + GitHub Workflow Guide

## 🎯 Die wichtigsten VSCode Features für Git

### 1. Source Control Panel (Wichtigste Feature!)
- **Öffnen:** Klick auf Git-Symbol in der Seitenleiste (oder Ctrl+Shift+G)
- **Was du siehst:**
  - Alle geänderten Dateien
  - Staging Area
  - Commit-Message Feld

### 2. Der tägliche Workflow

```
1. Änderungen machen (Code schreiben)
2. Source Control Panel öffnen (Ctrl+Shift+G)
3. Dateien reviewen (was wurde geändert?)
4. Dateien stagen (+ Symbol bei jeder Datei)
5. Commit Message schreiben
6. Commit (✓ Symbol)
7. Sync/Push (🔄 Symbol in Status Bar)
```

## 📝 Schritt-für-Schritt Anleitung

### Morgens: Projekt öffnen und Updates holen

```bash
# Terminal in VSCode öffnen (Ctrl+`)
git pull                    # Neueste Änderungen von GitHub
./update-framework.sh       # Framework-Updates (wenn vorhanden)
```

### Arbeiten: Code schreiben und committen

#### A. Kleine Änderung (z.B. Bugfix)
1. Code ändern
2. `Ctrl+Shift+G` → Source Control
3. Review Changes (klick auf Dateinamen zeigt Diff)
4. Stage All Changes (+ Symbol oben)
5. Commit Message: `fix: Beschreibung des Bugfixes`
6. Commit (✓)
7. Push (↑)

#### B. Neues Feature
1. Neuen Branch erstellen:
   - `Ctrl+Shift+P` → "Git: Create Branch"
   - Name: `feature/mein-feature`
2. Code schreiben
3. Mehrere kleine Commits machen
4. Push Branch
5. Pull Request auf GitHub erstellen

### Abends: Arbeit sichern

```bash
git add .
git commit -m "wip: Zwischenstand"
git push
```

## 🔥 VSCode Git Shortcuts

| Aktion | Shortcut | Was passiert |
|--------|----------|--------------|
| Source Control | `Ctrl+Shift+G` | Git Panel öffnen |
| Stage File | `Ctrl+Enter` in Datei | Datei stagen |
| Commit | `Ctrl+Enter` in Message | Commit erstellen |
| Terminal | `Ctrl+\`` | Terminal öffnen |
| Command Palette | `Ctrl+Shift+P` | Alle Git-Befehle |

## 💡 VSCode Extensions für Git

### Must-Have:
1. **GitLens** - Zeigt Git-Historie inline
   - Install: Extensions → "GitLens" → Install
   - Zeigt: Wer hat wann was geändert

2. **Git Graph** - Visualisiert Git-History
   - Install: Extensions → "Git Graph" → Install
   - Super für Branch-Übersicht

### Optional aber nützlich:
- **GitHub Pull Requests** - PRs direkt in VSCode
- **Git History** - Detaillierte Historie

## 🎯 Praktisches Beispiel: Billing Feature hinzufügen

```bash
# 1. Projekt öffnen
cd "C:\...\dev\billing"
code .

# 2. Neuen Branch
git checkout -b feature/neue-rechnung

# 3. Code schreiben
# ... Änderungen in frontend/src/pages/NeueRechnung.tsx ...

# 4. In VSCode Source Control (Ctrl+Shift+G):
#    - Review changes
#    - Stage all (+)
#    - Message: "feat: Add neue Rechnung page"
#    - Commit (✓)

# 5. Push
git push -u origin feature/neue-rechnung

# 6. GitHub öffnen → Pull Request erstellen
```

## 🔄 Mit Framework arbeiten

### Framework-Updates holen:
```bash
# In jedem Projekt
./update-framework.sh
```

### Neue Prompts vom Framework nutzen:
```bash
# Claude Code kennt automatisch die Framework-Prompts
claude-code
> "Nutze die Security Guidelines vom Framework für Input Validation"
```

## ⚠️ Häufige Fehler vermeiden

### ❌ Falsch:
- Einzelne Dateien in VSCode öffnen
- Direkt auf main/master committen
- Große Commits mit vielen Änderungen
- Commit-Message: "fixes" oder "update"

### ✅ Richtig:
- Ganzes Projekt-Verzeichnis öffnen
- Feature-Branches nutzen
- Kleine, fokussierte Commits
- Beschreibende Commit-Messages

## 📊 Git Status in VSCode verstehen

### Status Bar (unten):
- `main` → Aktueller Branch
- `↑1` → 1 Commit zum Pushen
- `↓2` → 2 Commits zum Pullen
- `🔄` → Sync (Pull + Push)

### Source Control Icons:
- `M` → Modified (geändert)
- `U` → Untracked (neu)
- `D` → Deleted (gelöscht)
- `A` → Added (staged)
- `C` → Conflict (Merge-Konflikt)

## 🚀 Pro Workflow: VSCode + Docker + Git

```bash
# 1. Projekt öffnen
code .

# 2. Terminal Split (Ctrl+Shift+5)
# Terminal 1: Docker
docker compose up

# Terminal 2: Git
git status

# 3. Neue VSCode Instanz für Framework
code ../vibes-basics

# 4. Arbeiten mit beiden geöffnet
```

## 📁 Workspace für mehrere Projekte

### Multi-Root Workspace erstellen:
1. File → Add Folder to Workspace
2. Billing hinzufügen
3. Mietkalkulator hinzufügen
4. Framework hinzufügen
5. File → Save Workspace As → "meine-projekte.code-workspace"

### Vorteil:
- Alle Projekte in einer VSCode-Instanz
- Schneller Wechsel zwischen Projekten
- Globale Suche über alle Projekte

## 🎓 Learning Path

### Woche 1: Basics
- [ ] Source Control Panel nutzen
- [ ] Commits machen
- [ ] Push/Pull verstehen

### Woche 2: Branches
- [ ] Feature-Branches erstellen
- [ ] Zwischen Branches wechseln
- [ ] Merge via Pull Request

### Woche 3: Advanced
- [ ] Merge-Konflikte lösen
- [ ] Interactive Rebase
- [ ] Git Stash nutzen

## 🆘 Hilfe bei Problemen

### "Git push rejected":
```bash
git pull --rebase
git push
```

### "Uncommitted changes":
```bash
git stash        # Änderungen zwischenspeichern
git pull
git stash pop    # Änderungen wiederherstellen
```

### "Detached HEAD":
```bash
git checkout main  # Zurück zum Hauptbranch
```

## 📚 Nützliche Ressourcen

- VSCode Git Docs: https://code.visualstudio.com/docs/editor/versioncontrol
- GitHub Desktop (Alternative GUI): https://desktop.github.com/
- Git Cheat Sheet: https://education.github.com/git-cheat-sheet-education.pdf