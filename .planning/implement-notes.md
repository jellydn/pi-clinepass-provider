# Implementation notes

Append-only log for AI agents and contributors. Record blockers, issues, findings, and learnings discovered during implementation.

**Rule:** all AI tools working in this repo must append here — see `AGENTS.md` → _Implementation notes (all AI tools)_.

## Entry template

```markdown
### YYYY-MM-DD — short title

- **Context:** what you were doing
- **Type:** blocker | issue | finding | learning
- **Detail:** what happened and why it matters
- **Follow-up:** optional next step, PR, or issue link
```

## Entries

_(append below — newest at bottom)_

### 2026-07-07 — implement-notes rule added

- **Context:** drafting AGENTS.md rule for cross-tool implementation logging
- **Type:** learning
- **Detail:** repo already had `.planning/codebase/` for static codebase maps; `.planning/implement-notes.md` is the session-scoped append log distinct from CONCERNS.md (tracked gaps) and ADRs (decisions)
- **Follow-up:** agents append here during work; link PRs/issues in follow-up lines when resolved

### 2026-07-15 — consolidate implement-notes under .planning

- **Context:** PR #25 review (Gemini Code Assist)
- **Type:** learning
- **Detail:** moved log from `.plans/` to `.planning/implement-notes.md` to avoid root dirs `.plans` vs `.planning`
- **Follow-up:** addressed in commit for PR #25

### 2026-07-19 — add Kimi K3 static catalog entry

- **Context:** adding `cline-pass/kimi-k3` to static model catalog in `src/models.ts`
- **Type:** learning
- **Detail:** local env lacked project deps initially (`vitest` missing); running `npm install` was required before tests could execute.
- **Follow-up:** run `npm test` after `npm install` in fresh environments.

### 2026-07-19 — Kimi K3 reasoning-level review finding

- **Context:** reviewing the Kimi K3 catalog entry before a public PR
- **Type:** issue
- **Detail:** Kimi documents K3 as always-on reasoning with only `reasoning_effort: "max"`; mapping pi `off` to `"none"` can send an unsupported provider value.
- **Follow-up:** set `off` to `null` and added an explicit K3 thinking-map unit test. The contributor manually confirmed a successful ClinePass completion with `cline-pass/kimi-k3` and pi `--thinking high` (`reasoning_effort: "max"`).

### 2026-07-19 — PR review reply API payload

- **Context:** replying to inline GitHub review comments on PR #43
- **Type:** learning
- **Detail:** GitHub's review-comment REST endpoint requires `in_reply_to` as a JSON number; `gh api -f` serializes it as a string and is rejected.
- **Follow-up:** use `gh api --input` with a JSON payload for inline replies.

### 2026-08-10 — qwen3.8-max cannot disable thinking via reasoning_effort

- **Context:** pre-PR review of the `cline-pass/qwen3.8-max` catalog entry
- **Type:** issue
- **Detail:** `off: "none"` is a no-op. Intercepting the wire (point `CLINE_API_BASE` at a local HTTP server) shows pi sends `reasoning_effort: "none"` for `--thinking off`, but qwen3.8-max's enum is only `low`/`medium`/`xhigh` (default `xhigh`) and thinking is disabled solely via `enable_thinking: false`. pi's default `openai` thinkingFormat never sends that field, so the value is ignored and the model keeps thinking while the UI reports "off". Setting `compat.thinkingFormat: "qwen"` does send `enable_thinking`, but that branch in `openai-completions.js` is an exclusive `else if` that then omits `reasoning_effort` entirely, losing all tier control.
- **Follow-up:** set `off: null` so the level is not offered, matching the Kimi K3 precedent. Confirmed by test: `getSupportedThinkingLevels` drops null levels, leaving `low`/`medium`/`xhigh`.

### 2026-08-10 — same reasoning_effort no-op likely affects qwen3.7 entries

