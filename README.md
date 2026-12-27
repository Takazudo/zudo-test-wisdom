# zudo-test-wisdom

Takazudo's frontend testing strategy guide for AI coding agents and the developers who review their work, in English and Japanese. Built with [zudo-doc](https://github.com/zudolab/zudo-doc).

**Live site**: <https://zudo-test-wisdom.takazudomodular.com/>

## Use It From an Agent

```bash
pnpm setup:doc-skill
```

This links the skills of this repository into `~/.claude/skills/`: `test-wisdom` looks things up in the guide, `verify-ui`, `verify-ui-ai` and `headless-browser` check a page in a browser. See [the skill page](https://zudo-test-wisdom.takazudomodular.com/docs/overview/test-wisdom-skill/).

## Work on It

```bash
pnpm install
pnpm dev        # http://localhost:4321
pnpm b4push     # every check that runs before a push
```

The pages are in `src/content/docs/` (English) and `src/content/docs-ja/` (Japanese), and both change in the same pull request. [CLAUDE.md](./CLAUDE.md) has the rules for writing, the structure of the repository, and what belongs in the guide.

A merge to `main` deploys to Cloudflare Workers.
