# Phase 3 Research: Command Opportunities

**Date:** January 23, 2026
**Current Status:** 35 commands implemented
**Phase 2 Complete:** 7/7 commands (100%)

---

## Current Command Inventory

### Query Operations (14 commands)
- context, apm, logs, metrics, llm, database, security, slos
- watchdog, catalog, rum, network, cicd, dora

### Management Operations (8 commands)
- incidents, monitors, downtimes, notebooks, dashboards
- workflows, synthetics

### Platform & Administration (5 commands)
- teams, users, roles, service-accounts, application-keys

### Infrastructure (3 commands)
- containers, kubernetes, serverless

### Collaboration (3 commands)
- cases, status-pages, on-call

### Smart Operations (2 commands)
- health, deploy

### FinOps (1 command)
- cost

**Total: 35 commands**

---

## Phase 3 Candidate Areas

### Option 1: API Keys & Authentication Management

**Commands to Add:**
1. **api-keys** - Manage Datadog API keys (DD_API_KEY values)
2. **audit-logs** - Query audit logs for compliance and security

**API Coverage Analysis:**

**api-keys (v2 API)**
- GET /api/v2/api_keys - List API keys ✓
- POST /api/v2/api_keys - Create API key ✓
- GET /api/v2/api_keys/{id} - Get API key ✓
- PATCH /api/v2/api_keys/{id} - Update API key ✓
- DELETE /api/v2/api_keys/{id} - Delete API key ✓

**audit-logs (v2 API)**
- POST /api/v2/audit/events/search - Search audit logs ✓
- GET /api/v2/audit/events/aggregate - Aggregate audit events ✓

**Value Assessment:**
- HIGH - Completes authentication triad (API keys + App keys + Service accounts)
- HIGH - Audit logs critical for compliance and security tracking
- Fits with Platform & Administration theme

**Complexity:** Medium

---

### Option 2: Events & Change Tracking

**Commands to Add:**
1. **events** - Query and manage Datadog events
2. **service-dependencies** - Query service dependency maps
3. **change-tracking** - Track deployments and changes

**API Coverage Analysis:**

**events (v1/v2 API)**
- GET /api/v1/events - Query events ✓
- POST /api/v1/events - Create event ✓
- GET /api/v1/events/{id} - Get event ✓
- Partial API support

**service-dependencies (v2 API)**
- Limited API support
- Mostly UI-driven features
- ⚠️ May have same issues as Phase 1 security commands

**change-tracking**
- No dedicated API
- Would need to aggregate from events, deployments, etc.
- ⚠️ Complex implementation

**Value Assessment:**
- MEDIUM-HIGH - Events useful for correlation
- MEDIUM - Dependencies valuable but limited API
- MEDIUM - Change tracking requires aggregation

**Complexity:** High

---

### Option 3: Integration Management

**Commands to Add:**
1. **integrations** - Manage cloud integrations (AWS, Azure, GCP)
2. **webhooks** - Manage webhook integrations
3. **slack-integrations** - Manage Slack connections

**API Coverage Analysis:**

**integrations (v1 API)**
- GET /api/v1/integration/aws - List AWS integrations ✓
- POST /api/v1/integration/aws - Create AWS integration ✓
- DELETE /api/v1/integration/aws - Delete AWS integration ✓
- Similar patterns for Azure, GCP
- Good coverage

**webhooks (v1 API)**
- GET /api/v1/integration/webhooks - List webhooks ✓
- POST /api/v1/integration/webhooks - Create webhook ✓
- PUT /api/v1/integration/webhooks - Update webhook ✓
- DELETE /api/v1/integration/webhooks - Delete webhook ✓
- Excellent coverage

**slack-integrations (v1 API)**
- GET /api/v1/integration/slack - Get Slack integration ✓
- POST /api/v1/integration/slack - Create Slack channel ✓
- DELETE /api/v1/integration/slack - Delete Slack channel ✓
- Good coverage

**Value Assessment:**
- HIGH - Cloud integrations critical for monitoring
- HIGH - Webhooks enable automation
- MEDIUM-HIGH - Slack widely used for notifications

**Complexity:** Medium

---

### Option 4: Metrics & Tags Management

**Commands to Add:**
1. **tags** - Manage host and metric tags
2. **metrics-metadata** - Manage metric metadata and descriptions
3. **metric-distributions** - Configure distribution metrics

