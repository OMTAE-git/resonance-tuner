# API Contracts & Event Payloads
## OMTAE Services - System Integration Specifications

---

## API Architecture

### REST API Base URL
```
Production: https://api.omtaeservices.biz/v1
Staging: https://api-staging.omtaeservices.biz/v1
Development: http://localhost:3000/api/v1
```

### Authentication
```http
Authorization: Bearer <JWT_TOKEN>
X-API-Key: <API_KEY>
```

### Standard Response Format
```json
{
  "success": true,
  "data": {},
  "meta": {
    "timestamp": "2026-02-22T12:00:00Z",
    "request_id": "uuid",
    "version": "1.0.0"
  },
  "errors": []
}
```

### Error Response Format
```json
{
  "success": false,
  "data": null,
  "meta": {
    "timestamp": "2026-02-22T12:00:00Z",
    "request_id": "uuid",
    "version": "1.0.0"
  },
  "errors": [
    {
      "code": "VALIDATION_ERROR",
      "message": "Invalid email format",
      "field": "email",
      "details": {}
    }
  ]
}
```

---

## 1. Prospects API

### Create Prospect
```http
POST /prospects
Content-Type: application/json

{
  "business_name": "ABC Plumbing",
  "website_url": "https://abcplumbing.com",
  "industry": "Plumbing",
  "location": {
    "city": "Austin",
    "state": "TX",
    "country": "US"
  },
  "contact": {
    "name": "John Doe",
    "email": "john@abcplumbing.com",
    "phone": "+1-512-555-0100"
  },
  "discovery_source": "google_maps",
  "discovery_metadata": {}
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "business_name": "ABC Plumbing",
    "website_url": "https://abcplumbing.com",
    "icp_score": 0.92,
    "qualification_status": "qualified",
    "engagement_status": "new",
    "created_at": "2026-02-22T12:00:00Z"
  }
}
```

---

### Get Prospect
```http
GET /prospects/{prospect_id}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "business_name": "ABC Plumbing",
    "website_url": "https://abcplumbing.com",
    "industry": "Plumbing",
    "location": {
      "city": "Austin",
      "state": "TX",
      "country": "US"
    },
    "contact": {
      "name": "John Doe",
      "email": "john@abcplumbing.com",
      "phone": "+1-512-555-0100"
    },
    "icp_score": 0.92,
    "qualification_status": "qualified",
    "engagement_status": "contacted",
    "last_contacted_at": "2026-02-22T10:00:00Z",
    "created_at": "2026-02-22T09:00:00Z",
    "updated_at": "2026-02-22T10:00:00Z"
  }
}
```

---

### List Prospects
```http
GET /prospects?status=qualified&limit=50&offset=0&sort=-created_at
```

**Query Parameters**:
- `status`: Filter by engagement_status
- `qualification_status`: Filter by qualification_status
- `icp_score_min`: Minimum ICP score
- `industry`: Filter by industry
- `location`: Filter by location
- `limit`: Results per page (default: 50, max: 100)
- `offset`: Pagination offset
- `sort`: Sort field (prefix with `-` for descending)

**Response**:
```json
{
  "success": true,
  "data": {
    "prospects": [...],
    "pagination": {
      "total": 1247,
      "limit": 50,
      "offset": 0,
      "has_more": true
    }
  }
}
```

---

### Update Prospect
```http
PATCH /prospects/{prospect_id}
Content-Type: application/json

{
  "engagement_status": "contacted",
  "qualification_status": "sales_ready",
  "notes": "Expressed strong interest in audit"
}
```

---

## 2. Audits API

### Create Audit
```http
POST /audits
Content-Type: application/json

{
  "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
  "audit_type": "full",
  "priority": "high"
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "660e8400-e29b-41d4-a716-446655440001",
    "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "pending",
    "audit_type": "full",
    "created_at": "2026-02-22T12:00:00Z",
    "estimated_completion": "2026-02-23T12:00:00Z"
  }
}
```

---

### Get Audit
```http
GET /audits/{audit_id}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "660e8400-e29b-41d4-a716-446655440001",
    "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "completed",
    "audit_type": "full",
    "scores": {
      "overall": 67,
      "technical": 72,
      "content": 58,
      "backlink": 45,
      "local_seo": 81
    },
    "findings": {
      "page_speed_mobile": 45,
      "page_speed_desktop": 78,
      "mobile_friendly": true,
      "https_enabled": true,
      "total_pages": 47,
      "indexed_pages": 32,
      "total_backlinks": 127,
      "referring_domains": 23,
      "domain_rating": 28
    },
    "quick_wins": [
      {
        "title": "Enable GZIP compression",
        "impact": "high",
        "effort": "low",
        "estimated_improvement": "15% faster load time"
      }
    ],
    "priority_issues": [
      {
        "title": "Missing meta descriptions on 23 pages",
        "severity": "medium",
        "impact": "Lower click-through rates from search"
      }
    ],
    "keyword_opportunities": [
      {
        "keyword": "emergency plumber austin",
        "search_volume": 1200,
        "difficulty": 42,
        "current_rank": null,
        "opportunity_score": 0.87
      }
    ],
    "report_url": "https://reports.omtaeservices.biz/audits/660e8400.pdf",
    "confidence_score": 0.94,
    "completed_at": "2026-02-22T18:30:00Z"
  }
}
```

