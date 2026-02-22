# Workflow Automations
## OMTAE Services - End-to-End Business Processes

---

## Workflow Architecture

### Event-Driven Workflow Engine

```
Trigger Event → Workflow Initiated → Steps Execute → State Persisted → Events Emitted → Next Workflow
```

**Key Principles**:
- **Idempotent**: Safe to retry any step
- **Resumable**: Can pause and resume from any point
- **Observable**: Full audit trail of all actions
- **Fault-tolerant**: Automatic retry with exponential backoff
- **Human-in-the-loop**: Approval gates where needed

---

## Workflow 1: Discovery → Audit → Outreach

**Workflow ID**: `prospect-to-audit-workflow`  
**Trigger**: New prospect discovered  
**Goal**: Convert prospect to audit purchase  
**Duration**: 7-14 days  
**Success Metric**: Audit conversion rate

### Workflow Steps

```json
{
  "workflow_id": "prospect-to-audit-workflow",
  "workflow_type": "acquisition",
  "version": "2.1.0",
  
  "trigger": {
    "event_type": "prospect.discovered",
    "conditions": {
      "icp_score": {"gte": 0.7},
      "has_email": true,
      "is_opted_out": false,
      "is_blacklisted": false
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "initial_qualification",
      "agent": "qualification-agent",
      "skill": "lead-qualification-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}"
      },
      "timeout_hours": 1,
      "on_success": "step_2",
      "on_failure": "mark_unqualified"
    },
    {
      "step_id": 2,
      "name": "perform_quick_audit",
      "agent": "audit-agent",
      "skill": "seo-audit-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "audit_depth": "quick"
      },
      "timeout_hours": 2,
      "on_success": "step_3",
      "on_failure": "retry_or_escalate"
    },
    {
      "step_id": 3,
      "name": "generate_personalized_outreach",
      "agent": "outreach-agent",
      "skill": "outreach-personalization-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "channel": "email",
        "message_type": "initial",
        "context_data": {
          "audit_score": "{{step_2.overall_score}}",
          "top_issue": "{{step_2.priority_issues[0]}}",
          "quick_win": "{{step_2.quick_wins[0]}}"
        }
      },
      "timeout_minutes": 30,
      "on_success": "step_4",
      "on_failure": "use_fallback_template"
    },
    {
      "step_id": 4,
      "name": "send_initial_email",
      "agent": "outreach-agent",
      "action": "email_sender",
      "input": {
        "to": "{{prospect.email}}",
        "subject": "{{step_3.subject}}",
        "body": "{{step_3.message_body}}",
        "track_opens": true,
        "track_clicks": true
      },
      "guardrails": {
        "check_blacklist": true,
        "check_opt_out": true,
        "check_rate_limit": true
      },
      "on_success": "step_5",
      "on_failure": "log_and_halt"
    },
    {
      "step_id": 5,
      "name": "wait_for_response_or_timeout",
      "action": "wait_for_event",
      "input": {
        "event_types": ["outreach.replied", "outreach.clicked"],
        "timeout_hours": 48
      },
      "on_event": "step_6",
      "on_timeout": "step_7"
    },
    {
      "step_id": 6,
      "name": "handle_positive_response",
      "agent": "sales-agent",
      "skill": "response-handling-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "response_text": "{{event.response_text}}"
      },
      "on_success": "book_call_workflow",
      "on_failure": "step_7"
    },
    {
      "step_id": 7,
      "name": "schedule_followup_1",
      "agent": "outreach-agent",
      "skill": "followup-sequence-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "sequence_step": 1,
        "delay_hours": 72
      },
      "on_success": "step_8",
      "on_failure": "log_and_halt"
    },
    {
      "step_id": 8,
      "name": "wait_for_followup_1_response",
      "action": "wait_for_event",
      "input": {
        "event_types": ["outreach.replied", "outreach.clicked"],
        "timeout_hours": 72
      },
      "on_event": "step_6",
      "on_timeout": "step_9"
    },
    {
      "step_id": 9,
      "name": "schedule_followup_2",
      "agent": "outreach-agent",
      "skill": "followup-sequence-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "sequence_step": 2,
        "delay_hours": 120
      },
      "on_success": "step_10",
      "on_failure": "log_and_halt"
    },
    {
      "step_id": 10,
      "name": "wait_for_followup_2_response",
      "action": "wait_for_event",
      "input": {
        "event_types": ["outreach.replied", "outreach.clicked"],
        "timeout_hours": 120
      },
      "on_event": "step_6",
      "on_timeout": "mark_as_cold"
    }
  ],
  
  "exit_conditions": [
    {
      "name": "mark_unqualified",
      "action": "update_prospect_status",
      "params": {
        "status": "disqualified",
        "reason": "Failed qualification"
      }
    },
    {
      "name": "mark_as_cold",
      "action": "update_prospect_status",
      "params": {
        "status": "cold",
        "reason": "No response after 3 touchpoints"
      }
    },
    {
      "name": "book_call_workflow",
      "action": "trigger_workflow",
      "params": {
        "workflow_id": "call-booking-workflow",
        "prospect_id": "{{trigger.prospect_id}}"
      }
    }
  ],
  
  "sla": {
    "max_duration_hours": 336,
    "alert_if_stalled_hours": 24
  }
}
```

