# Phase 6: Operational Intelligence

**Status**: 🚧 In Progress
**Started**: Iteration 50
**Target**: 3 commands
**Theme**: Deeper operational insights, service intelligence, and usage optimization

---

## Overview

Phase 6 focuses on operational intelligence capabilities that provide deeper insights into service behavior, distributed traces, and platform usage. These commands enable engineers and SREs to understand complex distributed systems, optimize performance, and manage costs effectively.

### Why Phase 6?

After implementing:
- Phase 1: Service management & cloud native (7 commands)
- Phase 2: Platform & administration (7 commands)
- Phase 3: Authentication & compliance (2 commands)
- Phase 4: SRE & reliability (3 commands)
- Phase 5: Data management & organization (3 commands)

Phase 6 addresses the need for deeper operational intelligence. While we have query commands (APM, logs, metrics) and management commands (monitors, incidents, SLOs), we need tools that provide sophisticated analysis of service behavior, trace-level insights, and usage optimization.

---

## Phase 6 Commands

### 1. spans (Priority: HIGH)
**Command**: `dd spans`
**API**: `/api/v2/spans/analytics` and `/api/v1/trace/search`
**Complexity**: Medium-High

Query APM spans for detailed distributed trace analysis, latency investigation, and service call patterns.

**Actions**:
- `search` - Search spans with filtering by service, operation, resource
- `analytics` - Aggregate span analytics (p95, p99 latencies, error rates)
- `list` - List recent spans with details
- `breakdown` - Breakdown spans by dimension (service, resource, status)
- `latency` - Analyze latency distribution and outliers
- `errors` - Find spans with errors and analyze patterns

**Use Cases**:
- Latency investigation: Find slow spans in distributed traces
- Error analysis: Identify error patterns across services
- Service performance: Analyze span durations by service/operation
- Resource bottlenecks: Find slow database queries or API calls
- Trace sampling: Understand span sampling and coverage

**Integration**:
- Works with apm command (trace-level analysis)
- Complements health command (performance investigation)
- Integrates with services catalog (service-level insights)

**API Endpoints**:
```
POST /api/v2/spans/analytics/aggregate    Aggregate span analytics
POST /api/v1/trace/search                 Search traces and spans
GET  /api/v2/spans/events                 Query span events
```

**Example Output**:
```
Span Analytics: payment-service
──────────────────────────────────────────
Operation: checkout.process_payment
Time Range: Last 1 hour

Latency Distribution:
  p50: 245ms
  p75: 389ms
  p90: 542ms
  p95: 687ms
  p99: 1,234ms

Total Spans: 45,678
Error Rate: 2.3% (1,050 errors)
Throughput: 12.7 spans/sec

Top Errors:
  1. PaymentGatewayTimeout (567 spans) - 54%
  2. InvalidCardError (312 spans) - 30%
  3. InsufficientFunds (171 spans) - 16%

Slowest Resources:
  1. POST /api/v1/charge (avg: 1,123ms)
  2. SELECT payment_methods (avg: 456ms)
  3. GET /risk-check (avg: 234ms)
```

---

### 2. service-map (Priority: MEDIUM-HIGH)
**Command**: `dd service-map`
**API**: `/api/v1/service_dependencies` and `/api/v2/services`
**Complexity**: Medium-High

Visualize and analyze service dependencies, call patterns, and service topology.

**Actions**:
- `graph` - Display service dependency graph (ASCII visualization)
- `dependencies` - List service dependencies (upstream/downstream)
- `calls` - Analyze service-to-service call patterns
- `health` - Service dependency health matrix
- `critical-path` - Identify critical path services
- `orphans` - Find orphaned or unused services

**Use Cases**:
- Architecture understanding: Map service dependencies
- Impact analysis: Understand blast radius of service changes
- Performance debugging: Trace slow requests through service chain
- Dependency management: Identify tightly coupled services
- Service cleanup: Find unused services

**Integration**:
- Works with catalog command (service metadata)
- Complements spans command (call-level analysis)
- Integrates with health command (service health visualization)

**API Endpoints**:
```
GET /api/v1/service_dependencies    Get service dependencies
GET /api/v2/services                List services with metadata
GET /api/v2/services/{service}/dependencies    Get service deps
```

**Example Output**:
```
Service Dependencies: api-gateway
──────────────────────────────────────────

Upstream Services (3):
  → frontend-web (HTTP)
  → mobile-app (HTTP)
  → internal-admin (HTTP)

Downstream Services (5):
  api-gateway → auth-service (HTTP) - p95: 45ms
  api-gateway → user-service (HTTP) - p95: 78ms
  api-gateway → payment-service (HTTP) - p95: 234ms
  api-gateway → inventory-service (HTTP) - p95: 56ms
  api-gateway → notification-service (Async) - p95: 12ms

Service Map (ASCII):
┌─────────────┐
│ frontend-web│───┐
└─────────────┘   │
┌─────────────┐   │  ┌──────────────┐
│ mobile-app  │───┼─→│ api-gateway  │
└─────────────┘   │  └──────────────┘
┌─────────────┐   │         │
│ internal-   │───┘         ├──→ auth-service
│ admin       │             ├──→ user-service
└─────────────┘             ├──→ payment-service
                            ├──→ inventory-service
                            └──→ notification-service

Critical Path:
  frontend-web → api-gateway → payment-service (longest latency)

Health Matrix:
  ✅ auth-service: healthy (0.1% errors)
  ✅ user-service: healthy (0.2% errors)
  ⚠️  payment-service: degraded (2.3% errors)
  ✅ inventory-service: healthy (0.3% errors)
  ✅ notification-service: healthy (0.1% errors)
```