---

## 3. Outreach API

### Create Outreach
```http
POST /outreach
Content-Type: application/json

{
  "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
  "channel": "email",
  "message_type": "initial",
  "subject": "Quick question about your website",
  "message_body": "Hi John, I noticed...",
  "personalization_data": {
    "first_name": "John",
    "business_name": "ABC Plumbing",
    "top_issue": "slow mobile speed"
  },
  "template_id": "initial_outreach_v2",
  "schedule_for": "2026-02-22T14:00:00Z"
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "770e8400-e29b-41d4-a716-446655440002",
    "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
    "channel": "email",
    "status": "scheduled",
    "scheduled_for": "2026-02-22T14:00:00Z",
    "created_at": "2026-02-22T12:00:00Z"
  }
}
```

---

### Get Outreach Stats
```http
GET /outreach/stats?prospect_id={prospect_id}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "total_sent": 3,
    "total_delivered": 3,
    "total_opened": 2,
    "total_clicked": 1,
    "total_replied": 1,
    "open_rate": 0.67,
    "click_rate": 0.33,
    "reply_rate": 0.33,
    "last_sent_at": "2026-02-20T10:00:00Z",
    "last_opened_at": "2026-02-20T11:30:00Z",
    "last_replied_at": "2026-02-21T09:15:00Z"
  }
}
```

---

## 4. Clients API

### Create Client
```http
POST /clients
Content-Type: application/json

{
  "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
  "service_tier": "growth_ops",
  "monthly_fee": 2500.00,
  "contract_start_date": "2026-03-01",
  "billing_cycle": "monthly",
  "payment_method": "stripe"
}
```

---

### Get Client
```http
GET /clients/{client_id}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "880e8400-e29b-41d4-a716-446655440003",
    "business_name": "ABC Plumbing",
    "website_url": "https://abcplumbing.com",
    "service_tier": "growth_ops",
    "monthly_fee": 2500.00,
    "status": "active",
    "onboarding_status": "completed",
    "contract_start_date": "2026-03-01",
    "baseline_metrics": {
      "organic_traffic": 450,
      "ranking_keywords": 23,
      "domain_rating": 28
    },
    "current_metrics": {
      "organic_traffic": 892,
      "ranking_keywords": 67,
      "domain_rating": 34
    },
    "performance": {
      "traffic_change_pct": 98.2,
      "keywords_change_pct": 191.3,
      "dr_change": 6
    },
    "satisfaction": {
      "nps_score": 9,
      "csat_score": 4.8
    },
    "created_at": "2026-03-01T00:00:00Z"
  }
}
```

---

## 5. Tasks API

### Create Task
```http
POST /tasks
Content-Type: application/json

{
  "client_id": "880e8400-e29b-41d4-a716-446655440003",
  "task_type": "content_creation",
  "title": "Write blog post: Top 10 Plumbing Tips",
  "description": "Create 1500-word blog post targeting keyword 'plumbing tips'",
  "priority": "high",
  "due_date": "2026-03-05",
  "assigned_to": "content-agent-01"
}
```

---

### Update Task Status
```http
PATCH /tasks/{task_id}
Content-Type: application/json

{
  "status": "completed",
  "deliverable_url": "https://abcplumbing.com/blog/top-10-plumbing-tips",
  "actual_hours": 2.5,
  "notes": "Published and shared on social media"
}
```

---

## 6. Skills API

### Create Skill
```http
POST /skills
Content-Type: application/json

{
  "skill_id": "custom-skill-001",
  "name": "Custom Lead Scorer",
  "version": "1.0.0",
  "purpose": "Score leads based on custom criteria",
  "input_schema": {...},
  "output_schema": {...},
  "steps": [...],
  "tools_allowed": ["database_query", "ml_model"],
  "guardrails": [...],
  "success_metrics": {...}
}
```

---

### Execute Skill
```http
POST /skills/{skill_id}/execute
Content-Type: application/json

{
  "input": {
    "prospect_id": "550e8400-e29b-41d4-a716-446655440000"
  },
  "async": true
}
```

