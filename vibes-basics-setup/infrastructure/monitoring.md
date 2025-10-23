# Monitoring & Observability

Praktischer Guide für Monitoring von kleinen bis mittleren Apps.

## 🎯 Die Drei Säulen der Observability

### 1. Metrics (Was passiert?)
Numerische Metriken über Zeit

### 2. Logs (Warum passiert es?)
Event-basierte Aufzeichnungen

### 3. Traces (Wo passiert es?)
Request-Flow durch das System

---

## 📊 Essential Metrics

### Golden Signals (Google SRE)

#### 1. Latency
Wie lange dauern Requests?

**Zu tracken:**
- P50 (Median)
- P95 (95% der Requests)
- P99 (99% der Requests)

**Beispiel Python/FastAPI:**
```python
from prometheus_client import Histogram
import time

request_duration = Histogram(
    'http_request_duration_seconds',
    'HTTP Request Duration',
    ['method', 'endpoint']
)

@app.middleware("http")
async def monitor_requests(request, call_next):
    start = time.time()
    response = await call_next(request)
    duration = time.time() - start
    
    request_duration.labels(
        method=request.method,
        endpoint=request.url.path
    ).observe(duration)
    
    return response
```

#### 2. Traffic
Wie viele Requests pro Sekunde?

**Zu tracken:**
- Requests/Second
- Active Users
- Requests per Endpoint

**Beispiel:**
```python
from prometheus_client import Counter

request_count = Counter(
    'http_requests_total',
    'Total HTTP Requests',
    ['method', 'endpoint', 'status']
)

@app.middleware("http")
async def count_requests(request, call_next):
    response = await call_next(request)
    
    request_count.labels(
        method=request.method,
        endpoint=request.url.path,
        status=response.status_code
    ).inc()
    
    return response
```

#### 3. Errors
Wie viele Requests schlagen fehl?

**Zu tracken:**
- Error Rate (%)
- Errors per Type (4xx vs 5xx)
- Exception Types

**Beispiel:**
```python
from prometheus_client import Counter

error_count = Counter(
    'http_errors_total',
    'Total HTTP Errors',
    ['method', 'endpoint', 'status']
)

@app.exception_handler(Exception)
async def handle_exception(request, exc):
    error_count.labels(
        method=request.method,
        endpoint=request.url.path,
        status=500
    ).inc()
    
    logger.error(f"Error: {exc}", exc_info=True)
    return JSONResponse(
        status_code=500,
        content={"message": "Internal Server Error"}
    )
```

#### 4. Saturation
Wie ausgelastet ist das System?

**Zu tracken:**
- CPU Usage (%)
- Memory Usage (%)
- Disk Usage (%)
- Database Connections
- Queue Length

---

## 📝 Logging Best Practices

### Strukturiertes Logging

**JSON-Format für bessere Durchsuchbarkeit:**

```python
import logging
import json
from datetime import datetime

class StructuredLogger:
    def __init__(self, name):
        self.logger = logging.getLogger(name)
        handler = logging.StreamHandler()
        handler.setFormatter(self.JSONFormatter())
        self.logger.addHandler(handler)
        self.logger.setLevel(logging.INFO)
    
    class JSONFormatter(logging.Formatter):
        def format(self, record):
            log_entry = {
                "timestamp": datetime.utcnow().isoformat(),
                "level": record.levelname,
                "logger": record.name,
                "message": record.getMessage(),
                "module": record.module,
                "function": record.funcName,
                "line": record.lineno
            }
            
            # Extra fields
            if hasattr(record, 'user_id'):
                log_entry['user_id'] = record.user_id
            if hasattr(record, 'request_id'):
                log_entry['request_id'] = record.request_id
            
            return json.dumps(log_entry)
    
    def info(self, message, **kwargs):
        self.logger.info(message, extra=kwargs)
    
    def error(self, message, **kwargs):
        self.logger.error(message, extra=kwargs, exc_info=True)

# Nutzung
logger = StructuredLogger(__name__)
logger.info("User logged in", user_id=123, ip="192.168.1.1")
```

### Was loggen?

**✅ Gute Candidates:**
- User Actions (Login, Logout, wichtige Operationen)
- API Calls (zu externen Services)
- Errors und Exceptions
- Performance-Bottlenecks
- Security Events (Failed Auth, Rate Limits)
- Business Events (Order placed, Payment processed)

