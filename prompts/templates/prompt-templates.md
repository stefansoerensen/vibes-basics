# Prompt Templates

Wiederverwendbare Prompt-Bausteine für häufige Aufgaben in der App-Entwicklung.

## 🎯 Projekt-Start Template

```
Ich möchte eine App entwickeln für: [BESCHREIBUNG DES PROBLEMS]

Zielgruppe: [WER NUTZT DIE APP]
Hauptfunktionen: [WAS SOLL DIE APP KÖNNEN]
Constraints: [TECHNISCHE/ZEITLICHE EINSCHRÄNKUNGEN]

Hilf mir dabei:
1. Die Requirements zu schärfen
2. Einen passenden Tech-Stack zu wählen
3. Eine Projekt-Struktur aufzusetzen
4. Die ersten Schritte zu planen

Security-Anforderungen: [BESONDERE SICHERHEITSASPEKTE]
```

---

## 🔧 Feature-Entwicklung Template

```
Feature: [NAME DES FEATURES]

Beschreibung: [WAS SOLL DAS FEATURE TUN]

User Story:
Als [ROLLE] möchte ich [AKTION] um [ZIEL] zu erreichen.

Akzeptanzkriterien:
- [ ] [KRITERIUM 1]
- [ ] [KRITERIUM 2]
- [ ] [KRITERIUM 3]

Edge Cases:
- [EDGE CASE 1]
- [EDGE CASE 2]

Bitte implementiere dieses Feature mit:
- Input-Validierung
- Error Handling
- Tests
- Dokumentation
```

---

## 🐛 Bug-Fix Template

```
Bug: [KURZE BESCHREIBUNG]

Aktuelles Verhalten:
[WAS PASSIERT]

Erwartetes Verhalten:
[WAS SOLLTE PASSIEREN]

Schritte zum Reproduzieren:
1. [SCHRITT 1]
2. [SCHRITT 2]
3. [SCHRITT 3]

Fehler-Output:
```
[FEHLERMELDUNG/LOGS]
```

Relevante Code-Dateien:
- [DATEI 1]
- [DATEI 2]

Bitte:
1. Analysiere die Ursache
2. Schlage eine Lösung vor
3. Implementiere den Fix
4. Füge Tests hinzu um Regression zu vermeiden
```

---

## 🔒 Security Review Template

```
Bitte führe ein Security Review durch für: [COMPONENT/FEATURE]

Fokusgebiete:
- [ ] Input-Validierung
- [ ] Authentication/Authorization
- [ ] SQL-Injection Risiken
- [ ] XSS Vulnerabilities
- [ ] CSRF Protection
- [ ] Secrets Management
- [ ] Dependencies (bekannte CVEs)

Code-Bereiche:
- [DATEI/FUNKTION 1]
- [DATEI/FUNKTION 2]

Bitte identifiziere:
1. Potenzielle Sicherheitslücken
2. Best Practice Violations
3. Empfohlene Fixes (priorisiert nach Schweregrad)
```

---

## 📊 Code Review Template

```
Bitte reviewe folgenden Code: [DATEI/FUNKTION]

Review-Aspekte:
- [ ] Code-Qualität und Lesbarkeit
- [ ] Performance
- [ ] Error Handling
- [ ] Tests vorhanden und sinnvoll
- [ ] Dokumentation
- [ ] Best Practices
- [ ] Potenzielle Bugs

Kontext:
[HINTERGRUND INFORMATIONEN]

Bitte gib:
1. Positive Aspekte
2. Verbesserungsvorschläge
3. Kritische Issues (falls vorhanden)
4. Alternative Ansätze (falls sinnvoll)
```

---

## 🚀 Deployment-Vorbereitung Template

```
App: [APP NAME]
Environment: [DEV/STAGING/PROD]

Bitte hilf mir bei der Deployment-Vorbereitung:

1. Deployment-Checklist erstellen
2. Environment-Konfiguration aufsetzen
3. Docker/Container-Setup (falls nötig)
4. CI/CD Pipeline skizzieren
5. Monitoring und Logging konfigurieren
6. Rollback-Strategie definieren

Infrastruktur:
- Hosting: [PLATFORM]
- Database: [DB-TYPE]
- Besonderheiten: [SPEZIELLE ANFORDERUNGEN]
```

---

## 🧪 Testing Template

```
Feature/Component: [NAME]

Bitte erstelle Tests für:
- [ ] Unit Tests (einzelne Funktionen)
- [ ] Integration Tests (Zusammenspiel)
- [ ] End-to-End Tests (User Flows)

Test-Szenarien:
1. Happy Path: [NORMALE NUTZUNG]
2. Edge Cases: [GRENZFÄLLE]
3. Error Cases: [FEHLERHAFTE EINGABEN]

Testing Framework: [pytest/jest/...]

Erwartete Test-Coverage: [%]
```

---

## 📖 Dokumentation Template

```
Bitte erstelle Dokumentation für: [APP/FEATURE]

Zielgruppe: [ENTWICKLER/ENDNUTZER/BEIDE]

Benötigte Abschnitte:
1. Übersicht (Was macht die App?)
2. Setup & Installation
3. Konfiguration
4. Nutzung (mit Beispielen)
5. API-Referenz (falls zutreffend)
6. Troubleshooting
7. FAQ

Format: [README.md/Wiki/API Docs]

Stil: [Technisch/User-Friendly/Beide]
```

---

## 🔄 Refactoring Template

```
Code-Bereich für Refactoring: [DATEI/MODUL]

Gründe für Refactoring:
- [ ] Code-Duplizierung
- [ ] Komplexität zu hoch
- [ ] Schlecht testbar
- [ ] Performance-Probleme
- [ ] Wartbarkeit
- [ ] [ANDERER GRUND]

Constraints:
- Funktionalität muss identisch bleiben
- Bestehende Tests müssen weiterhin funktionieren
- [WEITERE CONSTRAINTS]

Bitte:
1. Analysiere den aktuellen Code
2. Identifiziere Verbesserungspotential
3. Schlage Refactoring-Strategie vor
4. Implementiere schrittweise
5. Verifiziere mit Tests
```

---

## 💡 Verwendungshinweise

### Template anpassen
Kopiere das relevante Template und fülle die Platzhalter aus. Lösche irrelevante Abschnitte.

### Template kombinieren
Mehrere Templates können kombiniert werden, z.B. Feature-Entwicklung + Testing.

### Template erweitern
Füge projekt-spezifische Abschnitte hinzu basierend auf deinen Erfahrungen.

### Best Practices
- Sei so spezifisch wie möglich
- Füge Kontext hinzu
- Liste alle Constraints auf
- Gib Beispiele wo sinnvoll

---

**Tipp**: Diese Templates sind Ausgangspunkte. Passe sie an deine Team-Konventionen und Projekt-Bedürfnisse an.