- **Context:** follow-on from the qwen3.8-max finding above
- **Type:** issue
- **Detail:** `cline-pass/qwen3.7-max` and `cline-pass/qwen3.7-plus` both declare `off: "none"`. A manual check against the live API showed qwen3.7 still thinks with thinking set to off, i.e. the same out-of-enum `reasoning_effort` behaviour.
- **Follow-up:** left unchanged deliberately — out of scope for the Qwen3.8 Max PR. Worth a separate fix setting `off: null` on both entries after confirming against the provider docs.

### 2026-08-21 — synchronized pi dependency upgrades conflict in the lockfile

- **Context:** merging Renovate PRs #49 and #50
- **Type:** learning
- **Detail:** the independent pi-ai and pi-coding-agent upgrades both rewrite the same package manifest and lockfile sections, so the second PR conflicts after the first lands.
- **Follow-up:** combined both `^0.84.0` constraints on #50, regenerated the lockfile from current `main`, and reran the full quality matrix.

### 2026-08-21 — oxfmt 0.64 expands repository-wide formatting changes

- **Context:** reviewing Renovate PR #51 with the full `prek` file scope
- **Type:** issue
- **Detail:** `npm run format:check` passed because it covers only `src/` and `tests/`, while oxfmt 0.64 rejected four tracked JSON/Markdown files included by `prek.toml`.
- **Follow-up:** formatted the affected tracked files with oxfmt 0.64 and verified the full `prek` file scope.

### 2026-08-21 — config-store extraction conflict after WorkOS hardening

- **Context:** updating PR #14 to current `main`
- **Type:** learning
- **Detail:** current WorkOS credential collection no longer uses `walkClineProviderSettings`, but it still shares `walkAuthPaths` and `AuthKeyOptions`; the old extraction branch conflicted only at that import boundary.
- **Follow-up:** import the remaining shared APIs directly from `config-store.ts` and preserve the current WorkOS candidate-selection behavior.

### 2026-08-21 — Qwen3.8 Max PR review gaps

- **Context:** reviewing PR #55 before merge
- **Type:** issue
- **Detail:** the landing page implied an unsupported `high` reasoning level, architecture docs retained a stale line count, and the model-specific test did not pin catalog metadata.
- **Follow-up:** listed the supported levels explicitly, removed the volatile line count, and added exact pricing and token-limit assertions.

### 2026-09-18 — Sep 2026 catalog refresh verified against recommended-models endpoint

- **Context:** implementing issue #79 (add MuseSpark 1.3 Contributor + DeepSeek v4.1-flash, remove deprecated models) before the 2026-09-21 cutoff
- **Type:** finding
- **Detail:** `/api/v1/models` returns no `cline-pass/` entries (445 upstream models only), but `/api/v1/ai/cline/recommended-models` exposes a `clinePass` array with exact slugs — including `cline-pass/muse-spark-1.3-contributor`, `cline-pass/deepseek-v4.1-flash`, and `cline-pass/glm-5.3-flash`. The deprecated IDs were still listed pre-cutoff. Cline's docs page had not yet been updated.
- **Follow-up:** slugs verified before merging, per the issue's acceptance criteria. GLM-5.3-Flash was out of the issue's scope but added on request; worth confirming it stays in the catalog after the cutoff.

### 2026-09-18 — Muse Spark contributor tier excludes upstream max effort

- **Context:** deriving the `thinkingLevelMap` for `cline-pass/muse-spark-1.3-contributor` from Meta Model API docs
- **Type:** learning
- **Detail:** Muse Spark always reasons (`reasoning_effort: "none"` → HTTP 400, so `off: null`), and Meta's enum is minimal/low/medium/high/xhigh — but `"max"` is standard-tier `muse-spark-1.3` only and explicitly unavailable on Contributor models. pi's `xhigh` therefore maps to `"xhigh"`, not `"max"`, unlike GLM-5.3/Kimi K3.
- **Follow-up:** pinned by the unit test "Muse Spark 1.3 Contributor maps pi levels 1:1".

### 2026-09-18 — DeepSeek V4.1 Flash reference pricing not yet published