**❌ Nicht loggen:**
- Passwörter
- API-Keys
- Tokens
- Credit Card Numbers
- Persönliche Gesundheitsdaten
- Zu viel in Produktion (Debug-Logs)

### Log-Levels richtig nutzen

```python
# DEBUG: Detaillierte Entwickler-Info (nur Dev)
logger.debug("SQL Query: SELECT * FROM users WHERE id=123")

# INFO: Normale Business-Events
logger.info("User 123 logged in")

# WARNING: Potenzielles Problem
logger.warning("API rate limit close to threshold", remaining=10)

# ERROR: Fehler der behandelt wurde
logger.error("Failed to send email", exc_info=True)

# CRITICAL: Schwerer Fehler, App instabil
logger.critical("Database connection lost!")
```

---

## 🔍 Distributed Tracing

Für Apps mit mehreren Services.

**Beispiel mit OpenTelemetry:**

```python
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from opentelemetry.exporter.jaeger.thrift import JaegerExporter

# Setup
trace.set_tracer_provider(TracerProvider())
tracer = trace.get_tracer(__name__)

jaeger_exporter = JaegerExporter(
    agent_host_name="localhost",
    agent_port=6831,
)

trace.get_tracer_provider().add_span_processor(
    BatchSpanProcessor(jaeger_exporter)
)

# Nutzung
@app.get("/api/users/{user_id}")
async def get_user(user_id: int):
    with tracer.start_as_current_span("get_user") as span:
        span.set_attribute("user_id", user_id)
        
        with tracer.start_as_current_span("db_query"):
            user = await db.get_user(user_id)
        
        with tracer.start_as_current_span("external_api"):
            profile = await fetch_profile(user_id)
        
        return {"user": user, "profile": profile}
```

---

## 🚨 Alerting Strategy

### Alert-Kategorien

**1. Critical (Sofort handeln)**
- Production-App down
- Error Rate > 10%
- Database unreachable

**Aktion:** Page on-call person (PagerDuty)

**2. High (Innerhalb 1 Stunde)**
- Error Rate > 5%
- P95 Latency > 2s
- Disk Space > 90%

**Aktion:** Slack/Teams Notification

**3. Warning (Innerhalb 24 Stunden)**
- Error Rate > 1%
- Memory Usage > 80%
- Certificate expires in < 30 days

**Aktion:** Email + Ticket erstellen

**4. Info (Monitoring only)**
- Deployment erfolgt
- Backup completed
- Scheduled Job ran

**Aktion:** Dashboard only

### Alert-Regeln (Prometheus)

```yaml
# alerts.yml
groups:
- name: app_alerts
  rules:
  
  # Critical
  - alert: HighErrorRate
    expr: |
      rate(http_errors_total[5m]) / rate(http_requests_total[5m]) > 0.05
    for: 2m
    labels:
      severity: critical
    annotations:
      summary: "High error rate detected"
      description: "Error rate is {{ $value | humanizePercentage }}"
  
  - alert: HighLatency
    expr: |
      histogram_quantile(0.95, http_request_duration_seconds) > 2
    for: 5m
    labels:
      severity: high
    annotations:
      summary: "High latency detected"
      description: "P95 latency is {{ $value }}s"
  
  # Warning
  - alert: HighMemoryUsage
    expr: |
      (node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) 
      / node_memory_MemTotal_bytes > 0.8
    for: 10m
    labels:
      severity: warning
    annotations:
      summary: "High memory usage"
      description: "Memory usage is {{ $value | humanizePercentage }}"
```

### Alert Fatigue vermeiden

**Best Practices:**
- Alerts nur für actionable Events
- Richtige Thresholds (nicht zu sensitiv)
- Aggregation über Zeit (for: 5m)
- Deduplizierung
- Regelmäßige Alert-Review

---

## 📈 Dashboards

### Hauptdashboard (Grafana)

**Panels:**

1. **System Health**
   - Status: ✅ Healthy / ⚠️ Degraded / ❌ Down
   - Uptime Percentage
   - Active Incidents

2. **Traffic**
   - Requests/Second (Timeseries)
   - Active Users
   - Top Endpoints

3. **Performance**
   - P50/P95/P99 Latency (Timeseries)
   - Response Time Heatmap

4. **Errors**
   - Error Rate (%)
   - Errors by Type (4xx vs 5xx)
   - Recent Errors (Table)

