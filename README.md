# abap-dev-benchmark

Benchmark comparing two ways an AI agent develops ABAP:

- **A – on-stack:** directly in the ABAP system via ADT (MCP server ARC-1)
- **B – off-stack:** abapGit files in Git, pulled into the system by the
  installer `ZAIK_INSTALL_AND_REPAIR` (abap-installation-kit)

Measured per task: tokens, wall-clock time, tool calls, rework, success.

## Layout

- `src/` – abapGit sources of variant B (objects prefixed `ZBG_`)
- `results/` – measurements and evaluation

## License

Copyright (c) 2026 Brandeis Consulting. All rights reserved.
No license is granted to use, copy, modify or distribute this code.
