---
"pi-clinepass-provider": minor
---

Remove seven IDs that Cline dropped from ClinePass (#126). There are no
aliases; update saved model selections and scripts:

- `cline-pass/deepseek-v4.1-flash` → `cline-pass/deepseek-v4.1-flash-1214`
  (the old ID still answered through a fallback route, but Cline no longer
  lists it)
- `cline-pass/minimax-m3` (HTTP 404) → `cline-pass/minimax-m3.1-flash`
- `cline-pass/qwen3.7-max` and `cline-pass/qwen3.7-plus` (provider rejects
  the model) → `cline-pass/qwen3.8-max`
- `cline-pass/mimo-v2.6-flash` and `cline-pass/mimo-v2.6-pro` (HTTP 404) and
  `cline-pass/muse-spark-1.3-contributor` (upstream "not a valid model ID")
  have no direct successor.

The catalog now matches Cline's pass lineup feed exactly. The image smoke test
covers all seven image-capable models.
