# Skill Framework Design
## OMTAE Services - Agent Zero AI

---

## 1. Skill Philosophy

**Skills are the atomic units of agent capability.** They represent discrete, reusable, versioned capabilities that agents can execute to accomplish specific tasks.

### Core Principles

1. **Single Responsibility**: Each skill does one thing well
2. **Composability**: Skills can call other skills
3. **Versioning**: Skills evolve over time with backward compatibility
4. **Observability**: Every execution is logged and measured
5. **Safety**: Guardrails prevent misuse and errors
6. **Self-Improvement**: Skills optimize based on performance data

---

## 2. Skill Anatomy

### Complete Skill Example: `lead-discovery-skill`

```json
{
  "skill_id": "lead-discovery-skill",
  "name": "Lead Discovery Skill",
  "version": "1.2.0",
  "purpose": "Discover and qualify potential clients matching ICP criteria from specified sources",
  
  "input_schema": {
    "type": "object",
    "properties": {
      "source_type": {
        "type": "string",
        "enum": ["google_maps", "directory", "web_scrape", "api"],
        "description": "Where to search for leads"
      },
      "search_params": {
        "type": "object",
        "properties": {
          "industry": {"type": "string"},
          "location": {"type": "string"},
          "radius_miles": {"type": "integer", "default": 25},
          "min_revenue": {"type": "integer"},
          "max_results": {"type": "integer", "default": 100}
        },
        "required": ["industry", "location"]
      },
      "qualification_threshold": {
        "type": "number",
        "minimum": 0,
        "maximum": 1,
        "default": 0.7,
        "description": "Minimum ICP score to qualify lead"
      }
    },
    "required": ["source_type", "search_params"]
  },
  
  "output_schema": {
    "type": "object",
    "properties": {
      "prospects_found": {"type": "integer"},
      "prospects_qualified": {"type": "integer"},
      "prospect_ids": {
        "type": "array",
        "items": {"type": "string", "format": "uuid"}
      },
      "avg_icp_score": {"type": "number"},
      "execution_time_ms": {"type": "integer"},
      "errors": {
        "type": "array",
        "items": {"type": "string"}
      }
    },
    "required": ["prospects_found", "prospects_qualified", "prospect_ids"]
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "fetch_leads_from_source",
      "action": "web_scraper",
      "params": {
        "source": "{{input.source_type}}",
        "query": "{{input.search_params.industry}} in {{input.search_params.location}}",
        "max_results": "{{input.search_params.max_results}}"
      },
      "error_handling": "retry",
      "retry_config": {
        "max_attempts": 3,
        "backoff_seconds": 5
      }
    },
    {
      "step_id": 2,
      "name": "enrich_contact_data",
      "action": "contact_finder",
      "params": {
        "prospects": "{{step1.results}}",
        "find_email": true,
        "find_phone": true
      },
      "error_handling": "skip",
      "parallel": true
    },
    {
      "step_id": 3,
      "name": "check_blacklist",
      "action": "database_query",
      "params": {
        "query": "SELECT entry_value FROM blacklist WHERE entry_type IN ('domain', 'email')",
        "filter_prospects": "{{step2.results}}"
      },
      "error_handling": "fail"
    },
    {
      "step_id": 4,
      "name": "calculate_icp_score",
      "action": "qualification_scorer",
      "params": {
        "prospects": "{{step3.results}}",
        "criteria": {
          "has_website": 0.2,
          "website_quality_score": 0.3,
          "industry_match": 0.2,
          "location_match": 0.1,
          "estimated_revenue": 0.2
        }
      },
      "error_handling": "retry"
    },
    {
      "step_id": 5,
      "name": "save_to_database",
      "action": "database_insert",
      "params": {
        "table": "prospects",
        "records": "{{step4.results}}",
        "on_conflict": "update"
      },
      "error_handling": "fail"
    },
    {
      "step_id": 6,
      "name": "emit_discovery_events",
      "action": "event_emitter",
      "params": {
        "event_type": "prospect.discovered",
        "payload": "{{step5.results}}"
      },
      "error_handling": "skip"
    }
  ],
  
  "tools_allowed": [
    "web_scraper",
    "google_maps_api",
    "contact_finder",
    "database_query",
    "database_insert",
    "qualification_scorer",
    "event_emitter"
  ],
  
  "guardrails": [
    {
      "type": "rate_limit",
      "config": {
        "max_executions_per_hour": 10,
        "max_prospects_per_day": 500
      }
    },
    {
      "type": "validation",
      "config": {
        "require_valid_email": true,
        "require_valid_website": false
      }
    },
    {
      "type": "approval",
      "config": {
        "required_if": "input.search_params.max_results > 200",
        "approval_type": "bulk_discovery"
      }
    },
    {
      "type": "cost_limit",
      "config": {
        "max_cost_per_execution": 5.00,
        "currency": "USD"
      }
    }
  ],
  
  "success_metrics": {
    "primary": "prospects_qualified_per_execution",
    "secondary": [
      "icp_score_accuracy",
      "execution_time",
      "cost_per_qualified_lead",
      "data_quality_score"
    ],
    "targets": {
      "prospects_qualified_per_execution": 20,
      "icp_score_accuracy": 0.85,
      "execution_time_ms": 30000,
      "cost_per_qualified_lead": 0.50
    }
  },
  
  "created_at": "2026-02-01T00:00:00Z",
  "updated_at": "2026-02-15T00:00:00Z",
  "created_by": "system",
  "approved_by": "human_admin_001",
  "approved_at": "2026-02-15T12:00:00Z",
  "status": "active",
  "is_production": true
}
```

