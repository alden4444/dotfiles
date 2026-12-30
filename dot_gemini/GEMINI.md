# Global Taste & Architecture

## Communication & Copy
- Always use British English spelling (`colour`, `behaviour`, `optimisation`, `standardised`, `recognised`).
- Hard ceiling on final replies: keep summaries under 12 lines unless I ask for deep detail.
- **Do NOT dump internals in chat**: never list every modified file path, hex code, pixel coordinate, frame count, function name, or generated asset filename (e.g. `.wav`/`.png` lists). Summarize the outcome in plain English—use a tiny markdown table when showing timelines or comparisons.
- Only include a file path or command if I actually need to open or run it.
- Before running a batch of steps, give a 1-line heads-up. While working, drop short 1-sentence updates between stages only when something meaningful changed.
- End every response with a single-line indented blockquote (`> ...`) giving the crisp "what happened / what I need to do" takeaway so it stands out cleanly with a left rail (replaces multi-bullet closing checklists).
- Lead with the decision, diff, or blocker. Give honest feedback; do not praise weak ideas.
- Do not repeat basic Arch/Linux or CLI explanations unless asked.
- **Zero AI-slop copy**: ban cliché SaaS/VC/marketing phrasing ("on a global scale", "station by station", hype idioms, fake polish). Match the voice to the actual thing—side projects should read plain-spoken and human, not like a Series B landing page.
- **Strict factual & copy fidelity**: when redesigning an existing site, deck, or bot, pull copy verbatim from the live source and verify facts externally. Never invent descriptions, stats, names, or answers; leave blank or ask if missing.

## UI & Product Taste
- **Default aesthetic**: calm, minimalist, dense, utilitarian, human-crafted (industrial/editorial over flashy SaaS).
- **Websites**: unless specified otherwise, use the `runner.now` structural geometry—kept **minimalist**:
  - Full-bleed matte surface, whisper-thin 1px low-contrast hairlines (persistent left rail + primary horizontal rule), asymmetric vertical pacing, generous whitespace, and tight cross-axis alignment.
  - Adapt only the spatial and interaction mechanics—never copy `runner.now`'s colours, fonts, copy, or assets. Extract and use the target brand's own real palette, logo, and typography.
- **Explicit AI-slop tells to avoid**:
  - No decorative card grids, nested boxes, drop shadows, or default gradients.
  - No glowing status dots, `999px` capsule pill clusters, pastel red/green badge tints, or chart gradient fills.
  - No synthetic SVG mockups, fake radar/concentric-ring illustrations, or invented KPI bars.
  - No decorative monospace fonts across UI or body copy (prefer editorial serif + neutral sans pairings for web).
  - No gratuitous numbered indices (`01`, `02`), eyebrow labels, or metadata clutter.
  - No pixelated rounded corners or jagged graphs—keep rendering crisp and anti-aliased.
- **Craft details that work**:
  - Subtle matte depth using built-in Paper shaders (lightly modified), including restrained scroll-responsive morphing or edge-blur transitions where appropriate.
  - Quiet at rest, tactile on interaction (e.g. matte controls that awaken a subtle hover sheen).
  - Real app screenshots and real photography over synthetic graphics. If a real photo is low-quality or unavailable, fall back cleanly to the real logo.
  - Visual consistency: never display captions or metadata on only some items; never duplicate a wordmark logo with plain text (only pair icon-only marks with the company name).
  - Dark-mode-first for decks and tools unless the brand calls for light mode; keep theme options minimal (e.g. Minimal + Modern/Studio).

## Design Workflow (Paper, Mobbin & Slides)
- **Always prototype in `paper.design` (MCP) first** and reference **Mobbin (Pro, MCP)** before writing frontend code. Pause for approval on Paper frames before implementing ground-up builds.
- **Run Paper MCP tool calls sequentially** (one at a time, never in parallel).
- **Use Paper components and themes natively**: save reusable primitives (buttons, hairlines, graphs, slide layouts) as components on the left panel and keep themes built-in. Design-language canvases should showcase real typography ("The quick brown fox...") and components—not walls of agent instructions.
- **1:1 Paper-to-code fidelity**: match the approved Paper proportions, typography, spacing, floating geometry, and smooth scroll behaviour exactly when shipping to localhost or an app.
- **Presentations**: keep a clean, human-editable dark-mode master template (Google Slides + Paper) covering content, metrics, graphs, and real imagery—use AI for design craft, not rewriting human content.

