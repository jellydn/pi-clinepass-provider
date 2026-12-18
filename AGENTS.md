# pi-clinepass-provider — Agent Guide

## Identity

pi extension that registers `"clinepass"` as a model provider via pi's `openai-completions` streaming. Entry point: `src/index.ts` (default export receiving `ExtensionAPI`).

Models are referenced as `clinepass/cline-pass/<slug>` (e.g. `clinepass/cline-pass/deepseek-v4.1-flash`). When invoking pi directly: `--model clinepass/cline-pass/...`.

## Implementation notes (all AI tools)

During any implementation work — pi, Cursor, Codex, Claude Code, OpenCode, or other agents — **append** to `.planning/implement-notes.md` whenever you hit a blocker, discover an issue, uncover a non-obvious finding, or learn something worth preserving for the next session.

- **When:** as soon as the item is known; do not defer to PR/merge time.
- **What:** blockers (cannot proceed), issues (bugs/gaps), findings (surprising behaviour), learnings (conventions, API quirks, test tricks).
- **How:** one dated entry per item; append under `## Entries` (newest at bottom). See the file header for the entry template.
- **Scope:** repo work only — no secrets, tokens, or personal data.
- **Unrelated bugs:** write the note, and also open an issue with `gh issue create --label agent-found --title "<title>" --body-file - <<'AGENT_FOUND_EOF'`, then the body, then a line with only `AGENT_FOUND_EOF` (the quoted delimiter stops the shell from running backticks or `$(...)` in the body; do not put backticks, `$`, `\`, or double quotes in the title; if the label is missing, create it first with `gh label create agent-found`). Do not fix the bug in the current change.

This file is the handoff trail between agents and humans. If you resolve an item later, add a follow-up line under the same entry rather than deleting it.

## Commands

| Command                 | What it does                                      |
| ----------------------- | ------------------------------------------------- |
| `npm test`              | Unit tests via Vitest                             |
| `npm run test:watch`    | Watch mode                                        |
| `npm run test:e2e`      | E2E smoke tests (requires `CLINE_API_KEY` + `pi`) |
| `npm run lint`          | Lint with oxlint (`--config .oxlintrc.json`)      |
| `npm run format`        | Format with oxfmt (in-place)                      |
| `npm run format:check`  | Check formatting without writing                  |
| `npm run typecheck`     | `tsc` (no emit via `tsconfig.json`)               |
| `npm run release`       | `bumpp` (prompts version, commits, tags, pushes)  |
| `npm run release:patch` | `bumpp patch`                                     |
| `npm run release:minor` | `bumpp minor`                                     |
| `npm run release:major` | `bumpp major`                                     |
| `npm run pub`           | `npm publish` (run after `release:*`)             |

`tsconfig.json` has `noEmit: true` — pi loads `.ts` source directly. No build step. `.npmignore` ensures clean publishes.

## Architecture

- **`src/index.ts`** — Entry. Calls `pi.registerProvider()`, wires models + OAuth + error handler.
- **`src/env.ts`** — Constants (`DEFAULT_API_BASE`, `ENV_API_KEY`, `PROVIDER_NAME`), `resolveApiBase()`, `sanitizeApiKey()`, `buildEndpointUrl()`.
- **`src/auth.ts`** — API key resolution chain: env var → `~/.cline/data/settings/providers.json` → `~/.pi/agent/auth.json`. Shared `walkAuthPaths()` / `walkClineProviderSettings()` utilities used by both auth and workos modules.
- **`src/models.ts`** — Explicit static model definitions with pricing, token limits, modalities, and thinking level maps. No runtime catalog discovery.
- **`src/workos.ts`** — WorkOS OAuth protocol adapter: credential extraction from providers.json and `~/.pi/agent/auth.json`, token refresh via Cline's `/api/v1/auth/refresh`, `isWorkosToken()` check.
- **`src/oauth.ts`** — `/login` flow: auto-detects existing WorkOS credentials, falls back to browser-assisted manual API key paste. `refreshToken()` delegates to WorkOS refresh or returns static key unchanged.
- **`src/error-handler.ts`** + **`src/errors.ts`** — `message_end` handler that classifies ClinePass 401/403/429 errors into user-friendly notifications.
- **`src/utils.ts`** — Type guards (`isRecord`, `stringValue`).
- **`tests/type/contract.ts`** — Type-level contract: verifies the default export conforms to `ExtensionAPI` at compile time. Checked by `tsc` since `tsconfig.json` `include` covers all of `src/**/*.ts` + `tests/**/*.ts` (broader than vitest, which only runs `tests/**/*.test.ts`).

## Testing

- **Unit tests** (`tests/unit/`) — Use dependency injection (`AuthKeyOptions`, `WorkosRefreshOptions`). No FS or network. `vitest.config.ts` includes `tests/**/*.test.ts`. Run with `npm test`.
- **Type contract** (`tests/type/contract.ts`) — Verified by `npm run typecheck`. If pi changes `ExtensionAPI`, this fails at compile time.
- **E2E** (`tests/e2e/smoke.sh`) — Runs `pi --no-extensions -e <path>` with real `CLINE_API_KEY`. Requires `pi` CLI globally. CI runs only on `workflow_dispatch` with `run_e2e=true`.
- **Covered modules** — 1:1 test-to-module mapping (`env.test.ts`, `auth.test.ts`, `models.test.ts`, etc.).
- **CI matrix** (`.github/workflows/ci.yml`) runs unit tests against 3 variants: latest pi + Node 22, **pinned minimum pi `0.80.2`** + Node 22, and latest pi + Node 24. The min-pi pin exists to catch `ExtensionAPI` contract drift — if you use a newer pi-only API, that job fails. Lint + format checks run only on the canonical latest/Node 22 job.

## Key gotchas

- **Pre-commit hooks via prek** — `prek install` after clone; `prek run --all-files` to check manually. Runs `oxlint` + `oxfmt --check`. Also runs builtin hooks: trailing-whitespace, end-of-file-fixer, check-added-large-files, check-json, check-toml, check-yaml.
- **Release flow** — `bumpp` handles version bump + commit + tag + push. Running `npm run release` prompts interactively. Then `npm run pub` (which runs `npm publish`, gated by `np` config). This is the only CI-trusted workflow.
- **Changesets** — `.changeset/` directory present; changeset files accumulate between releases.
- **Local dev** — `npm install` pulls peer deps (`@earendil-works/pi-ai`, `@earendil-works/pi-coding-agent`) automatically since they're in `devDependencies`.
- **WorkOS refresh nuances** — Cline's `/api/v1/auth/refresh` accepts `{granttype, refreshToken}` (no underscore in `granttype`). Response: `{data: {accessToken, refreshToken}}`. Access tokens need `workos:` prefix. Each refresh rotates the `refreshToken` — old one is single-use.
- **API key resolution priority** — explicit key arg → `CLINE_API_KEY` env var → `~/.cline/data/settings/providers.json` (static `apiKey` field) → `~/.pi/agent/auth.json`.
- **`CLINE_API_BASE`** env var overrides the API endpoint (default: `https://api.cline.bot`).
- **Catalog verification** — `npm run check:catalog` (requires Bun) compares all static IDs with the first-party `/api/v1/ai/cline/recommended-models` `clinePass` bucket at release time. Any mismatch or failed request returns nonzero. The feed provides no limits, prices, modalities, or account-entitlement evidence; no vendor-ID inference. Runtime always registers `MODELS`.
- **Lint** — `.oxlintrc.json` disables `unicorn/consistent-function-scoping` in test files. Uses `typescript`, `unicorn`, `oxc`, `import`, `jest` plugins.
- **`CONTEXT.md`** — Domain glossary (ClinePass, WorkOS OAuth, provider concepts). Source of truth for ubiquitous language.
