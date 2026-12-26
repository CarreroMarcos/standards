## 8. Runbook (`docs/runbooks/<symptom-or-service>.md`)

**Include & why:** Exact alert names/error signatures (deterministic triage match), **read-only diagnostics separated from mutating mitigations** (safe for autonomous agent diagnostics while gating destructive ops on human approval), explicit "recent deploy → rollback" branch, and measurable **Recovery Criteria** + `last_verified` date.
**Leave out:** Architecture essays, hardcoded secrets/ephemeral pod IDs, and vague commands ("check logs").

````markdown
---
service: <service-name>
owner: <team-or-channel>
severity: P1 # P1 | P2 | P3
last_verified: YYYY-MM-DD
---

# Runbook: <Symptom or Alert Name>

## 1. Symptoms & Triggers
- **Alert / Error:** `<exact alert name or log signature>`
- **Healthy baseline:** `<metric threshold>`

## 2. Impact
<User-facing effect, affected tenants/regions, data-integrity risk.>

## 3. Diagnostic Commands (Read-Only)
```bash
<copy-pasteable read-only check>
```
- **Recent deploy in last 30m?** Jump directly to Section 5 (Rollback).

## 4. Mitigation (Mutating — Human Approval Gate for Destructive Ops)
1. <Ordered, idempotent containment step + exact command>

## 5. Rollback
```bash
<exact revert command for code/config/migration>
```

## 6. Verification & Escalation
- **Recovered when:** `<metric back to baseline for N min + synthetic check passes>`
- **Escalate after `<N>` min:** `<role/contact>`
````