---

## Workflow 2: Call Booking → Audit Sale

**Workflow ID**: `call-booking-workflow`  
**Trigger**: Prospect expresses interest  
**Goal**: Book strategy call and close audit sale  
**Duration**: 3-7 days  
**Success Metric**: Call show rate, audit close rate

### Workflow Steps

```json
{
  "workflow_id": "call-booking-workflow",
  "workflow_type": "sales",
  "version": "1.8.0",
  
  "trigger": {
    "event_type": "prospect.interested",
    "sources": ["outreach.replied", "form.submitted", "manual.qualified"]
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "send_calendar_link",
      "agent": "sales-agent",
      "action": "email_sender",
      "input": {
        "template": "calendar_invite",
        "prospect_id": "{{trigger.prospect_id}}",
        "calendar_link": "{{config.calendly_url}}"
      }
    },
    {
      "step_id": 2,
      "name": "wait_for_booking",
      "action": "wait_for_event",
      "input": {
        "event_types": ["call.booked"],
        "timeout_hours": 48
      },
      "on_event": "step_3",
      "on_timeout": "send_booking_reminder"
    },
    {
      "step_id": 3,
      "name": "send_booking_confirmation",
      "agent": "sales-agent",
      "action": "email_sender",
      "input": {
        "template": "call_confirmation",
        "call_details": "{{event.call_details}}"
      }
    },
    {
      "step_id": 4,
      "name": "prepare_call_brief",
      "agent": "sales-agent",
      "skill": "call-preparation-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "include_audit_data": true,
        "include_competitor_intel": true
      }
    },
    {
      "step_id": 5,
      "name": "send_reminder_24h",
      "action": "schedule_task",
      "input": {
        "delay_until": "{{call_time - 24 hours}}",
        "action": "email_sender",
        "template": "call_reminder_24h"
      }
    },
    {
      "step_id": 6,
      "name": "send_reminder_1h",
      "action": "schedule_task",
      "input": {
        "delay_until": "{{call_time - 1 hour}}",
        "action": "sms_sender",
        "template": "call_reminder_1h"
      }
    },
    {
      "step_id": 7,
      "name": "wait_for_call_completion",
      "action": "wait_for_event",
      "input": {
        "event_types": ["call.completed", "call.no_show"],
        "timeout_hours": 2
      },
      "on_event": "step_8"
    },
    {
      "step_id": 8,
      "name": "handle_call_outcome",
      "action": "conditional_branch",
      "conditions": [
        {
          "if": "{{event.type == 'call.no_show'}}",
          "then": "handle_no_show"
        },
        {
          "if": "{{event.outcome == 'interested'}}",
          "then": "step_9"
        },
        {
          "if": "{{event.outcome == 'not_interested'}}",
          "then": "mark_lost"
        }
      ]
    },
    {
      "step_id": 9,
      "name": "generate_proposal",
      "agent": "sales-agent",
      "skill": "proposal-generator-skill",
      "input": {
        "prospect_id": "{{trigger.prospect_id}}",
        "service_tier": "{{event.recommended_tier}}",
        "custom_pricing": "{{event.custom_pricing}}"
      }
    },
    {
      "step_id": 10,
      "name": "send_proposal",
      "agent": "sales-agent",
      "action": "email_sender",
      "input": {
        "template": "proposal_delivery",
        "proposal_url": "{{step_9.proposal_url}}",
        "payment_link": "{{step_9.payment_link}}"
      }
    },
    {
      "step_id": 11,
      "name": "wait_for_payment",
      "action": "wait_for_event",
      "input": {
        "event_types": ["payment.received"],
        "timeout_hours": 120
      },
      "on_event": "trigger_onboarding",
      "on_timeout": "send_proposal_followup"
    }
  ],
  
  "exit_conditions": [
    {
      "name": "trigger_onboarding",
      "action": "trigger_workflow",
      "params": {
        "workflow_id": "client-onboarding-workflow",
        "client_id": "{{new_client_id}}"
      }
    },
    {
      "name": "handle_no_show",
      "action": "trigger_workflow",
      "params": {
        "workflow_id": "no-show-recovery-workflow",
        "prospect_id": "{{trigger.prospect_id}}"
      }
    },
    {
      "name": "mark_lost",
      "action": "update_prospect_status",
      "params": {
        "status": "lost",
        "reason": "{{event.reason}}"
      }
    }
  ]
}
```

