# KPI Dashboard Specification
## OMTAE Services - Real-Time Performance Monitoring

---

## Dashboard Architecture

### Access Levels

1. **Executive Dashboard**: High-level business metrics (CEO, Founder)
2. **Operations Dashboard**: Operational metrics (Operations Manager)
3. **Client Success Dashboard**: Client health and satisfaction (Account Managers)
4. **Agent Performance Dashboard**: AI agent metrics (Technical Lead)
5. **Client Portal**: Individual client performance (Clients)

---

## 1. Executive Dashboard

### Purpose
High-level view of business health and growth trajectory

### Key Metrics (Top Row - Big Numbers)

```
┌─────────────────┬─────────────────┬─────────────────┬─────────────────┐
│      MRR        │   MRR Growth    │   Active        │      LTV:CAC    │
│   $125,000      │     +18.2%      │   Clients       │      4.2:1      │
│                 │                 │      50         │                 │
│  ↑ $18,900 MoM  │  Target: +15%   │  ↑ 7 this mo    │  Target: 3:1    │
└─────────────────┴─────────────────┴─────────────────┴─────────────────┘
```

### Revenue Metrics (Chart Section)

**MRR Trend (Line Chart)**
- X-axis: Last 12 months
- Y-axis: MRR in dollars
- Lines: 
  - Actual MRR (blue)
  - Target MRR (dotted gray)
  - Forecast MRR (dotted blue)

**Revenue Breakdown (Stacked Bar Chart)**
- Starter Audits (one-time)
- Growth SEO Ops (recurring)
- Performance Ops (recurring)
- Add-ons

### Acquisition Funnel (Funnel Chart)

```
Prospects Discovered: 1,247
         ↓ 18% conversion
Audits Sold: 224
         ↓ 22% conversion  
MRR Clients: 50
```

**Conversion Metrics Table**:
| Stage | This Month | Last Month | Change | Target |
|-------|-----------|-----------|--------|--------|
| Prospect → Audit | 18% | 15% | +3% | 20% |
| Audit → MRR | 22% | 20% | +2% | 25% |
| Overall | 4.0% | 3.0% | +1% | 5% |

### Client Health (Pie Chart + Table)

**Client Distribution by Tier**:
- Starter Audit: 15 (one-time)
- Growth SEO Ops: 32 (64%)
- Performance Ops: 18 (36%)

**Client Health Score**:
| Health | Count | % | Trend |
|--------|-------|---|-------|
| 🟢 Excellent | 32 | 64% | ↑ |
| 🟡 Good | 12 | 24% | → |
| 🟠 At Risk | 4 | 8% | ↓ |
| 🔴 Critical | 2 | 4% | ↓ |

### Financial Metrics

**Key Financial KPIs**:
| Metric | Value | Target | Status |
|--------|-------|--------|--------|
| Gross Margin | 78% | 75% | ✅ |
| CAC | $487 | <$500 | ✅ |
| LTV | $2,045 | >$1,500 | ✅ |
| Churn Rate | 3.2% | <5% | ✅ |
| NRR | 112% | >100% | ✅ |

### Alerts & Action Items

**🚨 Alerts**:
- 2 clients at churn risk (action required)
- CAC increased 12% this week (monitor)
- Audit conversion rate below target (optimize)

**✅ Wins**:
- Hit $125K MRR milestone
- 7 new clients this month (record)
- NPS score improved to 8.7

---

## 2. Operations Dashboard

### Purpose
Monitor day-to-day operations and automation performance

### Automation Metrics (Top Row)

```
┌─────────────────┬─────────────────┬─────────────────┬─────────────────┐
│   Automation    │   Tasks         │   Pending       │   System        │
│      Rate       │   Completed     │   Approvals     │   Uptime        │
│      92%        │     1,247       │       12        │    99.8%        │
│  Target: 90%    │  ↑ 18% vs LW    │  Avg: 8         │  Target: 99.5%  │
└─────────────────┴─────────────────┴─────────────────┴─────────────────┘
```

### Discovery Pipeline

**Prospects Discovered (Line Chart)**
- Daily prospect discovery volume
- 7-day moving average
- Target line

**Qualification Funnel**:
| Stage | Count | % | Avg Time |
|-------|-------|---|----------|
| Discovered | 1,247 | 100% | - |
| Qualified | 892 | 71.5% | 2.3 hrs |
| Sales Ready | 224 | 18.0% | 4.7 days |
| Converted | 50 | 4.0% | 12.3 days |