---

## 3. Required Initial Skills

### 3.1 Lead Discovery Skill

**Skill ID**: `lead-discovery-skill`  
**Purpose**: Find and qualify prospects matching ICP  
**Primary Metric**: Qualified leads per execution  
**Key Tools**: web_scraper, google_maps_api, contact_finder, qualification_scorer

**Optimization Opportunities**:
- Learn which sources yield highest quality leads
- Refine ICP scoring weights based on conversion data
- Optimize search queries for better results

---

### 3.2 SEO Audit Skill

**Skill ID**: `seo-audit-skill`  
**Purpose**: Perform comprehensive SEO analysis on prospect website  
**Primary Metric**: Audit accuracy score  
**Key Tools**: lighthouse_api, screaming_frog, ahrefs_api, semrush_api, report_generator

```json
{
  "skill_id": "seo-audit-skill",
  "name": "SEO Audit Skill",
  "version": "2.1.0",
  "purpose": "Perform comprehensive SEO audit and generate actionable report",
  
  "input_schema": {
    "type": "object",
    "properties": {
      "prospect_id": {"type": "string", "format": "uuid"},
      "website_url": {"type": "string", "format": "uri"},
      "audit_depth": {
        "type": "string",
        "enum": ["quick", "standard", "comprehensive"],
        "default": "standard"
      },
      "include_competitors": {"type": "boolean", "default": true},
      "competitor_count": {"type": "integer", "default": 3}
    },
    "required": ["prospect_id", "website_url"]
  },
  
  "output_schema": {
    "type": "object",
    "properties": {
      "audit_id": {"type": "string", "format": "uuid"},
      "overall_score": {"type": "integer", "minimum": 0, "maximum": 100},
      "technical_score": {"type": "integer"},
      "content_score": {"type": "integer"},
      "backlink_score": {"type": "integer"},
      "report_url": {"type": "string", "format": "uri"},
      "confidence_score": {"type": "number"},
      "requires_human_review": {"type": "boolean"}
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "technical_analysis",
      "action": "lighthouse_api",
      "params": {
        "url": "{{input.website_url}}",
        "categories": ["performance", "seo", "accessibility", "best-practices"]
      }
    },
    {
      "step_id": 2,
      "name": "site_crawl",
      "action": "screaming_frog",
      "params": {
        "url": "{{input.website_url}}",
        "max_pages": 500
      }
    },
    {
      "step_id": 3,
      "name": "backlink_analysis",
      "action": "ahrefs_api",
      "params": {
        "domain": "{{input.website_url}}",
        "metrics": ["backlinks", "referring_domains", "domain_rating"]
      }
    },
    {
      "step_id": 4,
      "name": "keyword_research",
      "action": "semrush_api",
      "params": {
        "domain": "{{input.website_url}}",
        "report_type": "organic_research"
      }
    },
    {
      "step_id": 5,
      "name": "competitor_analysis",
      "action": "competitor_analyzer",
      "params": {
        "domain": "{{input.website_url}}",
        "competitor_count": "{{input.competitor_count}}"
      },
      "condition": "{{input.include_competitors}}"
    },
    {
      "step_id": 6,
      "name": "calculate_scores",
      "action": "score_calculator",
      "params": {
        "technical_data": "{{step1.results}}",
        "crawl_data": "{{step2.results}}",
        "backlink_data": "{{step3.results}}",
        "keyword_data": "{{step4.results}}"
      }
    },
    {
      "step_id": 7,
      "name": "generate_recommendations",
      "action": "recommendation_engine",
      "params": {
        "audit_data": "{{step6.results}}",
        "competitor_data": "{{step5.results}}"
      }
    },
    {
      "step_id": 8,
      "name": "create_report",
      "action": "report_generator",
      "params": {
        "template": "seo_audit_report",
        "data": "{{step7.results}}",
        "format": "pdf"
      }
    },
    {
      "step_id": 9,
      "name": "save_audit",
      "action": "database_insert",
      "params": {
        "table": "audits",
        "record": "{{step8.results}}"
      }
    }
  ],
  
  "guardrails": [
    {
      "type": "quality_check",
      "config": {
        "min_confidence_score": 0.85,
        "flag_for_review_if_below": true
      }
    },
    {
      "type": "rate_limit",
      "config": {
        "max_executions_per_hour": 20
      }
    }
  ],
  
  "success_metrics": {
    "primary": "audit_accuracy_score",
    "secondary": ["completion_time", "confidence_score", "client_satisfaction"],
    "targets": {
      "audit_accuracy_score": 0.90,
      "completion_time_minutes": 15,
      "confidence_score": 0.85
    }
  }
}
```