---

### 3. usage-insights (Priority: MEDIUM)
**Command**: `dd usage-insights`
**API**: `/api/v1/usage` and `/api/v2/usage/costs`
**Complexity**: Medium

Analyze Datadog usage patterns, costs, and optimization recommendations.

**Actions**:
- `summary` - Usage and cost summary across products
- `hosts` - Analyze host-level usage and costs
- `metrics` - Custom metrics usage and cardinality
- `logs` - Log ingestion volume and costs
- `spans` - APM span usage and costs
- `optimize` - Get optimization recommendations
- `forecast` - Forecast future usage and costs

**Use Cases**:
- Cost optimization: Identify high-cost areas
- Usage tracking: Monitor usage trends over time
- Budget planning: Forecast future costs
- Metric optimization: Reduce custom metric cardinality
- Log optimization: Optimize log sampling and retention
- Span optimization: Optimize APM trace sampling

**Integration**:
- Works with cost command (extends basic cost features)
- Complements metrics command (cardinality analysis)
- Integrates with logs command (volume analysis)

**API Endpoints**:
```
GET /api/v1/usage/hosts                     Host usage
GET /api/v1/usage/logs                      Log usage
GET /api/v1/usage/timeseries                Metrics usage
GET /api/v1/usage/traces                    APM usage
GET /api/v2/usage/application_security      Security usage
```

**Example Output**:
```
Usage Insights Summary
──────────────────────────────────────────
Time Period: January 2026

Overall Usage:
  Infrastructure: 450 hosts
  Custom Metrics: 12,450 active metrics
  Log Ingestion: 2.3 TB/day
  APM Spans: 450M spans/day

Estimated Monthly Cost: $45,670

Breakdown by Product:
  Infrastructure Monitoring: $15,200 (33%)
  APM & Distributed Tracing: $18,900 (41%)
  Log Management: $8,950 (20%)
  Custom Metrics: $2,620 (6%)

Top Cost Drivers:
  1. APM spans from payment-service: $8,450/month
  2. High-cardinality user_id tag: $3,200/month
  3. Debug logs in production: $2,800/month

Optimization Recommendations:
  ⚡ Reduce payment-service span sampling to 50% → Save $4,200/month
  ⚡ Remove user_id tag from metrics → Save $3,200/month
  ⚡ Filter debug logs in production → Save $2,800/month
  ⚡ Consolidate redundant metrics → Save $1,500/month

  Total Potential Savings: $11,700/month (26%)

Usage Trends (Last 90 Days):
  Hosts: +12% (402 → 450)
  Metrics: +8% (11,500 → 12,450)
  Logs: +15% (2.0 TB → 2.3 TB)
  Spans: +5% (428M → 450M)

Forecast (Next 30 Days):
  Estimated Cost: $47,800 (+4.7%)
  Primary Growth: Log volume (+18%)
```

---

## Implementation Priority

### Must-Have (3 commands)
1. **spans** - Deep trace analysis is critical for distributed systems
2. **service-map** - Service dependencies are essential for understanding architecture
3. **usage-insights** - Cost optimization is always important

All three commands provide high value and are feasible to implement.

---

## API Research Status

### APIs to Verify
- 🔍 Spans Analytics API (v2) - Verify aggregation capabilities
- 🔍 Service Dependencies API (v1) - Check data availability
- 🔍 Usage API endpoints - Verify cost data access

### Known APIs (From Documentation)
- ✅ APM/Traces APIs - Well documented
- ✅ Service Catalog API - Mature
- ✅ Usage/Metering APIs - Stable

---

## Success Criteria

Phase 6 will be considered complete when:
1. ✅ All 3 commands implemented with full functionality
2. ✅ Comprehensive help documentation for each command
3. ✅ JSON output support for automation
4. ✅ Integration examples with existing commands
5. ✅ Build successful, all commands tested
6. ✅ Git commits with detailed messages
7. ✅ Phase 6 completion documentation

---

## Technical Approach

### Command Pattern (Consistent with Phases 1-5)
```go
type SpansCommand struct {
    flags   *flag.FlagSet
    action  string
    service string
    operation string
    resource string
    from    string
    to      string
    // ... action-specific flags
    jsonOut bool
}

func (c *SpansCommand) Run(args []string) error {
    // 1. Parse flags
    // 2. Initialize Datadog client
    // 3. Execute action
    // 4. Format output (human or JSON)
    // 5. Return error or nil
}
```