**API Coverage Analysis:**

**tags (v1 API)**
- GET /api/v1/tags/hosts - Get all tags ✓
- GET /api/v1/tags/hosts/{host_name} - Get host tags ✓
- POST /api/v1/tags/hosts/{host_name} - Update host tags ✓
- DELETE /api/v1/tags/hosts/{host_name} - Delete host tags ✓
- Excellent coverage

**metrics-metadata (v1 API)**
- GET /api/v1/metrics/{metric_name} - Get metadata ✓
- PUT /api/v1/metrics/{metric_name} - Update metadata ✓
- Good coverage

**metric-distributions (v2 API)**
- GET /api/v2/metrics/{metric_name}/distributions - Query distributions ✓
- Limited to distributions specifically
- Partial coverage

**Value Assessment:**
- MEDIUM-HIGH - Tag management useful for organization
- MEDIUM - Metadata helps documentation
- MEDIUM - Distributions for specific use cases

**Complexity:** Low-Medium

---

### Option 5: SLO & Error Budget Enhancements

**Commands to Add:**
1. **slo-corrections** - Manage SLO corrections and adjustments
2. **error-budgets** - Query and analyze error budgets
3. **slo-history** - Query historical SLO data

**API Coverage Analysis:**

**slo-corrections (v1 API)**
- GET /api/v1/slo/correction - List corrections ✓
- POST /api/v1/slo/correction - Create correction ✓
- PATCH /api/v1/slo/correction/{id} - Update correction ✓
- DELETE /api/v1/slo/correction/{id} - Delete correction ✓
- Excellent coverage

**error-budgets**
- Derived from SLO API
- GET /api/v1/slo/{id}/history includes budget data ✓
- Could create dedicated command

**slo-history**
- GET /api/v1/slo/{id}/history ✓
- Good coverage

**Value Assessment:**
- HIGH - SLO corrections critical for accurate reporting
- HIGH - Error budgets key for SRE workflows
- MEDIUM - Historical data useful for analysis

**Complexity:** Low-Medium (leverages existing SLO infrastructure)

---

## Phase 3 Recommendations

### Primary Recommendation: Authentication & Compliance (Option 1)

**Rationale:**
1. **Completes Authentication Suite**
   - api-keys + application-keys + service-accounts = full auth management
   - Natural extension of Phase 2 Platform & Administration
   - High user value for security-conscious organizations

2. **Compliance Requirements**
   - Audit logs essential for SOC2, HIPAA, PCI-DSS
   - Tracks all platform changes
   - Security and compliance reporting

3. **Excellent API Coverage**
   - Both commands have full CRUD support
   - v2 APIs with good documentation
   - Proven API patterns

4. **Low-Medium Complexity**
   - Similar to Phase 2 commands
   - Familiar patterns and structures
   - Quick implementation

**Phase 3 Plan: Authentication & Compliance**
- **Target:** 2 commands (smaller focused phase)
- **Commands:** api-keys, audit-logs
- **Timeline:** 2 iterations (41-42)
- **Theme:** Complete authentication and add compliance tools

---

### Alternative: SLO Enhancements (Option 5)

**Rationale:**
1. **High Value for SRE Teams**
   - SLO corrections fix reporting issues
   - Error budgets drive decision-making
   - Historical analysis for trends

2. **Low Complexity**
   - Builds on existing 'slos' command
   - Simple API patterns
   - Quick wins

3. **Good API Coverage**
   - All endpoints available
   - v1 API, well-documented

**Could be Phase 4 focus**

---

### Defer: Integration Management (Option 3)

**Rationale:**
- High complexity due to many integration types
- Each cloud provider has different API patterns
- Better as dedicated future phase
- Requires extensive testing across providers

---

## Decision: Phase 3 Focus

**Selected:** Authentication & Compliance (Option 1)

**Commands to Implement:**
1. **api-keys** (Iteration 41)
2. **audit-logs** (Iteration 42)

**Benefits:**
- Natural continuation of Phase 2
- Completes authentication management
- Adds critical compliance capability
- Excellent API coverage
- Medium complexity (achievable)
- High practical value

**Success Criteria:**
- 2/2 commands delivered (100%)
- Full CRUD for api-keys
- Query and aggregate for audit-logs
- Comprehensive documentation
- Security considerations
- Consistent with Phase 2 patterns