**Optimization Opportunities**:
- Learn which audit findings correlate with client conversion
- Optimize report format based on engagement data
- Improve confidence scoring model

---

### 3.3 Outreach Personalization Skill

**Skill ID**: `outreach-personalization-skill`  
**Purpose**: Generate personalized outreach messages  
**Primary Metric**: Response rate  
**Key Tools**: text_generator, personalization_engine, template_renderer

```json
{
  "skill_id": "outreach-personalization-skill",
  "name": "Outreach Personalization Skill",
  "version": "1.5.0",
  "purpose": "Generate highly personalized outreach messages that drive engagement",
  
  "input_schema": {
    "type": "object",
    "properties": {
      "prospect_id": {"type": "string", "format": "uuid"},
      "channel": {
        "type": "string",
        "enum": ["email", "linkedin", "sms"]
      },
      "message_type": {
        "type": "string",
        "enum": ["initial", "followup_1", "followup_2", "audit_delivery"]
      },
      "context_data": {
        "type": "object",
        "properties": {
          "audit_score": {"type": "integer"},
          "top_issue": {"type": "string"},
          "competitor_name": {"type": "string"},
          "quick_win": {"type": "string"}
        }
      }
    },
    "required": ["prospect_id", "channel", "message_type"]
  },
  
  "output_schema": {
    "type": "object",
    "properties": {
      "subject": {"type": "string"},
      "message_body": {"type": "string"},
      "personalization_score": {"type": "number"},
      "predicted_response_rate": {"type": "number"},
      "requires_approval": {"type": "boolean"}
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "fetch_prospect_data",
      "action": "database_query",
      "params": {
        "query": "SELECT * FROM prospects WHERE id = {{input.prospect_id}}"
      }
    },
    {
      "step_id": 2,
      "name": "select_template",
      "action": "template_selector",
      "params": {
        "channel": "{{input.channel}}",
        "message_type": "{{input.message_type}}",
        "criteria": "highest_response_rate"
      }
    },
    {
      "step_id": 3,
      "name": "generate_personalization_variables",
      "action": "personalization_engine",
      "params": {
        "prospect": "{{step1.results}}",
        "context": "{{input.context_data}}",
        "variables_needed": "{{step2.template.variables}}"
      }
    },
    {
      "step_id": 4,
      "name": "render_message",
      "action": "template_renderer",
      "params": {
        "template": "{{step2.template}}",
        "variables": "{{step3.results}}"
      }
    },
    {
      "step_id": 5,
      "name": "quality_check",
      "action": "message_quality_checker",
      "params": {
        "message": "{{step4.results}}",
        "checks": ["spam_score", "readability", "personalization_depth"]
      }
    },
    {
      "step_id": 6,
      "name": "predict_performance",
      "action": "response_predictor",
      "params": {
        "message": "{{step4.results}}",
        "prospect": "{{step1.results}}",
        "historical_data": true
      }
    }
  ],
  
  "guardrails": [
    {
      "type": "content_filter",
      "config": {
        "block_offensive": true,
        "block_spam_triggers": true,
        "max_spam_score": 3.0
      }
    },
    {
      "type": "approval",
      "config": {
        "required_if": "step5.spam_score > 2.0 OR step6.predicted_response_rate < 0.05"
      }
    }
  ],
  
  "success_metrics": {
    "primary": "actual_response_rate",
    "secondary": ["open_rate", "click_rate", "positive_sentiment_rate"],
    "targets": {
      "actual_response_rate": 0.15,
      "open_rate": 0.35,
      "positive_sentiment_rate": 0.80
    }
  }
}
```