---

## Workflow 3: Client Onboarding

**Workflow ID**: `client-onboarding-workflow`  
**Trigger**: Payment received  
**Goal**: Onboard client and start service delivery  
**Duration**: 48 hours  
**Success Metric**: Onboarding completion rate

### Workflow Steps

```json
{
  "workflow_id": "client-onboarding-workflow",
  "workflow_type": "onboarding",
  "version": "1.5.0",
  
  "trigger": {
    "event_type": "payment.received",
    "conditions": {
      "payment_status": "succeeded"
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "create_client_record",
      "action": "database_insert",
      "input": {
        "table": "clients",
        "data": {
          "prospect_id": "{{trigger.prospect_id}}",
          "service_tier": "{{trigger.service_tier}}",
          "status": "active",
          "onboarding_status": "pending"
        }
      }
    },
    {
      "step_id": 2,
      "name": "send_welcome_email",
      "agent": "onboarding-agent",
      "action": "email_sender",
      "input": {
        "template": "client_welcome",
        "client_id": "{{step_1.client_id}}"
      }
    },
    {
      "step_id": 3,
      "name": "create_intake_form",
      "agent": "onboarding-agent",
      "skill": "data-collection-skill",
      "input": {
        "client_id": "{{step_1.client_id}}",
        "form_type": "full_intake",
        "fields": [
          "website_admin_access",
          "google_analytics_access",
          "google_business_profile_access",
          "target_keywords",
          "competitor_urls",
          "business_goals"
        ]
      }
    },
    {
      "step_id": 4,
      "name": "send_intake_form",
      "agent": "onboarding-agent",
      "action": "email_sender",
      "input": {
        "template": "intake_form_request",
        "form_url": "{{step_3.form_url}}",
        "deadline": "{{now + 48 hours}}"
      }
    },
    {
      "step_id": 5,
      "name": "schedule_kickoff_call",
      "agent": "onboarding-agent",
      "action": "calendar_api",
      "input": {
        "meeting_type": "kickoff_call",
        "duration_minutes": 60,
        "attendees": ["{{client.email}}", "{{account_manager.email}}"]
      }
    },
    {
      "step_id": 6,
      "name": "create_client_workspace",
      "agent": "onboarding-agent",
      "action": "project_manager",
      "input": {
        "client_id": "{{step_1.client_id}}",
        "workspace_name": "{{client.business_name}}",
        "template": "{{trigger.service_tier}}_workspace"
      }
    },
    {
      "step_id": 7,
      "name": "assign_account_manager",
      "action": "assign_human",
      "input": {
        "role": "account_manager",
        "client_id": "{{step_1.client_id}}",
        "selection_criteria": "lowest_client_count"
      }
    },
    {
      "step_id": 8,
      "name": "wait_for_intake_form",
      "action": "wait_for_event",
      "input": {
        "event_types": ["form.submitted"],
        "timeout_hours": 48
      },
      "on_event": "step_9",
      "on_timeout": "send_intake_reminder"
    },
    {
      "step_id": 9,
      "name": "validate_intake_data",
      "agent": "onboarding-agent",
      "skill": "data-validation-skill",
      "input": {
        "form_data": "{{event.form_data}}",
        "required_fields": ["website_admin_access", "google_analytics_access"]
      },
      "on_success": "step_10",
      "on_failure": "request_missing_data"
    },
    {
      "step_id": 10,
      "name": "store_credentials_encrypted",
      "action": "secrets_manager",
      "input": {
        "client_id": "{{step_1.client_id}}",
        "credentials": "{{step_9.credentials}}",
        "encryption": "AES-256"
      }
    },
    {
      "step_id": 11,
      "name": "perform_baseline_audit",
      "agent": "audit-agent",
      "skill": "seo-audit-skill",
      "input": {
        "client_id": "{{step_1.client_id}}",
        "audit_depth": "comprehensive",
        "save_as_baseline": true
      }
    },
    {
      "step_id": 12,
      "name": "create_initial_strategy",
      "agent": "delivery-agent",
      "skill": "strategy-creation-skill",
      "input": {
        "client_id": "{{step_1.client_id}}",
        "audit_data": "{{step_11.results}}",
        "client_goals": "{{step_9.business_goals}}",
        "service_tier": "{{trigger.service_tier}}"
      }
    },
    {
      "step_id": 13,
      "name": "assign_initial_tasks",
      "agent": "delivery-agent",
      "action": "task_assigner",
      "input": {
        "client_id": "{{step_1.client_id}}",
        "strategy": "{{step_12.strategy}}",
        "task_count": 10,
        "priority": "high"
      }
    },
    {
      "step_id": 14,
      "name": "update_onboarding_status",
      "action": "database_update",
      "input": {
        "table": "clients",
        "id": "{{step_1.client_id}}",
        "fields": {
          "onboarding_status": "completed",
          "onboarding_completed_at": "{{now}}"
        }
      }
    },
    {
      "step_id": 15,
      "name": "trigger_delivery_workflow",
      "action": "trigger_workflow",
      "params": {
        "workflow_id": "monthly-delivery-workflow",
        "client_id": "{{step_1.client_id}}"
      }
    }
  ],
  
  "sla": {
    "max_duration_hours": 48,
    "alert_if_stalled_hours": 12
  }
}
```

