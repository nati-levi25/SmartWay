# ADR-[NUMBER]: [Short Title]

**Date:** [YYYY-MM-DD]
**Status:** Proposed | Accepted | Superseded | Deprecated
**Deciders:** [List of people who participated in the decision]
**Supersedes:** [ADR-XXX if this replaces a previous decision, otherwise N/A]
**Superseded by:** [ADR-XXX if this has been replaced, otherwise N/A]

---

## Context

[Describe the situation that necessitated this decision. What problem are we trying to solve? What forces are at play — technical constraints, team skills, time pressure, regulatory requirements, performance requirements?

This section should give a reader with no prior context enough background to understand why a decision was needed. Do not frame it in terms of options yet — just the situation.]

---

## Decision Drivers

[List the factors that mattered most in making this decision, ordered by importance:]

1. [e.g., Must not break backward compatibility with app v1.x clients]
2. [e.g., Must achieve < 200ms p99 latency for route computation]
3. [e.g., Team has deep experience with PostgreSQL but not with graph databases]
4. [e.g., Must be deployable without requiring client-side changes]

---

## Options Considered

### Option 1: [Name]

[Describe what this option involves — what would we build or change, how would it work?]

**Pros:**
- [Specific advantage relevant to this problem]
- [Another advantage]

**Cons:**
- [Specific disadvantage or risk]
- [Another disadvantage]

**Estimated effort:** [Small / Medium / Large]

---

### Option 2: [Name]

[Description]

**Pros:**
- [...]

**Cons:**
- [...]

**Estimated effort:** [Small / Medium / Large]

---

### Option 3: [Name] *(if applicable)*

[Description]

**Pros:**
- [...]

**Cons:**
- [...]

**Estimated effort:** [Small / Medium / Large]

---

## Decision

**We choose: Option [N] — [Name]**

[One to three paragraphs explaining why this option was selected over the others. Reference the decision drivers. Be honest about trade-offs — this record should be useful to someone who disagrees and wants to understand why this choice was made.]

---

## Consequences

### Positive
- [Expected benefit that this decision delivers]
- [Another benefit]

### Negative
- [Cost or trade-off that we accept with this decision]
- [Another trade-off]

### Risks
- [Known risk that this decision introduces — and how we plan to mitigate it]
- [Another risk]

### What We Will Monitor
[How will we know if this decision was correct? What metrics or signals will tell us it is working — or that we need to revisit it?]

- [e.g., Route computation p99 latency — target < 200ms; review in 60 days]
- [e.g., Developer friction in adding new navigation algorithms — survey in next sprint retro]

---

## Implementation Notes

[Optional: specific guidance for the engineers implementing this decision. Not a full implementation plan — just the parts that are non-obvious or where the decision constrains the implementation.]

---

## References

- [Link to relevant ticket, PR, or discussion]
- [Link to relevant research or external documentation]
- [Link to relevant prior ADR]