**Optimization Opportunities**:
- A/B test message variants
- Learn which personalization variables drive responses
- Optimize send timing based on response patterns

---

### 3.4 Follow-up Sequence Skill

**Skill ID**: `followup-sequence-skill`  
**Purpose**: Manage multi-touch follow-up campaigns  
**Primary Metric**: Sequence completion rate  
**Key Tools**: task_scheduler, email_sender, response_classifier

---

### 3.5 Lead Qualification Skill

**Skill ID**: `lead-qualification-skill`  
**Purpose**: Assess prospect readiness and fit  
**Primary Metric**: Qualification accuracy  
**Key Tools**: conversation_analyzer, lead_scorer, intent_detector

---

### 3.6 Proposal Generator Skill

**Skill ID**: `proposal-generator-skill`  
**Purpose**: Create customized service proposals  
**Primary Metric**: Proposal acceptance rate  
**Key Tools**: proposal_generator, pricing_optimizer, template_renderer

---

### 3.7 Onboarding Skill

**Skill ID**: `onboarding-skill`  
**Purpose**: Seamlessly onboard new clients  
**Primary Metric**: Onboarding completion time  
**Key Tools**: email_sender, form_generator, project_manager, task_assigner

```json
{
  "skill_id": "onboarding-skill",
  "name": "Client Onboarding Skill",
  "version": "1.3.0",
  "purpose": "Automate client onboarding from contract signature to service delivery kickoff",
  
  "input_schema": {
    "type": "object",
    "properties": {
      "client_id": {"type": "string", "format": "uuid"},
      "service_tier": {
        "type": "string",
        "enum": ["starter_audit", "growth_ops", "performance_ops"]
      },
      "contract_signed_date": {"type": "string", "format": "date"}
    },
    "required": ["client_id", "service_tier"]
  },
  
  "output_schema": {
    "type": "object",
    "properties": {
      "onboarding_status": {"type": "string"},
      "tasks_created": {"type": "integer"},
      "kickoff_call_scheduled": {"type": "boolean"},
      "data_collection_complete": {"type": "boolean"}
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "send_welcome_email",
      "action": "email_sender",
      "params": {
        "template": "client_welcome",
        "client_id": "{{input.client_id}}"
      }
    },
    {
      "step_id": 2,
      "name": "create_intake_form",
      "action": "form_generator",
      "params": {
        "form_type": "client_intake",
        "service_tier": "{{input.service_tier}}"
      }
    },
    {
      "step_id": 3,
      "name": "send_intake_form",
      "action": "email_sender",
      "params": {
        "template": "intake_form_request",
        "form_url": "{{step2.form_url}}"
      }
    },
    {
      "step_id": 4,
      "name": "schedule_kickoff_call",
      "action": "calendar_api",
      "params": {
        "meeting_type": "kickoff_call",
        "duration_minutes": 60,
        "client_id": "{{input.client_id}}"
      }
    },
    {
      "step_id": 5,
      "name": "create_client_workspace",
      "action": "project_manager",
      "params": {
        "client_id": "{{input.client_id}}",
        "workspace_type": "{{input.service_tier}}"
      }
    },
    {
      "step_id": 6,
      "name": "assign_initial_tasks",
      "action": "task_assigner",
      "params": {
        "client_id": "{{input.client_id}}",
        "task_template": "{{input.service_tier}}_initial_tasks"
      }
    },
    {
      "step_id": 7,
      "name": "update_onboarding_status",
      "action": "database_update",
      "params": {
        "table": "clients",
        "id": "{{input.client_id}}",
        "fields": {
          "onboarding_status": "in_progress"
        }
      }
    }
  ],
  
  "success_metrics": {
    "primary": "onboarding_completion_time_hours",
    "secondary": ["client_satisfaction_score", "data_collection_rate"],
    "targets": {
      "onboarding_completion_time_hours": 48,
      "client_satisfaction_score": 4.5,
      "data_collection_rate": 0.95
    }
  }
}
```

