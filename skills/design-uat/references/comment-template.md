# UAT comment template

```
@<Developer> Design UAT for <feature> on build `<commit>`, all issues in one place.
Checked in Hindi and English against <Figma / Design.md / copy comment>.
Please fix these in one build. Each image shows Figma on the left and the app on the right.

**A. Missing or wrong element**

| # | Where | Now | Should be |
|---|---|---|---|
| 1 | <screen, element> | <what the app shows> | <what design shows> |

![<image>](<upload url>)

**B. Font size, weight and colour**

| # | Where | Now | Should be |
|---|---|---|---|
| 2 | <screen, "हिंदी / English" label> | 14 Regular | 14 SemiBold |

![...](...)

**C. Copy**

| # | Where | Now | Should be |
|---|---|---|---|
| 3 | <screen, element> | <app text> | <design text> |

![...](...)

<Hindi text is all correct.> Everything else passes in both languages: <list>.
```

Rules: numbered across groups; quote Hindi and English labels; give exact values;
omit empty groups; no em-dashes; no other tickets, PRs, Remote Config or analytics.
