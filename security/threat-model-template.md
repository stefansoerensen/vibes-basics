# Threat Model Template

Nutze dieses Template um systematisch Bedrohungen für deine App zu identifizieren und zu bewerten.

## 🎯 App-Übersicht

**App-Name:** _________________

**Beschreibung:** (Was macht die App?)

**Daten-Klassifizierung:**
- [ ] Öffentlich
- [ ] Intern
- [ ] Vertraulich
- [ ] Streng vertraulich

**User-Typen:**
1. _________________
2. _________________
3. _________________

---

## 📊 STRIDE Threat Analysis

STRIDE ist ein Framework für systematische Bedrohungsanalyse:
- **S**poofing (Identitätsfälschung)
- **T**ampering (Manipulation)
- **R**epudiation (Abstreitbarkeit)
- **I**nformation Disclosure (Informationsleck)
- **D**enial of Service (Verfügbarkeitsangriff)
- **E**levation of Privilege (Rechte-Eskalation)

### 1. Spoofing - Identitätsfälschung

**Bedrohung:** Angreifer gibt sich als legitimer User aus

**Potenzielle Angriffsvektoren in deiner App:**
- [ ] Schwache Passwörter
- [ ] Session-Hijacking
- [ ] API-Key Theft
- [ ] Token-Replay-Attacks
- [ ] Andere: _________________

**Mitigations:**
- Starke Authentifizierung (MFA)
- Sichere Session-Management
- Token-Expiration
- _________________

**Risiko-Bewertung:**
- Wahrscheinlichkeit: [ ] Niedrig [ ] Mittel [ ] Hoch
- Impact: [ ] Niedrig [ ] Mittel [ ] Hoch [ ] Kritisch
- **Risiko-Score:** ___ (Likelihood × Impact)

---

### 2. Tampering - Datenmanipulation

**Bedrohung:** Angreifer verändert Daten oder Code

**Potenzielle Angriffsvektoren in deiner App:**
- [ ] SQL-Injection
- [ ] Code-Injection
- [ ] Parameter-Manipulation (URLs, Forms)
- [ ] File-Upload-Manipulation
- [ ] Man-in-the-Middle (MITM)
- [ ] Andere: _________________

**Mitigations:**
- Input-Validierung
- Prepared Statements
- TLS/HTTPS
- Integrity-Checks (Checksums)
- _________________

**Risiko-Bewertung:**
- Wahrscheinlichkeit: [ ] Niedrig [ ] Mittel [ ] Hoch
- Impact: [ ] Niedrig [ ] Mittel [ ] Hoch [ ] Kritisch
- **Risiko-Score:** ___

---

### 3. Repudiation - Abstreitbarkeit

**Bedrohung:** User kann Aktionen abstreiten (keine Nachvollziehbarkeit)

**Potenzielle Angriffsvektoren in deiner App:**
- [ ] Fehlendes Audit-Logging
- [ ] Unsignierte Transaktionen
- [ ] Keine Timestamps
- [ ] Andere: _________________

**Mitigations:**
- Comprehensive Logging
- Digital Signatures
- Audit-Trails
- Non-repudiation Mechanisms
- _________________

**Risiko-Bewertung:**
- Wahrscheinlichkeit: [ ] Niedrig [ ] Mittel [ ] Hoch
- Impact: [ ] Niedrig [ ] Mittel [ ] Hoch [ ] Kritisch
- **Risiko-Score:** ___

---

### 4. Information Disclosure - Datenlecks

**Bedrohung:** Unbefugter Zugriff auf sensible Daten

**Potenzielle Angriffsvektoren in deiner App:**
- [ ] Unverschlüsselte Datenübertragung
- [ ] SQL-Injection (Daten-Exfiltration)
- [ ] Fehlerhafte Access-Controls
- [ ] Verbose Error Messages
- [ ] Logs mit Secrets
- [ ] Directory Traversal
- [ ] Andere: _________________

**Mitigations:**
- Encryption at rest & in transit
- Least-Privilege Access Control
- Generic Error Messages
- Secret-Sanitization in Logs
- _________________

**Risiko-Bewertung:**
- Wahrscheinlichkeit: [ ] Niedrig [ ] Mittel [ ] Hoch
- Impact: [ ] Niedrig [ ] Mittel [ ] Hoch [ ] Kritisch
- **Risiko-Score:** ___

---

### 5. Denial of Service - Verfügbarkeitsangriff

**Bedrohung:** App wird überlastet und nicht mehr verfügbar

**Potenzielle Angriffsvektoren in deiner App:**
- [ ] Fehlende Rate-Limits
- [ ] Resource-Exhaustion (CPU, Memory)
- [ ] Large File-Uploads ohne Limit
- [ ] Algorithmic Complexity Attacks
- [ ] Database Connection Pool Exhaustion
- [ ] Andere: _________________