### Outreach Performance

**Outreach Stats (This Month)**:
| Channel | Sent | Delivered | Opened | Clicked | Replied |
|---------|------|-----------|--------|---------|---------|
| Email | 3,247 | 3,189 (98%) | 1,147 (36%) | 412 (13%) | 287 (9%) |
| LinkedIn | 847 | 823 (97%) | - | 127 (15%) | 89 (11%) |
| SMS | 234 | 234 (100%) | - | - | 67 (29%) |

**Response Rate Trend (Line Chart)**:
- Email open rate
- Email reply rate
- LinkedIn reply rate
- SMS reply rate

### Workflow Status

**Active Workflows**:
| Workflow | Active | Completed | Failed | Avg Duration |
|----------|--------|-----------|--------|--------------|
| Prospect → Audit | 127 | 892 | 12 | 8.3 days |
| Call Booking | 34 | 224 | 8 | 3.2 days |
| Onboarding | 7 | 43 | 1 | 1.8 days |
| Monthly Delivery | 50 | 150 | 2 | 28.5 days |

**Workflow Health (Gauge Charts)**:
- Success Rate: 96.2% (target: 95%)
- On-Time Completion: 89.4% (target: 90%)
- Error Rate: 3.8% (target: <5%)

### Approval Queue

**Pending Approvals (Table)**:
| Type | Count | Oldest | Avg Wait Time |
|------|-------|--------|---------------|
| Bulk Outreach | 5 | 2.3 hrs | 1.1 hrs |
| Budget Overrun | 2 | 4.7 hrs | 3.2 hrs |
| Quality Flag | 3 | 1.2 hrs | 0.8 hrs |
| Custom Request | 2 | 6.1 hrs | 4.5 hrs |

**Approval Response Time (Line Chart)**:
- Average time to approval by type
- Target SLA line

---

## 3. Client Success Dashboard

### Purpose
Monitor client health, satisfaction, and performance

### Client Overview (Top Row)

```
┌─────────────────┬─────────────────┬─────────────────┬─────────────────┐
│   Active        │   Avg NPS       │   Churn Risk    │   Upsell        │
│   Clients       │    Score        │    Clients      │   Opportunities │
│      50         │      8.7        │       6         │       12        │
│  ↑ 7 this mo    │  ↑ 0.4 vs LM    │  ↓ 2 vs LM      │  ↑ 3 vs LM      │
└─────────────────┴─────────────────┴─────────────────┴─────────────────┘
```

### Client Health Matrix

**Client Health Grid (Scatter Plot)**:
- X-axis: Performance (SEO results)
- Y-axis: Satisfaction (NPS)
- Bubble size: MRR value
- Color: Health status

**Quadrants**:
- 🟢 Top Right: High Performance + High Satisfaction (Champions)
- 🟡 Top Left: Low Performance + High Satisfaction (At Risk)
- 🟠 Bottom Right: High Performance + Low Satisfaction (Opportunity)
- 🔴 Bottom Left: Low Performance + Low Satisfaction (Critical)

### Client Performance Summary

**Top Performers (This Month)**:
| Client | Service Tier | Traffic ↑ | Rankings ↑ | NPS | Health |
|--------|-------------|-----------|-----------|-----|--------|
| ABC Plumbing | Performance | +247% | +44 kw | 10 | 🟢 |
| XYZ HVAC | Growth | +189% | +28 kw | 9 | 🟢 |
| Smith Law | Performance | +156% | +37 kw | 9 | 🟢 |

**At-Risk Clients**:
| Client | Service Tier | Issue | Risk Score | Action |
|--------|-------------|-------|-----------|--------|
| Johnson Dental | Growth | No traffic growth | 0.82 | Call scheduled |
| Brown Contractors | Growth | Low engagement | 0.74 | Retention offer sent |

### Satisfaction Metrics

**NPS Distribution (Bar Chart)**:
- Promoters (9-10): 32 clients (64%)
- Passives (7-8): 12 clients (24%)
- Detractors (0-6): 6 clients (12%)
- **Net Promoter Score**: 52

**CSAT Trend (Line Chart)**:
- Monthly average CSAT score
- Target line (4.5)

### Retention & Churn

