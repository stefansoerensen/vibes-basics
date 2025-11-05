# Claude Context Management System

## 🎯 Problem
Claude Code vergisst Kontext zwischen Commands (z.B. "nutze immer Docker")

## 💡 Lösung: Dynamisches Context-File

### 1. Projekt-Struktur
```
projekt/
├── .claude/
│   ├── context.yml          # Aktuelle Phase & Settings
│   ├── sticky-rules.md      # IMMER gültige Regeln
│   └── phase-prompts/        # Phasen-spezifische Prompts
│       ├── requirements.md
│       ├── development.md
│       └── deployment.md
```

### 2. Context File (.claude/context.yml)
```yaml
# Automatisch geladen bei jedem Claude Code Aufruf
current_phase: development
project_type: nextjs
environment: docker

rules:
  - ALWAYS use Docker for development
  - NEVER deploy without Docker
  - ALWAYS reference ADRs before decisions
  
active_adrs:
  - 001-docker-first
  - 003-testing-strategy
  - 007-deployment-process

last_session: session-004
last_decision: "Use PostgreSQL instead of MySQL"
```

### 3. Claude Wrapper Script (claude-vibes)
```bash
#!/bin/bash
# Wrapper für Claude Code mit automatischem Context

# 1. Lade Context
CONTEXT=$(cat .claude/context.yml)
STICKY=$(cat .claude/sticky-rules.md)
PHASE=$(yq '.current_phase' .claude/context.yml)
PHASE_PROMPT=$(cat .claude/phase-prompts/$PHASE.md)

# 2. Erstelle Combined Prompt
cat << EOF > /tmp/claude-prompt.md
## KONTEXT (IMMER BEACHTEN):
$STICKY

## AKTUELLE PHASE: $PHASE
$PHASE_PROMPT

## PROJECT CONTEXT:
$CONTEXT

## DEINE AUFGABE:
$@
EOF

# 3. Rufe Claude Code mit vollem Kontext
claude-code < /tmp/claude-prompt.md
```

### 4. Praktische Nutzung
```bash
# Statt:
claude-code "implement user auth"

# Nutze:
claude-vibes "implement user auth"
# → Claude bekommt AUTOMATISCH den kompletten Kontext
```

### 5. Phase-Wechsel Management
```bash
# switch-phase.sh
#!/bin/bash
PHASE=$1

# Update context.yml
yq -i ".current_phase = \"$PHASE\"" .claude/context.yml

# Log phase change
echo "[$(date)] Switched to phase: $PHASE" >> .claude/phase-log.txt

echo "✅ Switched to $PHASE phase"
echo "Claude will now use: .claude/phase-prompts/$PHASE.md"
```

### 6. Sticky Rules (NIEMALS vergessen)
```markdown
# .claude/sticky-rules.md

## 🔴 KRITISCHE REGELN (IMMER GÜLTIG):

1. **DOCKER FIRST**
   - ALLE Entwicklung in Docker
   - KEIN lokales `npm install` oder `pip install`
   - Docker Compose für ALLE Services

2. **ADR REFERENCE**
   - Prüfe ADRs vor Architektur-Entscheidungen
   - Erstelle neue ADR bei wichtigen Änderungen
   - Referenziere ADR-Nummer in Commits

3. **SESSION CONTINUITY**
   - Bei Context Limit: Session Summary erstellen
   - Nächste Session mit Summary starten
   - Decisions in ADRs dokumentieren

4. **TESTING**
   - Kein Deployment ohne Tests
   - Tests in Docker ausführen
   - Test-Results dokumentieren

5. **SECURITY**
   - Input Validation IMMER
   - Secrets nur via Environment
   - Security Checklist vor Production
```

### 7. Integration in setup-project.sh
```bash
# In setup-project.sh hinzufügen:

# Claude Context Setup
mkdir -p .claude/phase-prompts
cp $FRAMEWORK/templates/claude-context/* .claude/

# Initial context.yml
cat > .claude/context.yml << EOF
current_phase: requirements
project_type: $PROJECT_TYPE
environment: docker
rules:
  - ALWAYS use Docker
  - FOLLOW ADRs
active_adrs: []
last_session: session-001
EOF

# Install wrapper
cp $FRAMEWORK/scripts/claude-vibes /usr/local/bin/
chmod +x /usr/local/bin/claude-vibes

echo "✅ Claude Context Management installed"
echo "Use 'claude-vibes' instead of 'claude-code'"
```

## 🎯 Vorteile:

1. **Claude vergisst NIE wieder Docker**
2. **Automatischer Kontext bei jedem Aufruf**
3. **Phasen-spezifische Prompts**
4. **ADRs immer präsent**
5. **Session-Continuity eingebaut**

## 🚀 Quick Test:
```bash
# Nach Setup:
claude-vibes "show my current context"
# Claude sollte Docker, Phase, ADRs etc. kennen

# Phase wechseln:
./switch-phase.sh deployment
claude-vibes "prepare for production"
# Claude nutzt automatisch Deployment-Prompts
```