- **Context:** populating cost metadata for the new DeepSeek entry
- **Type:** issue
- **Detail:** Cline's docs still show the old catalog with V4 Flash pricing only. Third-party trackers diverge ($0.22/$0.66 Fireworks, $0.30/$1.20 Requesty, $0.15/$0.60 off-peak direct), so no authoritative ClinePass rate exists yet.
- **Follow-up:** entry carries the deprecated V4 Flash rates as a placeholder with a code comment; remote model discovery overrides cost automatically once the API exposes V4.1 pricing. Revisit after 2026-09-21.

### 2026-09-18 — PR #80 review: catalog and documentation gaps

- **Context:** reviewing issue #79 and PR #80 against live Cline and upstream documentation
- **Type:** issue
- **Detail:** Cline's recommended-models endpoint confirms all 12 proposed IDs; `/api/v1/models` still exposes upstream IDs without ClinePass metadata. Meta's pricing page lists Contributor cached input at $0.002/M, not zero, and its model docs distinguish hosted Muse Spark from open-weight Muse Glimmer. README/site omit the Contributor training-data caveat and DeepSeek placeholder-price warning. README retains an obsolete catalog image and incorrectly groups GLM-5.2 with Kimi replacements. Remote discovery can reintroduce retired IDs; DeepSeek metadata and the new models' discovery maps need regression coverage.
- **Follow-up:** fix the confirmed gaps without adding aliases or changing the discovery endpoint. Keep input text-only until ClinePass multimodal support is verified. Live completion checks need `CLINE_API_KEY`, which is not configured in this orb. Sources: https://dev.meta.ai/docs/models and https://dev.meta.ai/docs/pricing-rate-limits.

### 2026-09-18 — fresh ClinePass pricing check during PR #80 review

- **Context:** user requested a fresh read of https://docs.cline.bot/getting-started/clinepass
- **Type:** finding
- **Detail:** the page still lists the old catalog and omits all three additions, but now lists DeepSeek peak/off-peak rates. The inherited V4 Flash $0.14/$0.28/$0.0028 rates are stale. DeepSeek's official pricing page identifies Flash as V4.1 and lists peak $0.30/$1.20/$0.006, with off-peak at half those rates. The ClinePass page promises 2–5x usage, not rate limits. OpenRouter's public model API confirms Muse Contributor's 943,718 output limit; this was not found in Meta's own model page.
- **Follow-up:** replace the inherited DeepSeek Flash estimate with upstream peak pricing and explicit ClinePass/peak caveats. Leave the pre-existing V4 Pro pricing drift outside this catalog refresh and flag it for follow-up. Preserve the minor changeset for the upstream catalog refresh, with an explicit saved-selection migration warning. No release or merge performed.

### 2026-09-20 — PR #80 release verification endpoint

- **Context:** addressing CodeRabbit's published review before merging PR #80
- **Type:** issue
- **Detail:** the release checklist still directed model-ID checks to `/models`, despite the earlier finding that the model list exposes upstream IDs. The PR description also retained the superseded DeepSeek V4 Flash pricing explanation.
- **Follow-up:** use the recommended-models endpoint's `clinePass` slugs in the checklist and update the PR description to state the current upstream peak estimates and exact-ID discovery requirement.

### 2026-09-20 — full catalog verification permits only explained differences

- **Context:** CodeRabbit's follow-up requested full-set verification instead of a spot-check
- **Type:** finding
- **Detail:** all 12 static IDs occur in the live recommended-models response. Its four additional IDs are exactly the intentionally retired models. Strict set equality would therefore reject the intended pre-cutoff catalog; remote discovery also deliberately supports future IDs outside the static catalog.
- **Follow-up:** require checking every static ID and documenting every remote-only ID. Missing static IDs and unexplained differences fail release verification.

### 2026-09-20 — pi 0.86.0 range bump is not a custom-stream migration