**Retention Metrics**:
| Metric | Value | Target | Status |
|--------|-------|--------|--------|
| Monthly Churn | 3.2% | <5% | ✅ |
| Annual Churn | 28% | <40% | ✅ |
| Retention Rate | 96.8% | >95% | ✅ |
| NRR | 112% | >100% | ✅ |

**Churn Reasons (Pie Chart)**:
- Budget constraints: 40%
- Not seeing results: 30%
- Business closed: 20%
- Other: 10%

---

## 4. Agent Performance Dashboard

### Purpose
Monitor AI agent performance and optimization opportunities

### Agent Activity (Top Row)

```
┌─────────────────┬─────────────────┬─────────────────┬─────────────────┐
│   Skills        │   Skill Runs    │   Success       │   Avg Exec      │
│   Executed      │   (24h)         │   Rate          │   Time          │
│      247        │     1,847       │    96.2%        │    12.3s        │
│  ↑ 23 vs LW     │  ↑ 18% vs LW    │  Target: 95%    │  ↓ 2.1s vs LW   │
└─────────────────┴─────────────────┴─────────────────┴─────────────────┘
```

### Skill Performance

**Top Skills by Volume (Bar Chart)**:
| Skill | Executions | Success Rate | Avg Time | Cost/Run |
|-------|-----------|--------------|----------|----------|
| lead-discovery | 127 | 97.2% | 28.3s | $0.42 |
| seo-audit | 89 | 94.4% | 847s | $1.87 |
| outreach-personalization | 412 | 98.9% | 4.2s | $0.08 |
| content-creation | 67 | 91.0% | 234s | $0.52 |

**Skill Success Rate Trend (Line Chart)**:
- Success rate over time by skill
- Target line (95%)

### Agent Efficiency

**Agent Utilization (Stacked Bar Chart)**:
| Agent | Active Time | Idle Time | Error Time | Utilization |
|-------|------------|-----------|-----------|-------------|
| Discovery Agent | 18.2h | 4.3h | 1.5h | 76% |
| Audit Agent | 14.7h | 7.8h | 1.5h | 61% |
| Outreach Agent | 21.3h | 2.1h | 0.6h | 89% |
| Delivery Agent | 19.8h | 3.4h | 0.8h | 83% |

**Cost Efficiency**:
| Agent | API Costs | Compute Costs | Total Cost | Cost/Task |
|-------|-----------|---------------|-----------|-----------|
| Discovery | $127.34 | $23.12 | $150.46 | $1.18 |
| Audit | $234.67 | $45.23 | $279.90 | $3.14 |
| Outreach | $89.23 | $12.34 | $101.57 | $0.25 |
| Delivery | $312.45 | $67.89 | $380.34 | $5.68 |

### Error Analysis

**Error Rate by Agent (Line Chart)**:
- Error rate over time
- Target line (5%)

**Top Errors (Table)**:
| Error Type | Count | % | Affected Agent | Resolution |
|-----------|-------|---|----------------|-----------|
| API Timeout | 23 | 35% | Audit Agent | Retry logic added |
| Rate Limit | 18 | 27% | Outreach Agent | Throttling improved |
| Invalid Input | 12 | 18% | Discovery Agent | Validation enhanced |
| Auth Failure | 8 | 12% | Delivery Agent | Credential refresh |

### Optimization Opportunities

**A/B Test Results**:
| Test | Variant A | Variant B | Winner | Improvement |
|------|-----------|-----------|--------|-------------|
| Email Subject Line | 15.2% open | 18.7% open | B | +23% |
| Outreach Timing | 9.1% reply | 11.3% reply | B | +24% |
| Audit Template | 0.87 conf | 0.92 conf | B | +6% |

**Skill Improvement Suggestions**:
- ⚡ Optimize `seo-audit-skill` execution time (currently 847s, target: 600s)
- 💰 Reduce `delivery-agent` API costs (currently $5.68/task, target: $4.00)
- 🎯 Improve `content-creation-skill` success rate (currently 91%, target: 95%)

---

## 5. Client Portal

### Purpose
Individual client view of their SEO performance

### Client Overview (Top Row)

```
┌─────────────────┬─────────────────┬─────────────────┬─────────────────┐
│   Organic       │   Ranking       │   Domain        │   Leads         │
│   Traffic       │   Keywords      │   Rating        │   Generated     │
│     892         │      67         │      34         │      47         │
│  ↑ 98% vs base  │  ↑ 191% vs base │  ↑ 6 vs base    │  ↑ 156% vs base │
└─────────────────┴─────────────────┴─────────────────┴─────────────────┘
```

