# Phase 5: Data Management & Organization

**Status**: 🚧 In Progress
**Started**: Iteration 46
**Target**: 3-4 commands
**Theme**: Data management, organization, and event tracking

---

## Overview

Phase 5 focuses on foundational data management and organizational capabilities that enhance the CLI's utility for day-to-day operations. These commands enable users to manage events, tags, integrations, and metrics - the building blocks of Datadog observability.

### Why Phase 5?

After implementing:
- Phase 1: Service management & cloud native
- Phase 2: Platform & administration
- Phase 3: Authentication & compliance
- Phase 4: SRE & reliability (SLO enhancements)

Phase 5 addresses a gap in data management and organization capabilities. While we have powerful query commands (APM, logs, metrics) and management commands (monitors, incidents, SLOs), we need tools to manage the underlying data structures and organizational elements.

---

## Phase 5 Commands

### 1. events (Priority: HIGH)
**Command**: `dd events`
**API**: `/api/v1/events` (GET, POST) and `/api/v2/events` (GET)
**Complexity**: Low-Medium

Query and post Datadog events for deployments, alerts, configuration changes, and custom notifications.

**Actions**:
- `list` - List recent events with filtering
- `get` - Get specific event details
- `post` - Post custom event (deployment, configuration change, etc.)
- `query` - Advanced event search with aggregation
- `tags` - List events by tags
- `priority` - Filter by priority (normal, low)

**Use Cases**:
- Post deployment events: `dd events --action post --title "Deploy v1.2.3" --tags "deploy,production"`
- Query recent alerts: `dd events --action list --tags "alert:true" --priority normal`
- Deployment correlation: Track deployments with errors/incidents
- Custom automation: Post events from CI/CD pipelines
- Event stream: Monitor real-time events for debugging

**Integration**:
- Works with deploy command (post deployment events)
- Complements incidents command (track incident timeline)
- Integrates with health command (event-based health signals)

**API Endpoints**:
```
GET  /api/v1/events                    List events
POST /api/v1/events                    Post event
GET  /api/v1/events/{event_id}         Get event
GET  /api/v2/events                    Query events with aggregation
```

**Example Output**:
```
Events (Last 24 hours)
─────────────────────────────────────────────────
ID: 1234567890
Title: Deploy production v1.2.3
Text: Deployed version 1.2.3 to production
Tags: deploy, production, v1.2.3
Priority: normal
Time: 2026-01-23 10:15:30

ID: 1234567891
Title: High error rate detected
Text: Error rate spike in payment service
Tags: alert, errors, payment-service
Priority: high
Time: 2026-01-23 10:18:45
```

---

### 2. tags (Priority: MEDIUM-HIGH)
**Command**: `dd tags`
**API**: `/api/v1/tags/hosts` and `/api/v1/tags/hosts/{host_name}`
**Complexity**: Low-Medium

Manage tags for hosts, containers, and services to enable proper organization and filtering across Datadog.

**Actions**:
- `list` - List all tags across infrastructure
- `host` - Get tags for specific host
- `add` - Add tags to host
- `remove` - Remove tags from host
- `update` - Update host tags
- `search` - Search for resources by tags

**Use Cases**:
- Host tagging: `dd tags --action add --host web-01 --tags "env:prod,team:platform"`
- Tag audit: List all tags in use across infrastructure
- Cleanup: Remove deprecated tags from hosts
- Migration: Bulk tag updates during infrastructure changes
- Discovery: Find all hosts with specific tags

**Integration**:
- Complements containers/kubernetes commands (tag-based filtering)
- Works with metrics command (tag-based metric queries)
- Integrates with catalog command (service tagging)

**API Endpoints**:
```
GET    /api/v1/tags/hosts                   List all tags
GET    /api/v1/tags/hosts/{host_name}       Get host tags
POST   /api/v1/tags/hosts/{host_name}       Add tags to host
PUT    /api/v1/tags/hosts/{host_name}       Update host tags
DELETE /api/v1/tags/hosts/{host_name}       Remove tags from host
```

**Example Output**:
```
Host Tags: web-prod-01
──────────────────────────────────────
env:production
team:platform
service:web-frontend
region:us-east-1
version:v1.2.3

Total tags: 5
Last updated: 2026-01-23 09:00:00
```

---

### 3. integrations (Priority: MEDIUM)
**Command**: `dd integrations`
**API**: `/api/v1/integration` (various endpoints)
**Complexity**: Medium

Manage Datadog integrations with cloud providers, services, and tools.