---

## Workflow 4: Monthly Delivery (Growth SEO Ops)

**Workflow ID**: `monthly-delivery-workflow`  
**Trigger**: New month starts OR new client onboarded  
**Goal**: Execute monthly SEO work  
**Duration**: 30 days  
**Success Metric**: Tasks completed on time, client satisfaction

### Workflow Steps

```json
{
  "workflow_id": "monthly-delivery-workflow",
  "workflow_type": "delivery",
  "version": "2.3.0",
  
  "trigger": {
    "event_type": "month.started",
    "conditions": {
      "client.status": "active",
      "client.service_tier": ["growth_ops", "performance_ops"]
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "create_monthly_plan",
      "agent": "delivery-agent",
      "skill": "monthly-planning-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "previous_month_results": "{{get_previous_month_metrics}}",
        "service_tier": "{{client.service_tier}}"
      }
    },
    {
      "step_id": 2,
      "name": "technical_seo_audit",
      "agent": "delivery-agent",
      "skill": "technical-seo-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "check_types": ["crawl_errors", "broken_links", "site_speed", "mobile_issues"]
      },
      "parallel": true
    },
    {
      "step_id": 3,
      "name": "fix_technical_issues",
      "agent": "delivery-agent",
      "skill": "technical-fix-skill",
      "input": {
        "issues": "{{step_2.issues}}",
        "auto_fix_threshold": 0.9
      },
      "guardrails": {
        "require_approval_for_major_changes": true
      }
    },
    {
      "step_id": 4,
      "name": "create_content_calendar",
      "agent": "delivery-agent",
      "skill": "content-planning-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "post_count": "{{service_tier_config.posts_per_month}}",
        "keyword_targets": "{{step_1.keyword_priorities}}"
      }
    },
    {
      "step_id": 5,
      "name": "generate_blog_posts",
      "agent": "delivery-agent",
      "skill": "content-creation-skill",
      "input": {
        "content_calendar": "{{step_4.calendar}}",
        "brand_voice": "{{client.brand_voice}}",
        "min_word_count": 1500
      },
      "parallel": true,
      "guardrails": {
        "require_human_review": true,
        "plagiarism_check": true,
        "quality_score_min": 0.8
      }
    },
    {
      "step_id": 6,
      "name": "publish_approved_content",
      "agent": "delivery-agent",
      "action": "wordpress_api",
      "input": {
        "posts": "{{step_5.approved_posts}}",
        "status": "publish",
        "schedule_distribution": "even"
      }
    },
    {
      "step_id": 7,
      "name": "local_seo_optimization",
      "agent": "delivery-agent",
      "skill": "local-seo-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "tasks": [
          "gmb_post_creation",
          "citation_audit",
          "review_generation",
          "local_link_building"
        ]
      },
      "parallel": true
    },
    {
      "step_id": 8,
      "name": "link_building_outreach",
      "agent": "delivery-agent",
      "skill": "link-building-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "target_links": "{{service_tier_config.links_per_month}}",
        "quality_threshold": 40
      },
      "guardrails": {
        "no_black_hat_tactics": true,
        "require_approval_for_paid_links": true
      }
    },
    {
      "step_id": 9,
      "name": "track_performance",
      "agent": "reporting-agent",
      "skill": "performance-tracking-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "metrics": [
          "organic_traffic",
          "keyword_rankings",
          "backlinks",
          "conversions"
        ]
      },
      "schedule": "daily"
    },
    {
      "step_id": 10,
      "name": "generate_monthly_report",
      "agent": "reporting-agent",
      "skill": "reporting-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "period": "{{current_month}}",
        "include_insights": true,
        "include_recommendations": true
      },
      "wait_until": "{{end_of_month}}"
    },
    {
      "step_id": 11,
      "name": "send_monthly_report",
      "agent": "reporting-agent",
      "action": "email_sender",
      "input": {
        "template": "monthly_report",
        "report_url": "{{step_10.report_url}}",
        "summary": "{{step_10.executive_summary}}"
      }
    },
    {
      "step_id": 12,
      "name": "schedule_monthly_call",
      "agent": "reporting-agent",
      "action": "calendar_api",
      "input": {
        "meeting_type": "monthly_review",
        "duration_minutes": 30,
        "schedule_for": "{{first_week_of_next_month}}"
      }
    }
  ],
  
  "recurring": {
    "frequency": "monthly",
    "continue_while": "client.status == 'active'"
  }
}
```

