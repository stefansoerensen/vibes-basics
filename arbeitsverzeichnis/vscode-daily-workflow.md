# 📝 VSCode Daily Workflow

## 🌅 MORGEN: Projekt starten

### 1. VSCode öffnen
- Start → VSCode
- File → Open Recent → billing (oder mietkalkulator)

### 2. Terminal in VSCode (`Ctrl+ö`)
```bash
git pull                    # Neueste Updates
./update-framework.sh       # Framework Updates
docker compose up -d        # Services starten
```

## 💻 TAGSÜBER: Arbeiten

### Beispiel: Neues Feature hinzufügen

#### 1. Neuen Branch erstellen
- Unten links auf 'main' klicken
- 'Create new branch'
- Name: `feature/meine-funktion`

#### 2. Code schreiben
- Dateien bearbeiten
- Speichern (`Ctrl+S`)

#### 3. Commit (wichtig: oft kleine Commits!)
- `Ctrl+Shift+G` → Source Control
- '+' bei allen Dateien
- Message: `feat: Neue Funktion hinzugefügt`
- ✓ klicken

#### 4. Push zu GitHub
- Sync Changes (↻ unten in Statusbar)

## 🌙 ABEND: Arbeit sichern

### 1. Alle Änderungen committen
```bash
git add .
git commit -m "wip: Tagesarbeit"
```

### 2. Push zu GitHub
```bash
git push
```

### 3. Docker stoppen
```bash
docker compose down
```

## 📊 STATUS VERSTEHEN

### Statusbar (unten in VSCode)
| Symbol | Bedeutung |
|--------|-----------|
| `main` | Aktueller Branch |
| `↑2` | 2 Commits zum Pushen |
| `↓3` | 3 Commits zum Pullen |
| `🔄` | Sync (Pull + Push) |

### Source Control Symbole
| Symbol | Bedeutung |
|--------|-----------|
| `M` | Modified (geändert) |
| `U` | Untracked (neue Datei) |
| `D` | Deleted (gelöscht) |
| `A` | Added (staged für commit) |

## 🚨 HÄUFIGE PROBLEME

### Problem: "Please commit your changes or stash them"
**Lösung:**
```bash
git stash        # Änderungen zwischenspeichern
git pull         # Updates holen
git stash pop    # Änderungen wiederherstellen
```

### Problem: "Failed to push"
**Lösung:**
```bash
git pull --rebase
git push
```

### Problem: Merge Konflikt
**Lösung:** 
- In VSCode → Source Control → Konflikt-Dateien
- Accept Current/Incoming wählen

## 💡 PRO-TIPPS

### 1. GitLens Extension installieren
- Extensions (`Ctrl+Shift+X`)
- 'GitLens' suchen → Install
- Zeigt wer wann was geändert hat

### 2. Multi-Root Workspace
- File → Add Folder to Workspace
- Alle 3 Projekte hinzufügen:
  - billing
  - mietkalkulator
  - vibes-basics
- Save Workspace As → `meine-projekte.code-workspace`

### 3. Terminal Split für Docker + Git
- Terminal → Split Terminal
- Links: `docker compose logs -f`
- Rechts: Git commands

## 🎯 Quick Reference: Wichtigste Shortcuts

| Aktion | Shortcut | Beschreibung |
|--------|----------|--------------|
| Source Control | `Ctrl+Shift+G` | Git Panel öffnen |
| Terminal | `Ctrl+ö` | Terminal öffnen/schließen |
| Command Palette | `Ctrl+Shift+P` | Alle Befehle |
| Save | `Ctrl+S` | Datei speichern |
| Save All | `Ctrl+K S` | Alle Dateien speichern |
| Stage & Commit | `Ctrl+Enter` | In Commit-Message Feld |

## 📝 Commit Message Konventionen

| Typ | Verwendung | Beispiel |
|-----|------------|----------|
| `feat:` | Neues Feature | `feat: Add user authentication` |
| `fix:` | Bugfix | `fix: Resolve login error` |
| `docs:` | Dokumentation | `docs: Update README` |
| `style:` | Formatierung | `style: Format code` |
| `refactor:` | Code-Umbau | `refactor: Simplify validation` |
| `test:` | Tests | `test: Add unit tests` |
| `chore:` | Wartung | `chore: Update dependencies` |
| `wip:` | Work in Progress | `wip: Partial implementation` |

## 🔄 Typischer Tagesablauf

```mermaid
graph LR
    A[VSCode öffnen] --> B[git pull]
    B --> C[Framework update]
    C --> D[Docker start]
    D --> E[Feature Branch]
    E --> F[Code schreiben]
    F --> G[Commit]
    G --> H[Push]
    H --> I[Pull Request]
    I --> J[Docker stop]
```

## ✨ Goldene Regeln

1. **Immer das ganze Projekt öffnen** - nie einzelne Dateien
2. **Kleine, häufige Commits** - besser 10 kleine als 1 großer
3. **Aussagekräftige Commit-Messages** - andere sollen verstehen was du gemacht hast
4. **Feature-Branches nutzen** - nie direkt auf main arbeiten
5. **Vor Feierabend pushen** - Arbeit immer sichern

---

*That's it! So arbeitest du effizient mit VSCode + GitHub!* 🚀