### Traffic Trend (Line Chart)

**Organic Sessions (Last 6 Months)**:
- Actual traffic (blue line)
- Baseline (dotted gray)
- Target (dotted green)
- Annotations for major events (content published, links acquired, etc.)

### Keyword Rankings

**Top Keywords (Table)**:
| Keyword | Current Rank | Previous Rank | Change | Search Volume | Traffic |
|---------|-------------|---------------|--------|---------------|---------|
| emergency plumber austin | 1 | 12 | ↑ 11 | 1,200 | 247 |
| austin plumbing services | 2 | 8 | ↑ 6 | 890 | 134 |
| 24 hour plumber austin | 3 | 15 | ↑ 12 | 720 | 98 |

**Ranking Distribution (Bar Chart)**:
- Top 3: 12 keywords
- Top 10: 23 keywords
- Top 50: 32 keywords
- 51-100: 15 keywords

### Content Performance

**Recent Content (Table)**:
| Title | Published | Views | Avg Time | Conversions |
|-------|-----------|-------|----------|-------------|
| Top 10 Plumbing Tips | 2026-02-15 | 1,247 | 3:42 | 12 |
| How to Fix a Leaky Faucet | 2026-02-08 | 892 | 4:18 | 8 |
| Emergency Plumbing Guide | 2026-02-01 | 1,534 | 5:23 | 18 |

### Backlink Profile

**Backlink Growth (Line Chart)**:
- Total backlinks over time
- Referring domains over time

**Recent Backlinks (Table)**:
| Source Domain | DR | Link Type | Acquired Date |
|---------------|----|-----------| --------------|
| austinchronicle.com | 72 | Editorial | 2026-02-20 |
| localbusiness.com | 45 | Directory | 2026-02-18 |
| homeservices.org | 38 | Guest Post | 2026-02-15 |

### Tasks & Deliverables

**This Month's Work (Table)**:
| Task | Status | Completed | Deliverable |
|------|--------|-----------|-------------|
| Blog Post: Plumbing Tips | ✅ Complete | 2026-02-15 | [View Post] |
| Technical SEO Fixes | ✅ Complete | 2026-02-10 | [View Report] |
| Local Citation Building | 🔄 In Progress | - | - |
| Link Building Outreach | 🔄 In Progress | - | - |

### Monthly Report

**Download Latest Report**: [February 2026 Report.pdf]

**Executive Summary**:
- Traffic increased 18% month-over-month
- Added 12 new ranking keywords
- Acquired 5 high-quality backlinks
- Published 4 blog posts
- Generated 47 leads (up from 29 last month)

---

## Dashboard Technical Specifications

### Technology Stack

**Frontend**:
- React 18+ with TypeScript
- Recharts for data visualization
- TailwindCSS for styling
- React Query for data fetching
- Zustand for state management

**Backend**:
- REST API (documented in API_CONTRACTS.md)
- WebSocket for real-time updates
- Redis for caching
- PostgreSQL for data storage

### Real-Time Updates

**WebSocket Events**:
- `kpi.updated`: KPI value changed
- `workflow.status_changed`: Workflow status updated
- `approval.requested`: New approval needed
- `alert.triggered`: System alert fired

### Performance Requirements

- **Initial Load**: <2 seconds
- **Data Refresh**: Every 30 seconds (configurable)
- **Chart Rendering**: <500ms
- **API Response**: <200ms (p95)

### Mobile Responsiveness

- Fully responsive design
- Touch-optimized charts
- Simplified mobile views
- Progressive Web App (PWA) support

### Export Capabilities

- **PDF Export**: All dashboards
- **CSV Export**: All tables
- **Image Export**: All charts
- **Scheduled Reports**: Email delivery

---

## Next Steps

1. ✅ Executive Blueprint complete
2. ✅ Agent Zero Architecture complete
3. ✅ Database Schema complete
4. ✅ Skill Framework complete
5. ✅ Website Sitemap & Copy complete
6. ✅ Workflow Automations complete
7. ✅ API Contracts complete
8. ✅ KPI Dashboard Spec complete
9. ⏭️ Rollout plan
10. ⏭️ Task checklist