---

## Workflow 5: Performance Monitoring & Alerting

**Workflow ID**: `performance-monitoring-workflow`  
**Trigger**: Continuous (runs every 6 hours)  
**Goal**: Detect issues and opportunities  
**Duration**: Ongoing  
**Success Metric**: Issue detection rate, response time

### Workflow Steps

```json
{
  "workflow_id": "performance-monitoring-workflow",
  "workflow_type": "monitoring",
  "version": "1.2.0",
  
  "trigger": {
    "schedule": "every 6 hours"
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "fetch_all_active_clients",
      "action": "database_query",
      "input": {
        "query": "SELECT * FROM clients WHERE status = 'active'"
      }
    },
    {
      "step_id": 2,
      "name": "check_each_client",
      "action": "for_each",
      "input": {
        "items": "{{step_1.clients}}",
        "parallel": true,
        "max_concurrency": 10
      },
      "sub_steps": [
        {
          "step_id": "2a",
          "name": "fetch_latest_metrics",
          "agent": "reporting-agent",
          "action": "analytics_api",
          "input": {
            "client_id": "{{item.id}}",
            "metrics": ["traffic", "rankings", "conversions"],
            "period": "last_7_days"
          }
        },
        {
          "step_id": "2b",
          "name": "detect_anomalies",
          "agent": "optimization-agent",
          "skill": "anomaly-detection-skill",
          "input": {
            "current_metrics": "{{step_2a.metrics}}",
            "historical_baseline": "{{get_baseline(item.id)}}",
            "sensitivity": 0.2
          }
        },
        {
          "step_id": "2c",
          "name": "alert_if_issue_detected",
          "action": "conditional",
          "conditions": [
            {
              "if": "{{step_2b.traffic_drop > 20%}}",
              "then": "send_alert",
              "params": {
                "alert_type": "traffic_drop",
                "severity": "high"
              }
            },
            {
              "if": "{{step_2b.ranking_drop > 5_positions}}",
              "then": "send_alert",
              "params": {
                "alert_type": "ranking_drop",
                "severity": "medium"
              }
            },
            {
              "if": "{{step_2b.conversion_drop > 15%}}",
              "then": "send_alert",
              "params": {
                "alert_type": "conversion_drop",
                "severity": "high"
              }
            }
          ]
        },
        {
          "step_id": "2d",
          "name": "detect_opportunities",
          "agent": "optimization-agent",
          "skill": "opportunity-detection-skill",
          "input": {
            "client_id": "{{item.id}}",
            "check_for": [
              "new_keyword_opportunities",
              "competitor_weakness",
              "content_gaps",
              "link_opportunities"
            ]
          }
        },
        {
          "step_id": "2e",
          "name": "create_tasks_for_opportunities",
          "action": "conditional",
          "conditions": [
            {
              "if": "{{step_2d.opportunities.length > 0}}",
              "then": "create_tasks",
              "params": {
                "client_id": "{{item.id}}",
                "opportunities": "{{step_2d.opportunities}}"
              }
            }
          ]
        }
      ]
    }
  ],
  
  "recurring": {
    "frequency": "every 6 hours",
    "continue_indefinitely": true
  }
}
```