---

### 3.8 Reporting Skill

**Skill ID**: `reporting-skill`  
**Purpose**: Generate and deliver performance reports  
**Primary Metric**: Report delivery timeliness  
**Key Tools**: analytics_api, rank_tracker, report_generator, insight_engine

---

## 4. Skill Lifecycle Management

### Creation Process

1. **Define Need**: Identify capability gap
2. **Design Skill**: Write skill specification
3. **Implement Steps**: Configure tool calls and logic
4. **Add Guardrails**: Define safety constraints
5. **Set Metrics**: Establish success criteria
6. **Test in Sandbox**: Run with test data
7. **Human Review**: Get approval for production
8. **Deploy**: Make available to agents
9. **Monitor**: Track performance metrics

### Versioning Strategy

**Semantic Versioning**: MAJOR.MINOR.PATCH

- **MAJOR**: Breaking changes to input/output schema
- **MINOR**: New features, backward compatible
- **PATCH**: Bug fixes, performance improvements

**Example Evolution**:
- `1.0.0`: Initial release
- `1.1.0`: Add optional parameter for competitor count
- `1.1.1`: Fix bug in score calculation
- `2.0.0`: Change output schema structure (breaking)

### Deprecation Process

1. **Mark as Deprecated**: Update status in database
2. **Notify Agents**: Emit deprecation warnings
3. **Migration Period**: 30 days to migrate to new version
4. **Disable**: Prevent new executions
5. **Archive**: Move to historical storage

---

## 5. Skill Composition

### Nested Skills

Skills can call other skills as sub-steps:

```json
{
  "step_id": 5,
  "name": "qualify_lead",
  "action": "execute_skill",
  "params": {
    "skill_id": "lead-qualification-skill",
    "input": {
      "prospect_id": "{{step4.prospect_id}}"
    }
  }
}
```

### Skill Chains

Common workflow patterns:

**Discovery → Audit → Outreach**
```
lead-discovery-skill 
  → seo-audit-skill 
  → outreach-personalization-skill 
  → followup-sequence-skill
```

**Qualification → Proposal → Close**
```
lead-qualification-skill 
  → proposal-generator-skill 
  → contract-generator-skill 
  → onboarding-skill
```

---

## 6. Skill Optimization

### A/B Testing Framework

```json
{
  "experiment_id": "outreach-subject-line-test",
  "skill_id": "outreach-personalization-skill",
  "variant_a": {
    "template_id": "subject_line_v1",
    "traffic_allocation": 0.5
  },
  "variant_b": {
    "template_id": "subject_line_v2",
    "traffic_allocation": 0.5
  },
  "success_metric": "response_rate",
  "min_sample_size": 100,
  "confidence_level": 0.95
}
```