- **Context:** splitting `bun outdated` / npm latest into in-range patches vs an intentional pi `^0.86.0` bump
- **Type:** finding
- **Detail:** caret on `0.84.x` / `0.85.x` cannot resolve `0.86.0`. The 0.86.0 breaking change (stream inputs `Context` → `TranscriptContext`, `getCurrentSystemPrompt()` / `getCurrentTools()`) applies to custom `streamSimple` providers. This extension still uses `api: "openai-completions"`, which remains a `KnownApi`. `pi.on("message_end", …)` still exists; `on()` now returns an unsubscribe function (additive). `refreshToken` is typed as `(credentials, signal: AbortSignal)` — our implementation omits `signal` and still type-checks because extra parameters are ignorable; WorkOS refresh already uses a 15s `AbortSignal.timeout`. E2E CLI flags `--no-extensions`, `-e`, `--model`, `--no-tools`, `-p` are unchanged in pi 0.86.0. Local `npm install --no-save` of `0.80.2` still passes `typecheck` + unit tests. oxfmt `0.68.0` did not reformat `src/` or `tests/`.
- **Follow-up:** optionally thread pi's abort signal into `refreshWorkosToken` so cancelled refreshes stop before the 15s timeout. Do not add a `bun.lock` alongside `package-lock.json`.

### 2026-09-30 — enable image input for multimodal ClinePass models

- **Context:** implementing image-input support in `src/models.ts` after users reported pasted images being dropped
- **Type:** finding
- **Detail:** all 12 static models were hard-declared `input: ["text"]`, so pi-ai's `downgradeUnsupportedImages` (transform-messages.js) silently stripped any attached image and substituted "(image omitted: model does not support images)" before the request ever reached Cline. Research (OpenRouter `architecture.input_modalities`, corroborated by vendor docs) shows the ClinePass catalog is mixed-modality: 9 models are image-capable (kimi-k3, glm-5.3-flash, mimo-v2.5, mimo-v2.5-pro, minimax-m3, muse-spark-1.3-contributor, qwen3.8-max, qwen3.7-plus, deepseek-v4.1-flash) and 3 are text-only (glm-5.3, deepseek-v4-pro, qwen3.7-max). MiMo-V2.5-Pro's OpenRouter metadata is disputed/wrong — Xiaomi's official docs mark it native omni-modal (models.dev issue #1993), so the vendor is trusted. Cline's own client derives cline-pass capabilities from OpenRouter metadata via `modalities.input.includes("image")`, and Cline's API docs state image-capable models accept base64 image content in `messages`, so the gateway accepts `image_url` content for these models.
- **Follow-up:** this change adds `ModelInput` ("text" | "image" modality list), flips the 9 multimodal static entries to `["text", "image"]`, and derives `input` in `parseRemoteModel` from the remote entry's `architecture.input_modalities` (array-of-strings containing "image" → text+image; otherwise static fallback's input; otherwise text-only). A pending changeset marks it as a minor bump. Worth a live multimodal smoke test with `CLINE_API_KEY` once available.
- **Correction (2026-10-07):** the MiMo-V2.5-Pro claim above is incorrect. models.dev PR #1993 was closed unmerged after its author confirmed Pro is text-only; the multimodal sources describe vanilla V2.5. Restore Pro to text-only: eight static models accept images and four accept text only. Upstream metadata does not establish live ClinePass image support.

### 2026-09-30 — upstream push access requires a fork

- **Context:** publishing the multimodal image-input work from a local clone whose `origin` points at `jellydn/pi-clinepass-provider`
- **Type:** learning
- **Detail:** the GitHub CLI here is authenticated as `Leos0508`, which has only `pull` permission on the upstream repo (API `permissions: {admin:false, maintain:false, push:false, triage:false}`), so `git push origin <branch>` fails regardless of branch. Contributions must go through a fork: `gh repo fork jellydn/pi-clinepass-provider --remote=false`, then push to a separately named remote (this session used `fork`) and open the PR with explicit `--repo`/`--head` flags. Keeping `origin` pointed upstream means `git fetch` still tracks the real default branch. The upstream remote also has ~14 stale `renovate/*` and `coderabbitai/*` branches; `git branch -a` is noisy.
- **Follow-up:** PR #84 (`feat/multimodal-image-input`) opened as a draft from `Leos0508/pi-clinepass-provider`. CONTRIBUTING.md asks for draft PRs and explicit staging rather than `git add -A`.

### 2026-10-07 — PR #84 needs a real image smoke test

