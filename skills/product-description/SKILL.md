---
name: product-description
description: Write brief, human-readable product descriptions for non-technical stakeholders. Use when turning technical plans, feature discussions, or implementation details into user-facing behavior, access rules, and explicit exclusions for PMs, support, or sales—whether for a task, comment, document, or chat.
---

# Product description

Translate supplied context into a concise product description a non-technical person
can understand: who benefits, what changes for them, who can access it, and what is
outside the current scope.

## Construct the message

1. Extract the current problem, affected people, visible behavior, access rules,
   and explicit exclusions from the available context.
2. Separate confirmed decisions from proposals. Preserve uncertainty in plain
   words; do not turn suggestions into commitments. If a missing or conflicting
   decision prevents a useful description, ask a focused question before drafting.
   Otherwise mark missing details as “Not specified” and unresolved choices as
   “To be decided” in the relevant section. Do not invent access rules, benefits,
   exclusions, or future promises to fill the template.
3. Describe outcomes rather than implementation. Say what people see and can do,
   using familiar names such as “clients,” “partners,” and “admins.” Preserve
   meaningful access boundaries, such as seeing only one's own information.
   Include concrete fields, ordering, page sizes, or colors when they affect the
   experience and are supported by the context.
4. Return only the description in the format below. Keep the goal to 1–2 sentences
   covering who gets what and the problem today. Use short bullets; aim for no
   more than 200 words overall. Replace `<users>` with the relevant audience.
   Match the user's language, translating the headings when appropriate.

```markdown
**Goal:** [Who gets what, and the problem today.]

**What <users> will see/do**
- [Concrete visible behavior.]

**Who can see it**
- [Access rules in plain words.]

**Not included for now**
- [Explicit out-of-scope items, or “Not specified.”]
```

## Boundaries

- Keep the message product-only: no code, endpoints, file paths, internal role
  identifiers, types, components, databases, repositories, or library names.
  Translate technical facts into their observable effect; omit implementation-only
  details. User-visible product names and labels are fine.
- Keep technical scope and implementation decisions outside this message. This
  skill does not create or update a separate technical plan.
- Produce text, independent of destination. Publishing, saving files, fetching
  tasks, and approval workflows belong to the surrounding request, not this skill.

Before returning, check that each claim is supported, proposed behavior remains
recognizable as proposed, and a PM, support agent, or salesperson can understand
all bullets without knowing how the product is built.
