# User Story: [Story Title]

**Story ID:** US-[NNN]
**Epic:** [Epic name or ID]
**Author:** [Name]
**Date:** [YYYY-MM-DD]
**Priority:** Must Have | Should Have | Could Have | Won't Have (this sprint)
**Story Points:** [1 / 2 / 3 / 5 / 8]
**Sprint:** Sprint [N]
**Status:** Backlog | Ready | In Progress | In Review | Done

---

## Story Statement

**As a** [specific user role — end user / venue admin / venue staff / anonymous visitor],
**I want to** [accomplish a specific goal],
**so that** [I receive this value or benefit].

---

## Context

[1–3 sentences giving the reader context about when and why this story matters. What is the user doing before this, and what do they need to do after? This is not a repeat of the story statement — it's the surrounding scenario.]

---

## Acceptance Criteria

Each criterion must be independently verifiable and specific. Use Given/When/Then for behavioral criteria.

**AC-01: [Criterion Title]**
```
Given  [relevant context / precondition]
When   [user performs an action / event occurs]
Then   [specific, observable outcome]
 And   [optional additional outcome]
```

**AC-02: [Criterion Title]**
```
Given  [...]
When   [...]
Then   [...]
```

**AC-03: Error Handling**
```
Given  [a failure condition]
When   [user action]
Then   [graceful error message and recovery option]
```

**AC-04: Accessibility**
```
Given  [a user who relies on screen reader / accessibility routing]
When   [same user action as the happy path]
Then   [equivalent accessible outcome]
```

---

## UI Notes

[Describe or sketch the expected user interface. Reference a Figma frame if available. Note any states: loading, empty, error, success.]

**States to design and implement:**
- **Loading:** [Describe skeleton or spinner behavior]
- **Success:** [Describe what the user sees on success]
- **Empty:** [Describe zero-data or first-time state]
- **Error:** [Describe the error message and what action the user can take]

---

## Technical Notes

[Pre-work or constraints the developer needs to know before starting. Only include information that is non-obvious or that changes how the developer would approach the implementation.]

- [e.g., This requires a new `GET /api/v1/venues/:id/search` endpoint — see API spec FEAT-XXX]
- [e.g., Search results must be cached in Redis; see the caching strategy in `backend-lead` agent]
- [e.g., The BLoC for this feature shares state with the existing `NavigationBloc` — discuss before creating a new BLoC]

---

## Dependencies

| Dependency                        | Type              | Status   | Blocking? |
|-----------------------------------|-------------------|----------|-----------|
| [US-XXX: Story this depends on]   | Internal / Story  | Done / In Progress | Yes / No |
| [FEAT-XXX: API endpoint needed]   | Internal / Feature| Ready    | Yes       |
| [External: floor plan from venue] | External / Client | Pending  | Yes       |

---

## Definition of Done

- [ ] All acceptance criteria verified by the assignee
- [ ] Code reviewed and approved by at least one other engineer
- [ ] Unit / widget / BLoC tests written for all acceptance criteria
- [ ] CI passing (lint, tests, coverage)
- [ ] Verified on staging (and on a physical device for Flutter stories)
- [ ] Accessibility: tested with TalkBack (Android) or VoiceOver (iOS) if applicable
- [ ] Product owner has signed off on the behavior

---

## Notes and Decisions

[Record decisions made during development that are not captured elsewhere — e.g., why a specific UI choice was made, or why an AC was relaxed. This makes the story useful as a historical record.]

- [Date] — [Note or decision]