- **Context:** fixing the multimodal PR review before a conditional merge
- **Type:** blocker
- **Detail:** the existing E2E script sends text only. Add a known shape-count PNG and attach it through pi to all eight image-capable IDs; require a successful exit, the correct visual counts, and no image-omission placeholder. The contributor reports local image tests but their reply still contains evidence placeholders. This orb has no `CLINE_API_KEY`; repository Actions secrets cannot be inspected with the current integration (HTTP 403).
- **Follow-up:** run the expanded E2E suite with an authorized key and record the pi version, exact model IDs, and sanitized results before declaring the live gateway path verified. Do not merge solely on unit-test or mocked results.

### 2026-10-07 — align pi devDependencies to 1.0.4

- **Context:** `npm outdated` (deps installed) reported `@earendil-works/pi-ai` current `0.86.0`, wanted `0.86.1`, latest `1.0.4`. `bun outdated` is not the merge source; CI uses `npm ci` and `package-lock.json`. Without `node_modules`, `npm outdated` returns `{}`.
- **Type:** finding
- **Detail:** `^0.86.0` allows only `0.86.1` (caret on `0.x` stops before `0.87.0`). `0.87.x` and `0.99.x` exist before `1.0.4`. Published `OAuthCredentials` is unchanged from `0.80.2` through `1.0.4`: `{ refresh, access, expires, [key: string]: unknown }`. `OAuthLoginCallbacks` matches between `0.86.0` and `1.0.4`. `pi.registerProvider(name, { api: "openai-completions", oauth, models })` is still a valid overload. Since `pi-coding-agent@0.86.0`, `oauth.refreshToken` is typed `(credentials, signal: AbortSignal) => Promise<OAuthCredentials>`. Our `refreshToken(credentials)` stays assignable. `refreshWorkosToken` still aborts only via its own `AbortSignal.timeout` and does not observe pi's signal. That gap already existed on the `^0.86.0` range; `1.0.4` did not add it. Bumping both devDependencies to `^1.0.4` hoists one `pi-ai@1.0.4` and drops the nested copy. `npm run typecheck && npm test` passed on `1.0.4` and, after `npm install --no-save` of both packages at `0.80.2`, on the CI minimum (178 tests each). Peer ranges stay `*`.
- **Follow-up:** thread pi's `AbortSignal` into the WorkOS refresh fetch if cancellation during refresh becomes a real failure. `npm outdated` is empty after the bump.
- **Follow-up (2026-10-07):** `npm run release:minor` (`bumpp --commit --push --tag minor`) opened the version prompt and did not bump. bumpp 12's `--tag` takes an optional name, so `minor` is not the release type. Use `--release minor`. Scripts updated before the 1.6.0 tag.

### 2026-11-02 — ClinePass curated-price drift and orb setup

- **Context:** reviewing static reference prices and preparing fresh Amp orbs.
- **Type:** finding
- **Detail:** the live ClinePass pricing table lists DeepSeek V4 Pro peak rates of $1.32 input, $3.96 output, and $0.044 cached read per million tokens (off-peak rates are half); Qwen3.8 Max cached read is $0.17. The static catalog had stale values. The repository has no system-service or toolchain setup requirements beyond Node >=22 and the committed npm lockfile.
- **Follow-up:** pin the documented peak/default rates in the static catalog and unit tests; use `.agents/setup` to restore dependencies with `npm ci` in fresh orbs.

### 2026-11-02 — PR #100 MiMo migration review

- **Context:** addressing CodeRabbit and Copilot feedback on the November catalog refresh.
- **Type:** finding
- **Detail:** both text and image smoke tests still select retired `cline-pass/mimo-v2.5`. Xiaomi documents a 1M context for V2.6 Flash, corroborated by Models.dev's ClinePass entry (`limit.context: 1048576`). Cline's public recommended-models endpoint confirms the new IDs but omits limits; `/api/v1/models` also omits limits. Keep Pro unchanged pending direct ClinePass confirmation. Sources: https://mimo.mi.com/docs/en-US/quick-start/model and https://models.dev/api.json.
- **Follow-up:** migrate both smoke selections, pin Flash's context in a unit test, and add the missing minor changeset. Live E2E verification is blocked in this orb because `CLINE_API_KEY` and a global `pi` command are absent. Exact agent model identity is not exposed in this thread; disclose that limitation rather than guess.
- **Verification:** all 180 unit tests pass; typecheck, oxlint, oxfmt, and `bash -n tests/e2e/smoke.sh` pass. Biome correctness lint completes with three warnings on unchanged `.js` imports, which follow the repository's TypeScript convention. No import changes made.