**Response (Async)**:
```json
{
  "success": true,
  "data": {
    "skill_run_id": "990e8400-e29b-41d4-a716-446655440004",
    "status": "running",
    "started_at": "2026-02-22T12:00:00Z",
    "status_url": "/skill-runs/990e8400-e29b-41d4-a716-446655440004"
  }
}
```

---

### Get Skill Run Status
```http
GET /skill-runs/{skill_run_id}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "id": "990e8400-e29b-41d4-a716-446655440004",
    "skill_id": "lead-discovery-skill",
    "status": "completed",
    "input_data": {...},
    "output_data": {
      "prospects_found": 47,
      "prospects_qualified": 23,
      "avg_icp_score": 0.78
    },
    "started_at": "2026-02-22T12:00:00Z",
    "completed_at": "2026-02-22T12:02:34Z",
    "duration_ms": 154000
  }
}
```

---

## 7. Workflows API

### Trigger Workflow
```http
POST /workflows/trigger
Content-Type: application/json

{
  "workflow_id": "prospect-to-audit-workflow",
  "trigger_data": {
    "prospect_id": "550e8400-e29b-41d4-a716-446655440000"
  }
}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "workflow_instance_id": "aa0e8400-e29b-41d4-a716-446655440005",
    "workflow_id": "prospect-to-audit-workflow",
    "status": "running",
    "current_step": 1,
    "started_at": "2026-02-22T12:00:00Z"
  }
}
```

---

### Get Workflow Status
```http
GET /workflows/{workflow_instance_id}
```

**Response**:
```json
{
  "success": true,
  "data": {
    "workflow_instance_id": "aa0e8400-e29b-41d4-a716-446655440005",
    "workflow_id": "prospect-to-audit-workflow",
    "status": "running",
    "current_step": 3,
    "steps_completed": 2,
    "steps_total": 10,
    "progress_pct": 20,
    "started_at": "2026-02-22T12:00:00Z",
    "estimated_completion": "2026-02-29T12:00:00Z",
    "context": {
      "prospect_id": "550e8400-e29b-41d4-a716-446655440000",
      "step_1": {...},
      "step_2": {...}
    }
  }
}
```

---

## 8. Approvals API

### Get Pending Approvals
```http
GET /approvals?status=pending&priority=high
```

**Response**:
```json
{
  "success": true,
  "data": {
    "approvals": [
      {
        "id": "bb0e8400-e29b-41d4-a716-446655440006",
        "approval_type": "bulk_outreach",
        "title": "Approve bulk email send to 127 prospects",
        "description": "Initial outreach campaign for plumbing vertical",
        "priority": "high",
        "requested_by": "outreach-agent-01",
        "request_data": {
          "prospect_count": 127,
          "message_preview": "Hi {{first_name}}, I noticed..."
        },
        "expires_at": "2026-02-22T16:00:00Z",
        "hours_until_expiry": 3.5,
        "created_at": "2026-02-22T12:00:00Z"
      }
    ]
  }
}
```

---

### Approve/Reject
```http
POST /approvals/{approval_id}/decide
Content-Type: application/json

{
  "decision": "approved",
  "notes": "Looks good, proceed with send"
}
```

---

## 9. KPIs API

### Get KPIs
```http
GET /kpis?category=acquisition&period=monthly&start_date=2026-02-01&end_date=2026-02-29
```

**Response**:
```json
{
  "success": true,
  "data": {
    "kpis": [
      {
        "kpi_name": "prospects_discovered",
        "value": 1247,
        "unit": "count",
        "previous_value": 892,
        "change_pct": 39.8,
        "target_value": 1000,
        "performance": "above_target"
      },
      {
        "kpi_name": "audit_conversion_rate",
        "value": 0.18,
        "unit": "percentage",
        "previous_value": 0.15,
        "change_pct": 20.0,
        "target_value": 0.20,
        "performance": "below_target"
      }
    ]
  }
}
```

---

## Event Payloads

### Event Structure
```json
{
  "event_id": "uuid",
  "event_type": "prospect.discovered",
  "event_category": "discovery",
  "timestamp": "2026-02-22T12:00:00Z",
  "source_agent": "discovery-agent-01",
  "source_workflow_id": "uuid",
  "entity_type": "prospect",
  "entity_id": "uuid",
  "payload": {},
  "metadata": {
    "correlation_id": "uuid",
    "causation_id": "uuid"
  }
}
```

---

### Event Types & Payloads

#### prospect.discovered
```json
{
  "event_type": "prospect.discovered",
  "payload": {
    "prospect_id": "uuid",
    "business_name": "ABC Plumbing",
    "website_url": "https://abcplumbing.com",
    "icp_score": 0.92,
    "discovery_source": "google_maps"
  }
}
```