**Mitigations:**
- Rate Limiting
- Input-Size Limits
- Timeouts
- Auto-Scaling
- CAPTCHA für kritische Endpoints
- _________________

**Risiko-Bewertung:**
- Wahrscheinlichkeit: [ ] Niedrig [ ] Mittel [ ] Hoch
- Impact: [ ] Niedrig [ ] Mittel [ ] Hoch [ ] Kritisch
- **Risiko-Score:** ___

---

### 6. Elevation of Privilege - Rechte-Eskalation

**Bedrohung:** User erlangt höhere Rechte als vorgesehen

**Potenzielle Angriffsvektoren in deiner App:**
- [ ] Broken Access Control
- [ ] Insecure Direct Object References (IDOR)
- [ ] Missing Authorization Checks
- [ ] JWT-Manipulation
- [ ] Privilege Escalation via SQL-Injection
- [ ] Andere: _________________

**Mitigations:**
- Granular Authorization Checks
- Principle of Least Privilege
- Input-Validation
- Secure Token-Handling
- _________________

**Risiko-Bewertung:**
- Wahrscheinlichkeit: [ ] Niedrig [ ] Mittel [ ] Hoch
- Impact: [ ] Niedrig [ ] Mittel [ ] Hoch [ ] Kritisch
- **Risiko-Score:** ___

---

## 🗺️ Data Flow Diagram (DFD)

Zeichne die Datenflüsse in deiner App:

```
[User] ---(1) HTTPS Request--> [Web Server]
                                     |
                                     |(2) Query
                                     v
                                [Database]
                                     |
                                     |(3) External API Call
                                     v
                                [Third-Party Service]
```

**Für jeden Datenfluss:**
1. Welche Daten fließen? (Typ, Sensibilität)
2. Verschlüsselt oder Plaintext?
3. Wer kann den Flow abfangen/manipulieren?
4. Welche Validierung findet statt?

---

## 🎭 Attacker Personas

### Persona 1: Script Kiddie
**Skill-Level:** Niedrig  
**Motivation:** Spaß, Anerkennung  
**Tools:** Automatisierte Scanner (SQLmap, etc.)  
**Likely Attacks:** SQL-Injection, XSS, bekannte Vulnerabilities  

**Verteidigung:**
- Basic Security-Hygiene (Input-Validation, Updates)
- WAF (Web Application Firewall)

### Persona 2: Insider Threat
**Skill-Level:** Mittel  
**Motivation:** Finanzielle Bereicherung, Rache  
**Tools:** Legitimer Zugriff, Kenntnisse der Systeme  
**Likely Attacks:** Data Exfiltration, Privilege Abuse  

**Verteidigung:**
- Least-Privilege Access
- Audit-Logging
- Data Loss Prevention (DLP)

### Persona 3: Advanced Persistent Threat (APT)
**Skill-Level:** Hoch  
**Motivation:** Spionage, Sabotage  
**Tools:** Custom Exploits, Social Engineering, 0-Days  
**Likely Attacks:** Multi-Stage Attacks, Backdoors  

**Verteidigung:**
- Defense in Depth
- Threat Intelligence
- Incident Response Plan

---

## 🔥 High-Risk Scenarios

Liste spezifische Szenarien die für deine App besonders kritisch sind:

### Szenario 1: [Name]
**Beschreibung:** Was passiert?

**Impact:**
- Business: _________________
- User: _________________
- Compliance: _________________

**Likelihood:** [ ] Niedrig [ ] Mittel [ ] Hoch

**Current Controls:** (Welche Schutzmaßnahmen existieren bereits?)

**Gaps:** (Was fehlt?)

**Recommended Actions:**
1. _________________
2. _________________
3. _________________

---

## 📝 Action Items

Basierend auf dem Threat Model, priorisiere Security-Maßnahmen:

### Kritisch (sofort angehen)
- [ ] _________________
- [ ] _________________

### Hoch (nächster Sprint)
- [ ] _________________
- [ ] _________________

### Mittel (nächste 3 Monate)
- [ ] _________________
- [ ] _________________

### Niedrig (Backlog)
- [ ] _________________
- [ ] _________________

---

## 🔄 Review & Update

**Erstellt am:** _________________  
**Erstellt von:** _________________  
**Nächster Review:** _________________

**Review-Trigger:**
- [ ] Neue Features
- [ ] Architektur-Änderungen
- [ ] Security-Incidents
- [ ] Alle 6 Monate (regulär)

---

## 📚 Referenzen

- [Microsoft Threat Modeling Tool](https://www.microsoft.com/en-us/securityengineering/sdl/threatmodeling)
- [OWASP Threat Modeling](https://owasp.org/www-community/Threat_Modeling)
- [STRIDE Framework](https://docs.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats)

---

**Hinweis:** Dieses Threat Model ist ein lebendes Dokument. Update es wenn sich die App ändert oder neue Bedrohungen bekannt werden.