### 2026-11-02 — explicit static registration approved for issue #101

- **Context:** follow-up investigation and implementation, separate from PR #100.
- **Type:** finding
- **Detail:** the public `/api/v1/models` response has 435 vendor IDs and no pass IDs. Cline's SDK and VS Code client use `/api/v1/ai/cline/recommended-models`; its `clinePass` bucket lists 15 current pass IDs but provides no limits, prices, modalities, or reasoning maps. Null metadata already preserves known values in the old parser; admitting unknown IDs with invented defaults is the risk. Explicit static registration with release-time feed verification was approved; no vendor-ID inference or automatic additions/removals.
- **Follow-up:** this checkout predates PR #100, so live release verification must report its missing additions and obsolete MiMo IDs until that separate catalog update is included. No API key is configured here; authenticated gateway behavior remains unverified.
- **Verification:** registration regression tests failed against the old remote-replacement behavior. After the change, 164 tests and typecheck pass, including minimum pi 0.80.2 on Node 22. The release checker was exercised over local HTTP with matching IDs, differences, empty/invalid JSON, HTTP 503, and a real five-second abort; it sends no bearer credentials and respects the configured API base. Live verification reports exactly two missing MiMo V2.5 IDs and five remote-only additions owned by PR #100, rather than hiding the mismatch. A stalled-network probe registered the complete curated catalog with zero requests. Scratch validation code was removed.
- **Follow-up (draft PR preparation):** PR #100 and six maintenance commits merged after the initial investigation. Rebased this separate follow-up onto current main, preserving the merged catalog and its regression tests. Removed the obsolete retired-ID discovery filter, including #100's MiMo additions, because no runtime remote catalog remains. Rerun the live lineup check against all 15 current models before opening the draft.
- **Verification after rebase:** all 166 unit tests and typecheck pass with lockfile pi on Node 22 and Node 24, and minimum pi 0.80.2 on Node 22. Restored lockfile dependencies afterward. Oxlint, oxfmt, and diff whitespace checks pass. Biome reports no errors and 20 non-null-assertion warnings in test files. The live pass-feed check exits 0 with no missing or unexpected IDs across all 15 current models. PR #100 remains an ancestor, not part of this follow-up's diff. The latest approval permits local commits only; no push, draft PR creation, merge, or release was performed. Authenticated chat/image/reasoning E2E remains blocked by the absent API key.

### 2026-11-02 — PR #103 review coverage corrections

- **Context:** addressing CodeRabbit and Copilot review findings after publication.
- **Type:** finding
- **Detail:** metadata assertions alone permit a needless startup fetch followed by static registration. Added an explicit no-fetch assertion across the existing registration scenarios. The image smoke loop covers eight of twelve configured image-capable models, not all twelve; README now names the four untested routes instead of overstating coverage. No runtime behavior or smoke-test scope changed.
- **Verification:** all 166 tests, typecheck, oxlint, oxfmt, and diff whitespace checks pass. Biome reports no errors and eight existing non-null-assertion warnings in the changed test file. Live E2E was not run; no API key is available.

### 2026-11-02 — open-PR review and release prerequisites

