# Standing-corpus ablation

Load when re-justifying prose that already stands — a corpus grown by
accretion where nobody can say which paragraphs still earn their place.
The question is an eval question (does this text change behavior), not
a lesson-mining one, which is why it lives under `validate`.

- **Three arms, same tasks.** A: the standing corpus as-is. B: the
  corpus with the candidate prose removed, domain facts kept. C:
  minimal — task plus domain facts only. B-vs-A prices the prose;
  C is the floor that shows what the corpus buys at all.
- **Pre-register the prune rule before any trial runs.** Write down,
  in advance, the result that deletes the prose — for example: B
  matches A within the stated margin across
  `mstack/values.md#eval.run-floor` replicates per arm, so the prose
  goes. A prune rule written after seeing scores is a rationalization.
- **Audit the transcripts, not the self-reports.** From the files
  each candidate actually opened: list prose that was never opened
  in any arm — it cannot have changed behavior, so it is a prune
  candidate regardless of score. Void any trial where a candidate
  saw the rubric, an arm label, or another arm's material; a leaked
  trial measures the leak, not the prose.
- **Prune by the rule, keep the why.** Prose the rule deletes goes in
  the same change that records the result; prose that survives keeps
  its reason attached. Ablation decides whether text stays, never
  whether its why may be cut.