---

## Workflow 6: Approval Processing

**Workflow ID**: `approval-processing-workflow`  
**Trigger**: Approval requested  
**Goal**: Route to human, get decision, execute  
**Duration**: Varies by approval type  
**Success Metric**: Approval response time

### Workflow Steps

```json
{
  "workflow_id": "approval-processing-workflow",
  "workflow_type": "governance",
  "version": "1.1.0",
  
  "trigger": {
    "event_type": "approval.requested"
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "create_approval_record",
      "action": "database_insert",
      "input": {
        "table": "approvals",
        "data": {
          "approval_type": "{{trigger.approval_type}}",
          "requested_by": "{{trigger.agent_id}}",
          "request_data": "{{trigger.request_data}}",
          "priority": "{{trigger.priority}}",
          "expires_at": "{{now + timeout}}"
        }
      }
    },
    {
      "step_id": 2,
      "name": "determine_approver",
      "action": "approver_selector",
      "input": {
        "approval_type": "{{trigger.approval_type}}",
        "selection_strategy": "role_based"
      }
    },
    {
      "step_id": 3,
      "name": "notify_approver",
      "action": "multi_channel_notify",
      "input": {
        "approver_id": "{{step_2.approver_id}}",
        "channels": ["email", "slack", "sms"],
        "message": "{{render_approval_request}}",
        "approval_url": "{{dashboard_url}}/approvals/{{step_1.approval_id}}"
      }
    },
    {
      "step_id": 4,
      "name": "wait_for_decision",
      "action": "wait_for_event",
      "input": {
        "event_types": ["approval.approved", "approval.rejected"],
        "timeout": "{{trigger.timeout_hours}} hours"
      },
      "on_event": "step_5",
      "on_timeout": "handle_timeout"
    },
    {
      "step_id": 5,
      "name": "execute_decision",
      "action": "conditional_branch",
      "conditions": [
        {
          "if": "{{event.decision == 'approved'}}",
          "then": "execute_approved_action"
        },
        {
          "if": "{{event.decision == 'rejected'}}",
          "then": "notify_rejection"
        }
      ]
    },
    {
      "step_id": 6,
      "name": "log_decision",
      "action": "event_emitter",
      "input": {
        "event_type": "approval.completed",
        "payload": {
          "approval_id": "{{step_1.approval_id}}",
          "decision": "{{event.decision}}",
          "approver": "{{event.approver_id}}",
          "notes": "{{event.notes}}"
        }
      }
    }
  ],
  
  "exit_conditions": [
    {
      "name": "execute_approved_action",
      "action": "resume_workflow",
      "params": {
        "workflow_id": "{{trigger.workflow_id}}",
        "approval_result": "approved"
      }
    },
    {
      "name": "notify_rejection",
      "action": "resume_workflow",
      "params": {
        "workflow_id": "{{trigger.workflow_id}}",
        "approval_result": "rejected",
        "reason": "{{event.notes}}"
      }
    },
    {
      "name": "handle_timeout",
      "action": "auto_reject_and_notify",
      "params": {
        "reason": "Approval expired"
      }
    }
  ]
}
```