**Actions**:
- `list` - List all configured integrations
- `get` - Get specific integration configuration
- `aws` - Manage AWS integration
- `azure` - Manage Azure integration
- `gcp` - Manage GCP integration
- `slack` - Manage Slack integration
- `pagerduty` - Manage PagerDuty integration

**Use Cases**:
- Cloud integration: Verify AWS/Azure/GCP integration status
- Webhook management: Configure Slack/PagerDuty webhooks
- Integration audit: List all active integrations
- Troubleshooting: Check integration configuration
- Automation: Programmatically manage integrations

**Integration**:
- Supports health command (integration health checks)
- Complements monitors command (integration-based notifications)
- Works with incidents command (external ticketing integration)

**API Endpoints**:
```
GET  /api/v1/integration/aws                     List AWS integrations
GET  /api/v1/integration/azure                   List Azure integrations
GET  /api/v1/integration/slack                   Get Slack integration
POST /api/v1/integration/slack                   Create Slack integration
GET  /api/v1/integration/pagerduty               Get PagerDuty integration
POST /api/v1/integration/pagerduty               Create PagerDuty integration
```

**Example Output**:
```
Integrations
────────────────────────────────────────────────
AWS Integration
  Status: Active
  Account: 123456789012
  Regions: us-east-1, us-west-2
  Role ARN: arn:aws:iam::123456789012:role/DatadogIntegration

Azure Integration
  Status: Active
  Tenant: abc-def-ghi
  Subscriptions: 2

Slack Integration
  Status: Active
  Webhook: https://hooks.slack.com/services/...
  Channels: #alerts, #incidents
```

---

### 4. custom-metrics (Priority: LOW-MEDIUM) [OPTIONAL]
**Command**: `dd custom-metrics`
**API**: `/api/v1/metrics` (POST) and `/api/v1/series` (POST)
**Complexity**: Low-Medium

Post custom metrics to Datadog for business metrics, SLIs, or application-specific measurements.

**Actions**:
- `post` - Post single metric point
- `batch` - Post multiple metric points
- `metadata` - Manage metric metadata
- `list` - List custom metrics
- `search` - Search metrics by name/tags

**Use Cases**:
- Business metrics: Post revenue, conversion rates
- SLI tracking: Custom service level indicators
- Application metrics: Custom application measurements
- Testing: Post test metrics from CI/CD
- Automation: Programmatic metric submission

**Integration**:
- Works with metrics command (query posted metrics)
- Complements dashboards (visualize custom metrics)
- Supports SLOs command (custom SLI metrics)

**API Endpoints**:
```
POST /api/v1/series           Post time series data
POST /api/v1/metrics          Post single metric
GET  /api/v1/metrics          List active metrics
GET  /api/v1/search           Search metrics
```

**Example Output**:
```
Posted Metrics
──────────────────────────────────────────
Metric: my.app.revenue
Points: 1
Value: 12345.67
Tags: env:prod, currency:usd
Time: 2026-01-23 10:30:00

Status: ✅ Successfully posted
```

---

## Implementation Priority

### Must-Have (3 commands)
1. **events** - Core capability for deployment tracking and event correlation
2. **tags** - Essential for infrastructure organization
3. **integrations** - Critical for managing external connections

### Nice-to-Have (1 command)
4. **custom-metrics** - Useful but less critical (metrics API already accessible)

---

## API Research Status

### Verified APIs (Production Ready)
- ✅ Events API (v1 and v2) - Well documented, stable
- ✅ Tags API (v1) - Mature, widely used
- ✅ Integration APIs (v1) - Stable, per-integration endpoints

### APIs to Verify
- 🔍 Custom Metrics API - Verify POST capabilities and limitations

---

## Success Criteria

Phase 5 will be considered complete when:
1. ✅ All 3-4 commands implemented with full functionality
2. ✅ Comprehensive help documentation for each command
3. ✅ JSON output support for automation
4. ✅ Integration examples with existing commands
5. ✅ Build successful, all commands tested
6. ✅ Git commits with detailed messages
7. ✅ Phase 5 completion documentation

---

## Technical Approach