### Client API Extensions
Add to `internal/client/datadog.go`:
```go
// Spans
func (c *Client) SearchSpans(query map[string]interface{}) ([]byte, error)
func (c *Client) AggregateSpans(query map[string]interface{}) ([]byte, error)
func (c *Client) GetSpanEvents(params map[string]string) ([]byte, error)

// Service Dependencies
func (c *Client) GetServiceDependencies() ([]byte, error)
func (c *Client) GetServiceDependenciesForService(service string) ([]byte, error)
func (c *Client) ListServices() ([]byte, error)

// Usage Insights
func (c *Client) GetHostUsage(params map[string]string) ([]byte, error)
func (c *Client) GetLogUsage(params map[string]string) ([]byte, error)
func (c *Client) GetMetricUsage(params map[string]string) ([]byte, error)
func (c *Client) GetTraceUsage(params map[string]string) ([]byte, error)
func (c *Client) GetUsageSummary(params map[string]string) ([]byte, error)
```

---

## Integration Examples

### Example 1: Performance Investigation
```bash
# 1. Identify slow service
dd health --service payment-service

# 2. Analyze span latencies
dd spans --action analytics \
  --service payment-service \
  --operation checkout.process_payment

# 3. Find slow resources
dd spans --action breakdown \
  --service payment-service \
  --group-by resource

# 4. Check service dependencies
dd service-map --action dependencies --service payment-service

# 5. Investigate upstream impact
dd service-map --action health --service payment-service
```

### Example 2: Architecture Understanding
```bash
# 1. Map all services
dd service-map --action graph

# 2. Analyze specific service dependencies
dd service-map --action dependencies --service api-gateway

# 3. Find critical path
dd service-map --action critical-path --service api-gateway

# 4. Check for orphaned services
dd service-map --action orphans

# 5. Analyze call patterns
dd spans --action search --service api-gateway --operation "*"
```

### Example 3: Cost Optimization
```bash
# 1. Get usage summary
dd usage-insights --action summary

# 2. Analyze high-cardinality metrics
dd usage-insights --action metrics

# 3. Check log volume
dd usage-insights --action logs

# 4. Review APM span usage
dd usage-insights --action spans

# 5. Get optimization recommendations
dd usage-insights --action optimize

# 6. Forecast future costs
dd usage-insights --action forecast
```

### Example 4: Error Investigation
```bash
# 1. Find error spans
dd spans --action errors \
  --service payment-service \
  --from 1h

# 2. Analyze error patterns
dd spans --action breakdown \
  --service payment-service \
  --filter "status:error" \
  --group-by error.type

# 3. Check service health
dd service-map --action health --service payment-service

# 4. Post incident event
dd events --action post \
  --title "Payment service errors" \
  --tags "incident,payment-service,errors"
```

---

## Documentation Requirements

Each command must include:
1. **Help Text**: Comprehensive usage, actions, options, examples
2. **Use Cases**: Real-world scenarios (3-5 per command)
3. **API Documentation**: Endpoint references
4. **Integration Notes**: How it works with other commands
5. **Output Examples**: Both human and JSON formats
6. **Performance Considerations**: Query optimization tips

---

## Timeline Estimate

**Per Command**: 1 iteration (following Phase 4-5 pattern)
- Iteration 50: Phase 6 planning + spans command
- Iteration 51: service-map command
- Iteration 52: usage-insights command
- Iteration 53: Phase 6 completion doc (if needed)

**Total**: 3-4 iterations

---

## Risk Assessment

### Medium Risk
- ⚠️ Spans API might require complex query building
- ⚠️ Service map visualization in ASCII might be challenging
- ⚠️ Usage/cost data might have access restrictions
- ⚠️ Large result sets might need pagination

### Low Risk
- ✅ APIs are documented and stable
- ✅ Consistent with existing command patterns
- ✅ No complex state management required

### Mitigation
- Start with simple query implementations
- Use basic ASCII visualization (can enhance later)
- Document data access requirements
- Implement pagination where needed
- Provide clear error messages for API limitations

---

## Next Phase Considerations

After Phase 6, consider:

**Option A: Developer Experience Enhancements**
- Interactive mode for commands
- Command history and favorites
- Auto-completion support
- Rich terminal formatting

**Option B: Automation & Scripting**
- Multi-command workflows
- Saved queries and templates
- Bulk operations
- Configuration management

**Option C: Advanced Analytics**
- Anomaly detection integration
- Trend analysis
- Forecasting and predictions
- Correlation analysis

**Option D: Compliance & Governance**
- Policy enforcement
- Access auditing
- Data residency checks
- Compliance reporting

---

## Conclusion

Phase 6 fills critical gaps in operational intelligence capabilities. These commands enable engineers and SREs to:
- Deeply analyze distributed traces at the span level
- Understand service architecture and dependencies
- Optimize platform usage and reduce costs
- Make data-driven decisions about performance and architecture

The commands integrate naturally with existing Phase 1-5 commands to provide complete operational intelligence workflows.

**Phase 6 Theme**: *"Deep operational insights for distributed systems"*

---

**Document Version**: 1.0
**Created**: January 23, 2026 (Iteration 50)
**Ralph Loop**: Active
**Status**: Plan Created, Ready for Implementation
