# Evidence-path detail and examples

Load when designing the evidence path for a specific system, deciding
whether to build an affordance, or when a claim/uncertainty pair needs
sharpening.

## Claim + uncertainty (step 1)

Bad: "The retry logic will work."
Good: "Retries fire on 503 with backoff, never on 400. Uncertainty:
the staging LB may not return real 503 responses, so a green test
could be measuring the mock, not the path."

## Designing from the system (step 2)

Derive the path from what this system actually offers: controllable
inputs, observable effects, state transitions, invariants, boundaries,
artifacts, repeatability. Generate alternatives before choosing — the
purpose is not to pick a familiar technique but to decide how *this
system* can reveal the truth of *this change*. Prefer the path that
yields a trustworthy conclusion at proportionate cost, and record each
alternative's limits alongside the choice.

## Affordances (step 4)

When the system leaves the decisive truth too indirect or ambiguous,
add the smallest capability that makes the relevant state
controllable, observable, and repeatable for an agent. **Decide
temporary vs durable before building:** a temporary affordance is
removed once it has served its purpose; a durable one is a product or
project decision, not a side effect. When a durable affordance should
outlive the change, the handoff goes to `verify-app` — or to the
project's own checks — deliberately, never by drift.

Bad: a debug endpoint left in the diff because it was useful once.
Good: "temporary probe, removed in the same diff" — or a deliberate
handoff: "this becomes the project's health check, tracked as such."

## Researching the unfamiliar (step 5)

When the path depends on an unfamiliar dependency, framework, or
external service, research first: the official or project-specific
facilities, constraints, and trade-offs that bear on this exact
verification problem. A path built on assumption is a plan to be
surprised.