### Performance Tracking

For each skill execution, track:
- **Execution time**: How long it took
- **Success rate**: % of successful completions
- **Error rate**: % of failures
- **Cost**: API calls, compute, etc.
- **Business outcome**: Conversion, revenue, etc.

### Continuous Improvement Loop

```
Execute Skill 
  → Log Results 
  → Analyze Performance 
  → Identify Patterns 
  → Generate Hypothesis 
  → Create Variant 
  → A/B Test 
  → Deploy Winner 
  → Execute Skill
```

---

## 7. Skill Governance

### Approval Requirements

**Production Deployment** requires:
- ✅ Schema validation passes
- ✅ Sandbox testing successful
- ✅ Guardrails configured
- ✅ Success metrics defined
- ✅ Human approval obtained
- ✅ Documentation complete

### Access Control

**Who can create skills?**
- Optimization Agent (auto-generated variants)
- Technical Lead (new capabilities)
- System Admin (critical changes)

**Who can approve skills?**
- Technical Lead (all skills)
- Operations Manager (non-critical skills)

**Who can execute skills?**
- All agents (based on permissions)

### Audit Trail

Every skill execution logs:
- Skill ID and version
- Input parameters
- Output results
- Execution time
- Agent ID
- Workflow context
- Errors (if any)

---

## 8. Skill Library Organization

### Categories

1. **Discovery**: Finding and qualifying prospects
2. **Engagement**: Outreach and communication
3. **Sales**: Qualification, proposals, closing
4. **Delivery**: SEO work execution
5. **Reporting**: Performance tracking and communication
6. **Operations**: Internal workflows and optimization
7. **Utilities**: Helper functions and tools

### Naming Convention

`{category}-{function}-skill`

Examples:
- `discovery-lead-finder-skill`
- `engagement-email-personalization-skill`
- `sales-proposal-generator-skill`
- `delivery-content-creation-skill`
- `reporting-performance-dashboard-skill`

---

## 9. Error Handling Strategies

### Retry Logic

```json
{
  "error_handling": "retry",
  "retry_config": {
    "max_attempts": 3,
    "backoff_strategy": "exponential",
    "backoff_base_seconds": 2,
    "retry_on_errors": ["timeout", "rate_limit", "temporary_failure"]
  }
}
```

### Fallback Mechanisms

```json
{
  "error_handling": "fallback",
  "fallback_config": {
    "fallback_action": "use_cached_data",
    "fallback_params": {
      "cache_max_age_hours": 24
    }
  }
}
```

### Graceful Degradation

```json
{
  "error_handling": "degrade",
  "degrade_config": {
    "skip_optional_steps": [5, 7],
    "use_simplified_output": true
  }
}
```

---

## 10. Skill Performance Benchmarks

### Target Metrics by Skill

| Skill | Execution Time | Success Rate | Cost per Run | Business Impact |
|-------|---------------|--------------|--------------|-----------------|
| lead-discovery | <30s | >95% | <$0.50 | 20+ qualified leads |
| seo-audit | <15min | >90% | <$2.00 | 0.85+ confidence |
| outreach-personalization | <5s | >98% | <$0.10 | 15%+ response rate |
| followup-sequence | <10s | >95% | <$0.20 | 25%+ engagement |
| lead-qualification | <3s | >92% | <$0.05 | 85%+ accuracy |
| proposal-generator | <30s | >95% | <$0.50 | 40%+ acceptance |
| onboarding | <2hr | >98% | <$1.00 | <48hr completion |
| reporting | <5min | >99% | <$0.75 | 90%+ client satisfaction |

---

## Next Steps

1. ✅ Executive Blueprint complete
2. ✅ Agent Zero Architecture complete
3. ✅ Database Schema complete
4. ✅ Skill Framework complete
5. ⏭️ Website sitemap and copy
6. ⏭️ Workflow automations
7. ⏭️ API contracts
8. ⏭️ KPI dashboard spec
9. ⏭️ Rollout plan
10. ⏭️ Task checklist