---

## Workflow 7: Churn Prevention

**Workflow ID**: `churn-prevention-workflow`  
**Trigger**: Churn risk detected  
**Goal**: Re-engage at-risk client  
**Duration**: 14 days  
**Success Metric**: Retention rate

### Workflow Steps

```json
{
  "workflow_id": "churn-prevention-workflow",
  "workflow_type": "retention",
  "version": "1.0.0",
  
  "trigger": {
    "event_type": "churn_risk.detected",
    "conditions": {
      "risk_score": {"gte": 0.7}
    }
  },
  
  "steps": [
    {
      "step_id": 1,
      "name": "analyze_churn_signals",
      "agent": "optimization-agent",
      "skill": "churn-analysis-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "signals": "{{trigger.signals}}"
      }
    },
    {
      "step_id": 2,
      "name": "notify_account_manager",
      "action": "slack_notifier",
      "input": {
        "channel": "#client-success",
        "message": "⚠️ Churn risk detected for {{client.business_name}}",
        "details": "{{step_1.analysis}}"
      }
    },
    {
      "step_id": 3,
      "name": "schedule_check_in_call",
      "action": "calendar_api",
      "input": {
        "meeting_type": "urgent_check_in",
        "duration_minutes": 30,
        "priority": "high"
      }
    },
    {
      "step_id": 4,
      "name": "prepare_retention_offer",
      "agent": "sales-agent",
      "skill": "retention-offer-skill",
      "input": {
        "client_id": "{{trigger.client_id}}",
        "churn_reasons": "{{step_1.likely_reasons}}",
        "offer_types": ["discount", "service_upgrade", "custom_solution"]
      }
    },
    {
      "step_id": 5,
      "name": "execute_retention_strategy",
      "action": "human_task",
      "input": {
        "assigned_to": "{{client.account_manager}}",
        "task": "Execute retention strategy",
        "context": "{{step_4.offer}}",
        "deadline": "{{now + 48 hours}}"
      }
    },
    {
      "step_id": 6,
      "name": "wait_for_outcome",
      "action": "wait_for_event",
      "input": {
        "event_types": ["client.retained", "client.churned"],
        "timeout_hours": 336
      }
    },
    {
      "step_id": 7,
      "name": "log_outcome",
      "action": "database_update",
      "input": {
        "table": "clients",
        "id": "{{trigger.client_id}}",
        "fields": {
          "churn_risk_score": "{{updated_score}}",
          "retention_actions_taken": "{{actions_log}}"
        }
      }
    }
  ]
}
```

