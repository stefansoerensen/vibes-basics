# Git Setup Anleitung

So richtest du das Repository ein:

## 🚀 Erste Schritte

### 1. Entpacke die Dateien
```bash
tar -xzf vibes-basics-repo.tar.gz
cd vibes-basics-setup
```

### 2. Git initialisieren
```bash
git init
git add .
git commit -m "Initial commit: Vibes Basics Workspace Setup

- System prompts for Claude Code
- Security guidelines for vibe coding
- Deployment strategies
- Project templates
- Prompt management system"
```

### 3. Mit deinem GitHub Repo verbinden
```bash
# Remote hinzufügen
git remote add origin https://github.com/stefansoerensen/vibes-basics.git

# Branch umbenennen (falls nötig)
git branch -M main

# Pushen (kann Credentials erfordern)
git push -u origin main
```

## 🔐 GitHub Authentication

**Option A: HTTPS mit Personal Access Token**
```bash
# Token erstellen: GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
# Scopes: repo (full control)

# Bei git push:
Username: stefansoerensen
Password: [dein-personal-access-token]
```

**Option B: SSH (empfohlen)**
```bash
# SSH Key generieren (falls nicht vorhanden)
ssh-keygen -t ed25519 -C "deine-email@example.com"

# SSH Key zu GitHub hinzufügen
# GitHub Settings → SSH and GPG keys → New SSH key
cat ~/.ssh/id_ed25519.pub

# Remote auf SSH umstellen
git remote set-url origin git@github.com:stefansoerensen/vibes-basics.git
```

## 📝 Nächste Schritte nach dem Push

### GitHub Repository einrichten

1. **Repository Settings**
   - Description: "Claude Code workspace for building enterprise apps"
   - Website: (optional)
   - Topics: claude, ai, llm, development, prompts, security

2. **Branch Protection (optional)**
   ```
   Settings → Branches → Add rule
   - Branch name pattern: main
   - ✓ Require pull request reviews before merging
   - ✓ Require status checks to pass
   ```

3. **Issues & Discussions aktivieren**
   ```
   Settings → General
   ✓ Issues
   ✓ Discussions
   ```

## 🔄 Workflow ab jetzt

### Änderungen machen
```bash
# Feature Branch erstellen
git checkout -b improve/security-checklist

# Dateien bearbeiten
# ... deine Änderungen ...

# Committen
git add .
git commit -m "improve: Enhanced SQL injection prevention examples"

# Pushen
git push origin improve/security-checklist

# Pull Request auf GitHub erstellen
```

### Mit Claude zusammenarbeiten

**Szenario:** Du möchtest einen Prompt verbessern

```markdown
Du zu mir: "Ich möchte den Base System Prompt um React-spezifische 
Guidelines erweitern - Hooks Best Practices, State Management, etc."

Ich: [Erstelle verbesserte Version]

Du: [Downloadest die neue Datei, ersetzt lokal, machst Commit]
```

**Oder direkter:**
```markdown
Du lädst die aktuelle Datei hier hoch und sagst:
"Verbessere diese Datei um XYZ"

Ich erstelle die neue Version direkt für dich
```

## 🎯 Tipps für effektive Zusammenarbeit

### 1. Kleine, fokussierte Commits
```bash
# ✅ Gut
git commit -m "improve: Add JWT authentication examples to API prompt"

# ❌ Zu groß
git commit -m "Updated everything"
```

### 2. Branch-Naming Convention
```
feat/       - Neue Features
improve/    - Verbesserungen
fix/        - Bug-Fixes
docs/       - Dokumentation
```

### 3. Pull Request Template
Erstelle `.github/pull_request_template.md`:
```markdown
## Änderungen
- ...

## Motivation
Warum ist diese Änderung wichtig?

## Getestet mit
- [ ] Projekt A
- [ ] Projekt B

## Metriken (falls Prompt-Änderung)
- Iterationen vorher: X
- Iterationen nachher: Y
```

## 📊 Nächste Schritte

Nach dem Setup:
1. Lies den QUICK_START.md
2. Erstelle dein erstes Projekt
3. Teste die Prompts
4. Gib Feedback über Issues/PRs

---

**Bei Fragen kannst du mich jederzeit fragen!** 🚀