- **Context:** owner authorized review of all open PRs, applicable fixes, safe merges, and the next release.
- **Type:** blocker
- **Detail:** GitHub lists only PR #103 and no drafts. Independent conventions and intent reviews found no actionable issues; structural review found no blocking abstractions or complexity. The two published bot findings are addressed. Current main's separate price fixes and orb scripts were merged into the PR branch without conflicts. This orb has no Cline API key for the release checklist's live E2E gate, and `npm whoami` returns ENEEDAUTH; no npm publishing workflow is configured. The GitHub integration cannot list Actions secrets. No visual-pr tool, CLI, or gh extension is installed, and exact underlying agent model identity is not exposed; do not fabricate either visual evidence or a model name.
- **Follow-up:** finish verification and merge only the release-ready PR. Before tagging or publishing, obtain secure npm authentication and live E2E credentials or an explicit maintainer decision about that gate. npm currently serves 1.6.0; the pending November catalog changeset requests the next minor version, 1.7.0.
- **Review completion:** PR #103 squash-merged as 63800ff after green exact-head CI; post-merge main CI also passed. No open PRs or drafts remain. The integrated tree passes all 167 tests, typecheck, oxlint, oxfmt, shell syntax, package dry-run, and the complete 15-ID live lineup check. Published a text review summary with the visual-pr tooling limitation and truthful model-identity disclosure.
- **Release waiver and blocker:** the owner explicitly waived live authenticated E2E for this release. Chat completions, image understanding (including the four image routes outside the smoke loop), reasoning behavior, and live login/refresh remain unverified; unit tests and lineup matching do not establish those behaviors. NPM_TOKEN was collected and then replaced through secure input; after refreshing the orb environment, both npm authentication and a direct registry authentication check return HTTP 401. No token values were logged. Do not tag or publish until valid package-publishing access is established. No version bump, release tag, GitHub release, or npm publication has been performed; npm still serves 1.6.0.
- **Authentication resolved:** the owner completed browser-assisted `npm login` in the shared Terminal. `npm whoami` now identifies jellydn and `npm access list packages` confirms read-write access to this package. Use that session, not the rejected project token; do not expose or copy the credential.
- **New dependency PRs:** #104 and #105 appeared during the final open-PR check and have identical lockfile trees. Independent conventions/intent reviews and structural review found no blockers. Both upgrade the coupled pi family to 1.5.0; this extension does not use the removed TypeBox exports. Fresh install, all 167 tests, typecheck, lint, formatting, real pi model listing of all 15 entries, and compatibility CI passed. Merged #104 as 107ae4c; #105 is redundant and was not forced into a duplicate merge. Post-merge main CI passed. The 1.7.0 changelog records the owner-approved live E2E waiver and specific unverified coverage.

### 2026-12-28 — add DeepSeek V4.1 Flash 1214 snapshot

- **Context:** pi model list missed `cline-pass/deepseek-v4.1-flash-1214` while the live `recommended-models` feed lists it
- **Type:** finding
- **Detail:** the static catalog held only `cline-pass/deepseek-v4.1-flash` and `cline-pass/deepseek-v4.1-flash-1017`. The live `/api/v1/ai/cline/recommended-models` `clinePass` bucket lists `cline-pass/deepseek-v4.1-flash-1214` with no pricing metadata. Registration is explicit, so remote entries cannot add the ID. The 1214 entry mirrors 1017 limits, thinking map, and upstream peak rates.
- **Follow-up:** verify live route and image handling with `CLINE_API_KEY` before release. Re-check `npm run check:catalog`; `-1017` may stay listed upstream.
- **Live check (2026-12-28):** `pi --no-extensions -e . --model clinepass/cline-pass/deepseek-v4.1-flash-1214 --no-tools -p ...` exits 0. Streaming response `model` is `vmc/cw-deepseek-v41-flash-1214`, so the ID routes live. The unsuffixed ID returns `vmc/cw-deepseek-v41-flash-fallbacks`, not `1214`. `npm run test:e2e` exits 1: smoke list lacks `1214`, two existing IDs return 404, one returns 403, and the auth probe returns HTTP 500. Image check for `1214` remains unrun.

### 2026-12-28 — 1.8.0 release preparation

