# Coverage map — factors and tiers

Load when building the coverage map or grading a factor into a tier.

## Evidence factors

List every factor the question could touch, search each one, and
record the result:

- the change history behind the target
- the review discussion on those changes
- the design documents or specs
- the incident and error record that motivated any defenses
- the runtime/infra signals the code reacts to
- the product or data reality it encodes

**A searched-and-absent factor is a finding, not a gap** — evidence of
absence goes on the map next to evidence of presence. An unchecked row
is a hole; a checked-empty row is a result.

## Confidence tiers

- **Found** — direct evidence (a commit message, a review comment, a
  spec paragraph, a metric) says so; quote the source.
- **Infer** — the shape strongly suggests a cause but no source states
  it; mark it Infer and keep the reasoning visible.
- **Competing** — two or more sources point different ways; hold both,
  never pick the convenient one.
- **Unknown** — no evidence and no responsible inference; say so
  plainly.

**Never present an Infer as a Found.** Promoting an Infer needs new
evidence, not stronger wording. When the trail runs cold, resist the
urge to fill it: an honest Unknown outranks a confident guess every
time.