### Command Pattern (Consistent with Phases 1-4)
```go
type EventsCommand struct {
    flags   *flag.FlagSet
    action  string
    // Action-specific flags
    jsonOut bool
}

func (c *EventsCommand) Run(args []string) error {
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
// Events
func (c *Client) ListEvents(params map[string]string) ([]byte, error)
func (c *Client) GetEvent(eventID string) ([]byte, error)
func (c *Client) PostEvent(payload map[string]interface{}) ([]byte, error)

// Tags
func (c *Client) ListAllTags() ([]byte, error)
func (c *Client) GetHostTags(hostName string) ([]byte, error)
func (c *Client) AddHostTags(hostName string, tags []string) ([]byte, error)
func (c *Client) UpdateHostTags(hostName string, tags []string) ([]byte, error)
func (c *Client) RemoveHostTags(hostName string) error

// Integrations
func (c *Client) ListAWSIntegrations() ([]byte, error)
func (c *Client) ListAzureIntegrations() ([]byte, error)
func (c *Client) GetSlackIntegration() ([]byte, error)
func (c *Client) GetPagerDutyIntegration() ([]byte, error)

// Custom Metrics
func (c *Client) PostMetrics(payload map[string]interface{}) ([]byte, error)
func (c *Client) PostSeries(payload map[string]interface{}) ([]byte, error)
func (c *Client) SearchMetrics(query string) ([]byte, error)
```

---

## Integration Examples

### Example 1: Deployment Workflow
```bash
# 1. Check deployment safety
dd error-budgets --action status --slo-id "api-availability"

# 2. Post deployment event
dd events --action post \
  --title "Deploy API v2.1.0" \
  --text "Deployed version 2.1.0 to production" \
  --tags "deploy,production,v2.1.0"

# 3. Monitor health after deploy
dd health --service api --since-deploy

# 4. Check for new errors
dd events --action list --tags "alert:true" --priority high
```

### Example 2: Infrastructure Organization
```bash
# 1. List all hosts
dd containers --action list

# 2. Tag production hosts
dd tags --action add \
  --host web-prod-01 \
  --tags "env:prod,team:platform,criticality:high"

# 3. Verify tagging
dd tags --action host --host web-prod-01

# 4. Query metrics with new tags
dd metrics --query "avg:system.cpu.user{env:prod,team:platform}"
```

### Example 3: Integration Management
```bash
# 1. List all integrations
dd integrations --action list

# 2. Check AWS integration status
dd integrations --action aws

# 3. Verify Slack notifications
dd integrations --action slack

# 4. Test integration with monitor
dd monitors --action list --tag "integration:slack"
```

---

## Documentation Requirements

Each command must include:
1. **Help Text**: Comprehensive usage, actions, options, examples
2. **Use Cases**: Real-world scenarios (3-5 per command)
3. **API Documentation**: Endpoint references
4. **Integration Notes**: How it works with other commands
5. **Output Examples**: Both human and JSON formats

---

## Timeline Estimate

**Per Command**: 1 iteration (following Phase 4 pattern)
- Iteration 46: events command
- Iteration 47: tags command
- Iteration 48: integrations command
- Iteration 49: (optional) custom-metrics command or Phase 5 completion doc

**Total**: 3-4 iterations

---

## Risk Assessment

### Low Risk
- ✅ APIs are well-documented and stable
- ✅ Consistent with existing command patterns
- ✅ No complex state management required

### Medium Risk
- ⚠️ Integration APIs vary by provider (AWS, Azure, GCP, Slack, PagerDuty)
- ⚠️ Tag management might require bulk operations
- ⚠️ Custom metrics API might have rate limits

### Mitigation
- Start with simple implementations
- Add bulk operations in future enhancements if needed
- Document rate limits in help text
- Implement proper error handling for API failures

---

## Next Phase Considerations

After Phase 5, consider:

**Option A: Advanced Analytics**
- Query language enhancements
- Complex aggregations
- Time series analysis

**Option B: Workflow Enhancements**
- Multi-command workflows
- Saved queries/templates
- Automation scripts

**Option C: UI/UX Improvements**
- Interactive mode
- Rich formatting
- Progress indicators

**Option D: Testing & Quality**
- Unit tests for all commands
- Integration tests
- Performance benchmarks

---

## Conclusion

Phase 5 fills a critical gap in data management and organization capabilities. These commands enable users to:
- Track deployments and events systematically
- Organize infrastructure with tags
- Manage external integrations
- Post custom business/application metrics

The commands integrate naturally with existing Phase 1-4 commands to provide complete workflows for deployment tracking, infrastructure management, and observability organization.

**Phase 5 Theme**: *"Organize and track your observability data"*

---

**Document Version**: 1.0
**Created**: January 23, 2026 (Iteration 46)
**Ralph Loop**: Active
**Status**: Plan Approved, Ready for Implementation
