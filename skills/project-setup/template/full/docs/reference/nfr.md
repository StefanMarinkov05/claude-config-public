# Non-functional requirements

<!-- Measurable targets only. Each one names where it is checked, so it can't silently rot.
     Intents reference these IDs in spec.md. -->

Last verified: <YYYY-MM-DD>

| ID | Quality | Target | Measured by | Checked in | Status |
|---|---|---|---|---|---|
| NFR-1 | Latency | p95 < <N> ms for <endpoint> | <load test / APM> | <CI job / dashboard> | met / at risk / unmet |
| NFR-2 | Availability | <N>% monthly | <uptime monitor> | <dashboard> | |
| NFR-3 | Security | <e.g. OWASP ASVS L1> | <scanner / review> | <CI job> | |
| NFR-4 | Accessibility | <e.g. WCAG 2.2 AA> | <axe / manual audit> | <CI job> | |
| NFR-5 | Privacy | <e.g. no PII in logs> | <test / log scan> | <CI job> | |
