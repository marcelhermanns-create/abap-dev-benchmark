# Raw metrics (from the agent runtime)

`tokens` = subagent_tokens reported by the runtime at the end of the agent (cumulative for a resumed agent).
`duration` = wall-clock of the agent run. Blocker time = time lost to a cause outside the variant.

| Run | tokens | tool calls | duration | note |
|---|---|---|---|---|
| Spec S3 | 217,238 | 20 | 427 s | not part of the comparison |
| Spec S2 | 259,049 | 35 | 738 s | not part of the comparison |
| Spec S1 | 230,048 | 18 | 520 s | not part of the comparison |
| S2 A | 148,781 | 31 | 288 s | done, 24/24 active, 16/16 unit |
| S2 B part 1 | 238,122 | 53 | 840 s | blocked: installer created packages in component HOME (kit bug, fixed by coordinator) |
| S2 B part 2 | 246,014 (cumulative) | 5 | 90 s | done, 24/24 active, 16/16 unit |
| S3 A | 109,890 | 13 | 105 s | done, 5/5 active, 8/8 unit |
| S3 B | 112,777 | 16 | 247 s | done, 5/5 active, 8/8 unit; 2 push/installer cycles + 1 control run |
| S1 B part 1 | 150,514 | 30 | 358 s | blocked: pull aborted, abapGit tried to delete SU24 (SUSH) of the S2 app – descriptor lacked manualContent (setup error, fixed by coordinator) |
| S1 B part 2 | 167,583 (cumulative) | 9 | 194 s | done, 12/12 active, 6/6 unit, SRVB published by pull; 1 wasted installer run (pushed late) |
| S1 A | 118,904 | 24 | 207 s | done, 12/12 active, 6/6 unit, SRVB published |
| E2E check S1+S2 | 177,315 | 54 | 456 s | not part of the comparison; both demos run end-to-end |
| E2E check S3 | 135,838 | 29 | 248 s | not part of the comparison; demo runs end-to-end |