---

## Workflow Orchestration Engine

### Core Engine Pseudocode

```python
class WorkflowEngine:
    def __init__(self):
        self.active_workflows = {}
        self.event_queue = EventQueue()
        self.state_store = StateStore()
        
    def trigger_workflow(self, workflow_id, trigger_data):
        """Initiate a new workflow instance"""
        workflow_def = self.load_workflow_definition(workflow_id)
        instance_id = generate_uuid()
        
        workflow_instance = {
            "instance_id": instance_id,
            "workflow_id": workflow_id,
            "status": "running",
            "current_step": 1,
            "context": trigger_data,
            "started_at": now()
        }
        
        self.active_workflows[instance_id] = workflow_instance
        self.state_store.save(instance_id, workflow_instance)
        
        self.execute_next_step(instance_id)
        
    def execute_next_step(self, instance_id):
        """Execute the next step in the workflow"""
        instance = self.active_workflows[instance_id]
        workflow_def = self.load_workflow_definition(instance["workflow_id"])
        
        current_step = workflow_def["steps"][instance["current_step"] - 1]
        
        try:
            result = self.execute_step(current_step, instance["context"])
            
            # Update context with step result
            instance["context"][f"step_{current_step['step_id']}"] = result
            
            # Determine next step
            next_step = self.determine_next_step(current_step, result)
            
            if next_step:
                instance["current_step"] = next_step
                self.state_store.save(instance_id, instance)
                self.execute_next_step(instance_id)
            else:
                self.complete_workflow(instance_id)
                
        except Exception as e:
            self.handle_error(instance_id, current_step, e)
            
    def execute_step(self, step, context):
        """Execute a single workflow step"""
        if step["action"] == "execute_skill":
            return self.execute_skill(step, context)
        elif step["action"] == "wait_for_event":
            return self.wait_for_event(step, context)
        elif step["action"] == "conditional_branch":
            return self.evaluate_conditions(step, context)
        else:
            return self.execute_tool(step, context)
            
    def handle_error(self, instance_id, step, error):
        """Handle step execution errors"""
        if step.get("error_handling") == "retry":
            self.retry_step(instance_id, step)
        elif step.get("error_handling") == "skip":
            self.skip_step(instance_id)
        else:
            self.fail_workflow(instance_id, error)
            
    def complete_workflow(self, instance_id):
        """Mark workflow as completed"""
        instance = self.active_workflows[instance_id]
        instance["status"] = "completed"
        instance["completed_at"] = now()
        
        self.state_store.save(instance_id, instance)
        self.emit_event("workflow.completed", instance)
        
        del self.active_workflows[instance_id]
```

---

## Next Steps

1. ✅ Executive Blueprint complete
2. ✅ Agent Zero Architecture complete
3. ✅ Database Schema complete
4. ✅ Skill Framework complete
5. ✅ Website Sitemap & Copy complete
6. ✅ Workflow Automations complete
7. ⏭️ API contracts
8. ⏭️ KPI dashboard spec
9. ⏭️ Rollout plan
10. ⏭️ Task checklist
