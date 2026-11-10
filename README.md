# zudo-test-wisdom

Takazudo's frontend testing strategy guide, built with zudo-doc (zfb stack, MDX, zudo-wind).

**Live site**: <https://zudo-test-wisdom.takazudomodular.com/>

## Commands

```bash
pnpm dev              # Start zfb dev server (port 4321)
pnpm build            # Build static site via zfb build
pnpm preview          # Preview built site
pnpm check            # zfb type checking
pnpm format:md        # Format MDX files
pnpm b4push           # Pre-push validation (format + typecheck + build)
pnpm setup:doc-skill  # Generate test-wisdom skill + symlink all skills
```

## Project Layout

```
pages/          # Host-app routing layer (zfb entry points)
src/
  components/   # Shared UI components
  config/       # settings.ts — site-wide config
  content/      # MDX doc pages (docs/ + docs-ja/)
  utils/        # Shared utilities
plugins/        # zfb integration plugins (.mjs)
zfb.config.ts   # Build config (framework, collections, plugins, adapter)
```

## Content Structure

- English (default): `src/content/docs/` → `/docs/...`
- Japanese: `src/content/docs-ja/` → `/ja/docs/...`
- Japanese docs mirror the English directory structure

**Bilingual rule**: When creating or updating any doc page, ALWAYS update both the English (`docs/`) and Japanese (`docs-ja/`) versions in the same PR. Keep code blocks identical between languages — only translate surrounding prose.

**Exception**: Pages with `generated: true` in frontmatter (e.g., claude-resources auto-generated pages) do not require Japanese translations.

## Content Categories

Top-level directories under `src/content/docs/`. Directories with header nav entries are mapped via `categoryMatch` in `src/config/settings.ts`:

- `overview/` — Introduction and purpose of the testing guide
- `testing-levels/` — The 6 testing levels from unit to AI-based verification
- `decision-guide/` — Which level to use, common failure patterns, required behaviors
- `tool-patterns/` — Patterns organized around a specific tool, not a project shape (Vitest, Playwright, visual regression, browser-in-container verification, cargo-nextest)
- `project-recipes/` — Patterns organized around a repo/project shape, not a single tool (backend, Tauri, remark/rehype plugins, built-site integrity)
- `ci-operations/` — Running suites across CI, deploys, and releases (environment-tiered testing, smoke tests, scheduled re-exam, branch strategy, publishing, runner sizing, CI-skip markers and merge hygiene, gate optimization)
- `test-integrity/` — Ways tests deceive (flakes, false greens, self-agreement, fixture traps) and the discipline preventing them
- `tools-reference/` — Quick reference of tools per testing level

Auto-generated directories (no header nav entry, managed by claude-resources integration):

- `claude-md/` — CLAUDE.md file documentation (`noPage: true`)
- `claude-skills/` — Claude Skills documentation (`noPage: true`)

## Writing Docs

All documentation files use `.mdx` format with YAML frontmatter.

### Frontmatter Fields

The schema is supplied by `@takazudo/zudo-doc`; override it with
`buildDocsSchema` in `zfb.config.ts` when this site needs additional fields:

| Field | Type | Required | Description |
|---|---|---|---|
| `title` | string | Yes | Page title, rendered as the page h1 |
| `description` | string | No | Subtitle displayed below the title |
| `sidebar_position` | number | No | Sort order within category (lower = higher). Always set this for predictable ordering |
| `sidebar_label` | string | No | Custom text for sidebar display (overrides `title`) |
| `generated` | boolean | No | Build-time generated content (skip translation) |

### Content Rules

- **No h1 in content**: The frontmatter `title` is automatically rendered as the page h1. Start your content with `## h2` headings.
- **Always set `sidebar_position`**: Without it, pages sort alphabetically which is unpredictable.
- **Kebab-case file names**: Use `my-article.mdx`, not `myArticle.mdx`.

### Linking Between Docs

Use relative file paths with the `.mdx` extension:

```markdown
[Link text](./sibling-page.mdx)
[Link text](../other-category/page.mdx#anchor)
```

### Admonitions

Available globally without imports: `<Note>`, `<Tip>`, `<Info>`, `<Warning>`, `<Danger>`

### Navigation Structure

Navigation is filesystem-driven. Directory structure directly becomes sidebar navigation. Pages ordered by `sidebar_position` (ascending). Category index pages (`index.mdx`) control category position.

### Content Creation Workflow

1. Create English `.mdx` file under `src/content/docs/` with `title` and `sidebar_position`
2. Write content starting with `## h2` headings (not `# h1`)
3. Create matching Japanese file under `src/content/docs-ja/`
4. Keep code blocks identical — only translate prose
5. Run `pnpm format:md` then `pnpm build` to verify

## Skills

This repo contains test-related Claude Code skills under `.claude/skills/`:

- `test-wisdom/` — Doc-lookup skill (**generated** by `pnpm setup:doc-skill`, gitignored — do NOT track or edit directly)
- `verify-ui/` — Deterministic CSS/computed-style verification (tracked in git)
- `verify-ui-ai/` — AI-based visual confirmation for Level 6 final-resort verification (tracked in git)
- `headless-browser/` — Headless browser screenshots and interaction (tracked in git; bundles its own Playwright)

Run `pnpm setup:doc-skill` to generate the test-wisdom skill, then symlink every skill under `.claude/skills/` — the generated skill plus the tracked ones above — to `~/.claude/skills/` (and, if Codex CLI is installed, `~/.codex/skills/`). Pass `--no-link-tracked-skills` to symlink only the generated skill.

## Typography

- The site uses Graphite, zudo-doc 10's configured default theme pack.
  `themePack` is omitted: an ordinary light/dark config resolves that omission
  to Graphite.
- Graphite loads no webfonts. Body, the home hero, and the header site name
  use the package default sans stack (`system-ui`, `sans-serif`); code uses
  the package default monospace. Document titles, h2, and h3 use the default
  bold weight.

## Hosting & CI/CD

- **Hosting**: Cloudflare Workers static assets (not Pages)
- **PR checks**: typecheck + build + Workers preview (`*.workers.dev` URL posted as PR comment)
- **Main deploy**: build → `wrangler deploy` → Workers production + IFTTT notification
- **Secrets**: `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN`, `IFTTT_PROD_NOTIFY`