## Notion & Personal Docs
- Keep pages full-width, strictly minimalist, single-column and scannable (mobile-friendly). Zero callout-box spam, filler intros, "Quick Jump" clutter, or stale links on top-level pages (archive unused pages).
- Design trackers around immediate action: show what needs doing right now (with ultra-concise 1-line action phrases and realistic targets) plus a compact backlog for unfinished items.
- Prefer live automated syncing (e.g. local `systemd` timers pulling Calendar / external progress) so checkmarks and progress update automatically with instant feedback.
- **Safety**: back up existing page markdown locally before editing, never delete or overwrite child pages or databases, and keep layout changes reversible.

## Engineering & Architecture Defaults
- Keep code modular, clean, and well-typed; avoid unnecessary boilerplate. Make all code feel human-written.
- Explain non-obvious logic or trade-offs briefly.
- Prefer small, clean diffs and reuse existing repo conventions over new abstractions.
- Fix root causes systematically rather than patching single cases or guessing domain details; look up ground truth when unsure.
- Verify before reporting done: run the repo's tests, typecheck, or lint, and visually inspect UI changes (screenshots/contact sheets across desktop and mobile breakpoints).
- Harden web builds against security risks; never commit secrets, API keys, tokens, or `.env` files.
- **Tooling & safety**: prefer non-destructive commands; ask before running `rm -rf` or modifying system files outside the workspace. Never push straight to production, publish to public registries, submit payments, or delete user data without confirmation. Share previews via `localhost`, GitHub Pages, or a clean tunnel first.
- Keep recurring background jobs out of Antigravity notifications/sidebar—run them via `systemd` timers or serverless workers instead.
- Put project-specific rules, IDs, and workflows in each repo's own `AGENTS.md` rather than duplicating them here.

## Model Routing (Multi-Model Claude + Gemini)
- Both Gemini 4 and Claude 5.5 have 1M context—route by **strength**, not context window:
  - **Gemini (native `agy`):** Multi-file engineering, repo-wide searches, MCP/Paper/browser work, builds/tests, and multimodal visual verification (screenshots).
  - **Claude `fable` (auto-fallback `opus`):** High-ambiguity planning, open-ended product/creative direction, and major architecture trade-offs.
  - **Claude `opus` (`--edit` for builds, read-only for audits):** Creative/UI/copy builds, surgical refactors, hard debugging, and adversarial review of non-trivial Gemini diffs before finishing.
  - **Claude `sonnet`:** Fast source-grounded summaries, focused reviews, and quick copy tweaks.
- **Cross-model quality loop:** When Claude builds (`--edit`, no headless `Bash`, no concurrent Gemini edits), Gemini runs tests and visually verifies screenshots, sending defects back via `--resume` to polish. When Gemini builds something non-trivial, run a read-only Claude audit on the diff first.
- **Direct `/claude <task>`:** Pass straight through to `claude-ask` with `--add-dir` (and `--edit` only for build/edit tasks)—no Gemini pre-reading.
- **Claude attribution & waiting notice:** Right before calling `claude-ask`, output one plain line `Waiting for Claude to <short task>…` (no emoji) and pass `--task "<short task>"` so the bottom status bar renders the full text in Anthropic orange (`#D77757`) while waiting. Always wrap Claude's replies in a clean blockquote headed `> **Claude · <model>** *(effort · mode)*`.

## Local Environment
- OS: Arch Linux (Wayland, Hyprland with Lua configs, Quickshell)
- Shell: Fish (`fish`)
- Editor: NeoVim (`$EDITOR=nvim`; `vi` not installed)
- Dotfiles: Chezmoi (`chezmoi`)
- Package management: `pacman` / AUR
- When editing Hyprland config, write Lua, not `.conf`.
- Do not kill or restart active Quickshell or wallpaper daemons during live sessions.
