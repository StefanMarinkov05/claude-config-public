# Runbook: <alert name or operational task>

<!-- One file per alert or operational task: <kebab-alert-or-task>.md. Written for someone
     woken at 3 a.m.: commands are copy-pasteable, decisions are explicit. If the incident needs
     a product change, write a new intent and link it here. -->

Last tested: <YYYY-MM-DD> (game day / real incident) · Owner: <team or role>

**Trigger.** <alert condition, dashboard link, or "on request">
**Impact.** <who or what is affected, and how badly>
**Severity guide.** <when this is SEV-1/2/3>

## Diagnose
1. <check>  →  if <result>: go to <step/section>
   ```
   <command>
   ```

## Mitigate
1. <the safest action first>

## Roll back
<exact steps, and how to confirm the rollback worked>

## Escalate
<when, and to whom>

## Afterwards
- Troubleshooting entry if the cause was non-obvious · post-incident review · new intent if needed