#### audit.completed
```json
{
  "event_type": "audit.completed",
  "payload": {
    "audit_id": "uuid",
    "prospect_id": "uuid",
    "overall_score": 67,
    "confidence_score": 0.94,
    "report_url": "https://reports.omtaeservices.biz/audits/xxx.pdf"
  }
}
```

#### outreach.sent
```json
{
  "event_type": "outreach.sent",
  "payload": {
    "outreach_id": "uuid",
    "prospect_id": "uuid",
    "channel": "email",
    "message_type": "initial",
    "sent_at": "2026-02-22T14:00:00Z"
  }
}
```

#### outreach.replied
```json
{
  "event_type": "outreach.replied",
  "payload": {
    "outreach_id": "uuid",
    "prospect_id": "uuid",
    "response_text": "Yes, I'm interested in learning more",
    "response_sentiment": "positive",
    "response_intent": "interested",
    "replied_at": "2026-02-22T15:30:00Z"
  }
}
```

#### call.booked
```json
{
  "event_type": "call.booked",
  "payload": {
    "prospect_id": "uuid",
    "call_time": "2026-02-25T10:00:00Z",
    "call_type": "strategy_call",
    "calendar_event_id": "xxx"
  }
}
```

#### payment.received
```json
{
  "event_type": "payment.received",
  "payload": {
    "prospect_id": "uuid",
    "amount": 997.00,
    "currency": "USD",
    "service_tier": "starter_audit",
    "payment_method": "stripe",
    "transaction_id": "ch_xxx"
  }
}
```

#### client.onboarded
```json
{
  "event_type": "client.onboarded",
  "payload": {
    "client_id": "uuid",
    "service_tier": "growth_ops",
    "onboarding_completed_at": "2026-03-03T12:00:00Z",
    "onboarding_duration_hours": 36
  }
}
```

#### task.completed
```json
{
  "event_type": "task.completed",
  "payload": {
    "task_id": "uuid",
    "client_id": "uuid",
    "task_type": "content_creation",
    "deliverable_url": "https://example.com/blog/post",
    "completed_at": "2026-03-05T16:00:00Z"
  }
}
```

#### approval.requested
```json
{
  "event_type": "approval.requested",
  "payload": {
    "approval_id": "uuid",
    "approval_type": "bulk_outreach",
    "requested_by": "outreach-agent-01",
    "priority": "high",
    "expires_at": "2026-02-22T16:00:00Z"
  }
}
```

#### kpi.threshold_crossed
```json
{
  "event_type": "kpi.threshold_crossed",
  "payload": {
    "kpi_name": "mrr",
    "current_value": 100000,
    "threshold_value": 100000,
    "threshold_type": "milestone",
    "direction": "up"
  }
}
```

---

## Webhooks

### Register Webhook
```http
POST /webhooks
Content-Type: application/json

{
  "url": "https://your-app.com/webhooks/omtae",
  "events": [
    "prospect.discovered",
    "audit.completed",
    "payment.received"
  ],
  "secret": "your_webhook_secret"
}
```

### Webhook Payload
```http
POST https://your-app.com/webhooks/omtae
Content-Type: application/json
X-OMTAE-Signature: sha256=xxx
X-OMTAE-Event: prospect.discovered

{
  "event_id": "uuid",
  "event_type": "prospect.discovered",
  "timestamp": "2026-02-22T12:00:00Z",
  "payload": {...}
}
```

---

## Rate Limits

### Default Limits
- **Authenticated requests**: 1000 requests/hour
- **Unauthenticated requests**: 100 requests/hour
- **Webhook deliveries**: 10,000/day

### Rate Limit Headers
```http
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 847
X-RateLimit-Reset: 1645545600
```

---

## Pagination

### Standard Pagination
```http
GET /prospects?limit=50&offset=100
```

### Cursor-Based Pagination (for large datasets)
```http
GET /events?limit=100&cursor=eyJpZCI6IjEyMyJ9
```

**Response**:
```json
{
  "data": [...],
  "pagination": {
    "next_cursor": "eyJpZCI6IjIyMyJ9",
    "has_more": true
  }
}
```

---

## Next Steps

1. ✅ Executive Blueprint complete
2. ✅ Agent Zero Architecture complete
3. ✅ Database Schema complete
4. ✅ Skill Framework complete
5. ✅ Website Sitemap & Copy complete
6. ✅ Workflow Automations complete
7. ✅ API Contracts complete
8. ⏭️ KPI dashboard spec
9. ⏭️ Rollout plan
10. ⏭️ Task checklist