5. **Resources**
   - CPU Usage
   - Memory Usage
   - Database Connections

**Dashboard-as-Code (Grafana JSON):**
```json
{
  "dashboard": {
    "title": "App Overview",
    "panels": [
      {
        "title": "Request Rate",
        "type": "graph",
        "targets": [
          {
            "expr": "rate(http_requests_total[5m])"
          }
        ]
      }
    ]
  }
}
```

---

## 🔧 Monitoring-Setup

### Lightweight Stack (für kleine Apps)

**Components:**
- **Prometheus** - Metrics Collection
- **Grafana** - Visualization
- **Loki** - Log Aggregation (optional)

**docker-compose.yml:**
```yaml
version: '3.8'

services:
  prometheus:
    image: prom/prometheus:latest
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    ports:
      - "9090:9090"
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
  
  grafana:
    image: grafana/grafana:latest
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=${GRAFANA_PASSWORD}
    volumes:
      - grafana_data:/var/lib/grafana
      - ./grafana/dashboards:/etc/grafana/provisioning/dashboards
    depends_on:
      - prometheus
  
  loki:
    image: grafana/loki:latest
    ports:
      - "3100:3100"
    volumes:
      - loki_data:/loki

volumes:
  prometheus_data:
  grafana_data:
  loki_data:
```

**prometheus.yml:**
```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'app'
    static_configs:
      - targets: ['app:8000']
    metrics_path: '/metrics'
  
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
```

### Managed Solutions (für weniger Maintenance)

**Cloud-Native:**
- **Google Cloud Monitoring** (GCP)
- **CloudWatch** (AWS)
- **Azure Monitor** (Azure)

**SaaS:**
- **Datadog**
- **New Relic**
- **Sentry** (für Error Tracking)

---

## 🩺 Health Checks

### Types

**1. Liveness Probe**
Ist die App noch am Leben?

```python
@app.get("/health/live")
async def liveness():
    return {"status": "alive"}
```

**2. Readiness Probe**
Ist die App bereit Traffic zu empfangen?

```python
@app.get("/health/ready")
async def readiness():
    checks = {
        "database": await check_database(),
        "cache": await check_redis(),
        "external_api": await check_api()
    }
    
    all_healthy = all(checks.values())
    status_code = 200 if all_healthy else 503
    
    return JSONResponse(
        status_code=status_code,
        content={
            "status": "ready" if all_healthy else "not_ready",
            "checks": checks
        }
    )

async def check_database():
    try:
        await db.execute("SELECT 1")
        return True
    except Exception:
        return False
```

**3. Startup Probe**
Ist die App vollständig gestartet?

---

## 📊 Monitoring Metrics per Service-Type

### Web API

**Must-Have:**
- Request Rate
- Error Rate
- Latency (P50, P95, P99)
- Status Codes Distribution

**Nice-to-Have:**
- Concurrent Connections
- Request Size
- Response Size

### Background Jobs

**Must-Have:**
- Job Duration
- Success/Failure Rate
- Queue Length
- Job Lag (Zeit bis Processing)

**Nice-to-Have:**
- Retries
- Dead Letter Queue Size

### Database

**Must-Have:**
- Query Duration
- Connection Pool Usage
- Slow Queries Count

**Nice-to-Have:**
- Cache Hit Rate
- Lock Wait Time
- Deadlocks

---

## 🎯 Getting Started Checklist

**Phase 1: Basic (Tag 1)**
- [ ] Health Check Endpoint
- [ ] Basic Logging (Errors)
- [ ] Simple Uptime Monitor

**Phase 2: Standard (Woche 1)**
- [ ] Structured Logging
- [ ] Prometheus Metrics (Golden Signals)
- [ ] Grafana Dashboard
- [ ] Critical Alerts (App Down, High Error Rate)

**Phase 3: Advanced (Monat 1)**
- [ ] Distributed Tracing
- [ ] Log Aggregation (ELK/Loki)
- [ ] Comprehensive Alerts
- [ ] Incident Response Runbooks

---

## 📚 Weiterführende Ressourcen

- [Google SRE Book](https://sre.google/books/) - Monitoring Best Practices
- [Prometheus Best Practices](https://prometheus.io/docs/practices/)
- [The Twelve-Factor App - Logs](https://12factor.net/logs)
- [Grafana Tutorials](https://grafana.com/tutorials/)
