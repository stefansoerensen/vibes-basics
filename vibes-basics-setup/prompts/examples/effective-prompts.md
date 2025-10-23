# Effektive Prompt-Beispiele

Real-World Beispiele von Prompts die gut mit Claude Code funktionieren.

## ✅ Beispiel 1: Einfache Data Processing App

**Prompt:**
```
Erstelle eine Python-App die CSV-Dateien von unserem ERP-System importiert, 
validiert und in eine PostgreSQL-Datenbank schreibt.

Requirements:
- Input: CSV mit Spalten: order_id, customer_name, amount, date
- Validierung: order_id muss eindeutig sein, amount > 0, date im Format YYYY-MM-DD
- Bei Fehlern: Fehlerhafte Zeilen in separate error.csv schreiben
- Logging: Alle Operationen loggen
- Idempotent: Mehrfaches Ausführen soll gleiche Daten nicht duplizieren

Tech-Stack: Python 3.11, pandas, psycopg2, FastAPI für optional API-Endpoint

Bitte:
1. Erstelle die Projektstruktur
2. Implementiere den Import mit Validierung
3. Füge Error Handling hinzu
4. Schreibe Unit Tests
```

**Warum das funktioniert:**
- ✅ Klare Requirements
- ✅ Konkrete Validation-Regeln
- ✅ Tech-Stack spezifiziert
- ✅ Edge Cases erwähnt (Idempotenz)
- ✅ Strukturierte Aufgabenliste

---

## ✅ Beispiel 2: Internal Dashboard

**Prompt:**
```
Ich brauche ein internes Dashboard das unsere Verkaufsdaten visualisiert.

Datenquelle: PostgreSQL-Datenbank mit Tabelle "sales" (date, product, revenue, region)

Features:
1. Übersicht mit KPIs: Gesamt-Revenue heute/diese Woche/dieser Monat
2. Line-Chart: Revenue-Trend letzte 30 Tage
3. Bar-Chart: Top 10 Products nach Revenue
4. Filter: Nach Region und Zeitraum

Security:
- Nur interne Nutzer (IP-Whitelist)
- Basic Auth fürs Frontend
- Read-only DB-Zugriff

Tech-Stack:
- Backend: FastAPI mit SQLAlchemy
- Frontend: React mit Recharts für Visualisierung
- Deployment: Docker Container

Starte mit:
1. Backend API für Daten-Abruf
2. React-Frontend mit Mock-Daten
3. Integration
4. Docker-Setup
```

**Warum das funktioniert:**
- ✅ User Stories implizit klar
- ✅ Security-Anforderungen von Anfang an
- ✅ Schrittweiser Ansatz
- ✅ Realistische Tech-Stack Auswahl

---

## ✅ Beispiel 3: Slack Bot für Alerts

**Prompt:**
```
Erstelle einen Slack Bot der uns benachrichtigt wenn bestimmte Schwellwerte 
in unserer Datenbank überschritten werden.

Use Case:
- Prüfe alle 5 Minuten die "orders"-Tabelle
- Alert wenn: Bestellungen letzte Stunde < 10 ODER durchschnittlicher Bestellwert < 50€
- Nachricht an #alerts Channel mit Details und Zeitstempel

Tech Details:
- Python-Script mit Scheduler (APScheduler)
- DB: PostgreSQL
- Slack: Webhook oder Bot Token (du entscheidest was besser ist)
- Deployment: läuft als systemd service

Error Handling:
- Bei DB-Fehler: Alert in Slack senden
- Bei Slack-Fehler: In Logfile schreiben
- Rate Limiting beachten (max 1 Alert pro Stunde für gleiche Bedingung)

Bitte erkläre mir auch wie ich den Bot deploye und überwache.
```

**Warum das funktioniert:**
- ✅ Konkreter Use Case
- ✅ Klare Trigger-Bedingungen
- ✅ Error-Szenarien durchdacht
- ✅ Deployment-Aspekt inkludiert
- ✅ Freiheit bei Implementierungsdetails

---

## ✅ Beispiel 4: API Integration Service