- **Context:** releasing #124 (DeepSeek V4.1 Flash 1214) as a minor version, per the minor changeset
- **Type:** blocker
- **Detail:** `npm run check:catalog` reports seven curated IDs that the live `clinePass` feed no longer lists (muse-spark-1.3-contributor, deepseek-v4.1-flash, mimo-v2.6-flash, mimo-v2.6-pro, minimax-m3, qwen3.7-max, qwen3.7-plus) and no unexpected IDs. They are kept; a feed omission is not proof of retirement. No `CLINE_API_KEY` was available, so live E2E was not run by the maintainer. `npm whoami` returns 401 on the release machine, so tagging and publishing wait for `npm login`.
- **Follow-up:** decide on the seven feed omissions in a separate reviewed change.
- **Resolved:** the owner ran `npm login`, waived live E2E for 1.8.0, and approved keeping the seven feed-omitted IDs.

### 2026-12-28 — review seven feed-omitted IDs (#126)

- **Context:** `npm run check:catalog` listed seven curated IDs that the `clinePass` feed omits; decide keep, retire, or replace with evidence.
- **Type:** finding
- **Detail:** live streaming requests with `CLINE_API_KEY` (two runs, 30 s apart): `mimo-v2.6-flash`, `mimo-v2.6-pro`, `minimax-m3` return HTTP 404 `model not found`; `qwen3.7-max`, `qwen3.7-plus` fail with `provider does not support this model: invalid`; `muse-spark-1.3-contributor` fails with OpenRouter `meta/muse-spark-1.3-contributor is not a valid model ID`. `deepseek-v4.1-flash` answers through `vmc/cw-deepseek-v41-flash-fallbacks`. Cline v4.1.27 / CLI 3.0.75 / SDK 0.2.1 (2026-11-21) say "ClinePass drops DeepSeek V4.1 Flash, Mimo V2.6 Flash, Mimo V2.6 Pro, MiniMax M3, Qwen3.7 Plus and Qwen3.7 Max"; SDK 0.2.3 drops Muse Spark 1.3 Contributor. docs.cline.bot/getting-started/clinepass still lists all fifteen (stale). Retired the six dead IDs without aliases; kept `deepseek-v4.1-flash` because it routes, so `check:catalog` still reports it as missing.
- **Finding:** the gateway answers every non-streaming chat request with HTTP 500 `empty response content`, even for valid keys and with `X-Response-Format: openai` (that request hung). The smoke auth probe now streams; a valid key gets 200, an invalid key 401. MiniMax M3.1 Flash once returned empty text in the smoke run, then answered on two reruns (flaky).
- **Finding:** Cline docs say Cline joins Replit; ClinePass works until January 15, 2027.
- **Issue:** `tests/unit/auth.test.ts` reads the real `CLINE_API_KEY`; 14 tests fail when the key is set. Run `env -u CLINE_API_KEY npm test`. `site/index.html` is stale (MiMo V2.5, 12 models, text-only). Both left for separate changes: #127 (auth tests) and #128 (site).
- **Verification:** 165 unit tests (without the env key), typecheck, lint, format pass. `npm run test:e2e` passes 16/16 with pi 1.5.0, including image counts on all eight image-capable models.
- **Follow-up:** the owner chose to retire `deepseek-v4.1-flash` too, with `deepseek-v4.1-flash-1214` as the replacement. The catalog now holds nine IDs and `check:catalog` matches the feed exactly.
- **Follow-up (#127):** `auth.test.ts` now stubs `CLINE_API_KEY` to undefined before each test and restores env after. With a real key set, all 165 tests pass; without the stub, the same run fails 14.

### 2026-12-28 — 1.9.0 release

- **Context:** owner approved merging #129 and releasing 1.9.0 (minor, per the #129 changeset).
- **Type:** blocker
- **Detail:** pre-release checks pass on main at `aaa98f5` (165 tests, typecheck, lint, format, exact `check:catalog` match, green CI); live E2E passed 15/15 on the #129 branch. `npm whoami` returns ENEEDAUTH in this orb, so `npm run pub` waited for the owner's `npm login`. `prek` is not installed here. #130 (#127 test fix) is test-only and not part of 1.9.0.
- **Resolved:** the owner ran `npm login`. `npm publish` then needed a one-time browser approval (EOTP); the owner approved it from the shared Terminal. npm serves 1.9.0 as `latest`.
