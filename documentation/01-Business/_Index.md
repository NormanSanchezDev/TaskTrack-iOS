---
title: "Business"
aliases: []
type: moc
status: active
created: 2026-12-01
updated: 2026-12-01
platform: []
layer: []
feature: []
tags:
  - type/moc
related: []
---

# Business

| Section | Content | Template |
|---------|---------|----------|
| [[01-Business/01-UserStories/_Index\|User stories]] | What users need, with acceptance criteria | `User Story` |
| [[01-Business/02-ExternalBugs/_Index\|External bugs]] | Defects reported from outside the team | `External Bug` |
| [[01-Business/03-InternalBugs/_Index\|Internal bugs]] | Defects found during development | `Internal Bug` |
| [[01-Business/04-ChangeRequest/_Index\|Change requests]] | Changes to existing behaviour or structure | `Change Request` |

```d2
direction: right
us: User story
cr: Change request
bug: Bug
feat: Feature note
adr: ADR
rel: Release notes
us -> feat: implemented in
cr -> adr: may produce
cr -> feat: changes
bug -> feat: affects
feat -> rel: ships in
bug -> rel: fixed in
```

Back to [[README|Home]].