**Prompt:**
```
Wir brauchen einen Service der Daten von der Shopify API holt und in unsere 
Datenbank synchronisiert.

API: Shopify REST API (Products & Orders Endpoints)
Frequenz: Alle 15 Minuten
Ziel-DB: PostgreSQL

Workflow:
1. Hole neue/geänderte Products seit letztem Sync
2. Validiere und transformiere Daten
3. Upsert in unsere "products"-Tabelle
4. Gleiches für Orders
5. Logge Sync-Status und Statistiken

Wichtig:
- Nutze Shopify Webhooks wo möglich (für Echtzeit-Updates)
- Fallback: Polling wenn Webhook failed
- Speichere letzten Sync-Timestamp
- Bei API-Rate-Limit: Exponential Backoff
- Metrics: Anzahl synced items, Dauer, Fehlerrate

Tech:
- Python FastAPI
- Celery für Background Tasks
- Redis für Task Queue und Caching

Erstelle außerdem:
- API-Dokumentation
- Setup-Guide mit Shopify API-Key Setup
- Monitoring-Dashboard-Entwurf
```

**Warum das funktioniert:**
- ✅ Komplexer Real-World Case
- ✅ Robustheit von Anfang an (Backoff, Fallbacks)
- ✅ Performance-Aspekte (Caching, Background Jobs)
- ✅ Observability (Logging, Metrics)
- ✅ Vollständiges Paket (inkl. Dokumentation)

---

## ❌ Beispiel 5: Was NICHT gut funktioniert

**Schlechter Prompt:**
```
Mach mir eine App für Sales.
```

**Warum schlecht:**
- ❌ Viel zu vage
- ❌ Keine Requirements
- ❌ Keine Tech-Präferenzen
- ❌ Keine Use Cases
- ❌ Keine Constraints

**Bessere Version:**
```
Erstelle eine Sales-Tracking-App für unser Vertriebsteam (5 Personen).

Kernfunktionen:
- Sales reps können Deals erfassen (Name, Wert, Status, Abschlussdatum)
- Manager sehen Dashboard mit Pipeline und Forecast
- Export zu Excel für Reporting

Nutzer-Rollen:
- Sales Rep: Eigene Deals verwalten
- Manager: Alle Deals sehen

Tech: Python + SQLite (erstmal keine komplexe Infrastruktur nötig)

Starte mit einem einfachen CLI-Tool, später optional Web-UI.
```

---

## 🎯 Pattern für gute Prompts

### 1. Kontext geben
"Wir sind ein E-Commerce Unternehmen mit 50 Mitarbeitern..."

### 2. Problem beschreiben
"Aktuell machen wir X manuell, das dauert 2 Stunden pro Tag..."

### 3. Lösung skizzieren
"Ich stelle mir vor: Eine App die Y automatisiert..."

### 4. Requirements auflisten
- Funktionale Anforderungen
- Nicht-funktionale Anforderungen (Performance, Security)
- Constraints

### 5. Tech-Präferenzen angeben
"Wir nutzen bereits Python 3.11 und PostgreSQL..."

### 6. Deliverables definieren
"Ich brauche: Code, Tests, README, Docker-Setup"

---

## 💡 Prompt-Verbesserungs-Tipps

### Von vage zu konkret:
❌ "Mach eine Dashboard"  
✅ "Erstelle ein Dashboard mit KPIs A, B, C und Charts X, Y, Z"

### Von implizit zu explizit:
❌ "Die App soll sicher sein"  
✅ "Implementiere Input-Validierung, SQL-Injection-Schutz, und nutze Environment-Variablen für Secrets"

### Von monolithisch zu schrittweise:
❌ "Baue die komplette App"  
✅ "Starte mit Backend-API, dann Frontend, dann Deployment"

### Feedback-Loop nutzen:
Nach der ersten Response:
"Das sieht gut aus! Füge noch Error-Handling für Fall X hinzu..."

---

## 📚 Weitere Ressourcen

Mehr zur effektiven Prompt-Erstellung:
- `/prompts/templates/` - Fertige Templates zum Ausfüllen
- Claude Documentation: https://docs.claude.com (Prompt Engineering Guide)
- Team-Learnings: Dokumentiere was in deinen Projekten gut funktioniert hat
