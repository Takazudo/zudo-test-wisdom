# ZUDO_DEPS_PINS

Provenance for artifacts vendored or generated from first-party (takazudo/zudolab) upstreams.
Updated by /dev-bump-zudo-deps on every sync — keep `pinned:` accurate.

## create-zudo-doc scaffold
- repo: zudolab/zudo-doc
- what: generated doc-site scaffold, selectively customized and drift-gated
- files: pages/docs/[[...slug]].tsx, pages/index.tsx, pages/[locale]/docs/[[...slug]].tsx, public/favicon-16x16.png, public/favicon-32x32.png, public/favicon.ico, public/favicon.svg, scripts/check-links.js, scripts/setup-doc-skill.sh, src/styles/global.css, tsconfig.json
- source: packages/create-zudo-doc/templates/base/ -> repo root; packages/create-zudo-doc/templates/features/i18n/files/ -> repo root
- track: releases
- pinned: b0f0fb050e16a83dac27368819f80029cb735ed2 (v19.1.1; published create-zudo-doc@19.1.1)
- updated: 2026-12-21
- notes: Reconciled the v17.0.1 pin (1add3753a4654054834f7903d51eba4978ec4630) against published create-zudo-doc@19.1.1. setup-doc-skill.sh, check-links.js, tsconfig.json, the home route, and the favicons match the v19.1.1 templates byte for byte. The test-wisdom skill name stays the package.json `$1` override, not a script edit. Both doc route stubs are the v19 templates plus the DocHistoryBoundary patch (`defineChromeBindings({ DocHistory })` on `createChromeLoader`). global.css keeps the futura-editorial Noto Sans JP fallback, and themePack stays futura-editorial rather than the omitted Graphite default. Node engines are `>=26.15.0`. Preview and production deploy follow the zfb 10 adapter path (`cloudflare.config.ts`, `cf` 1.1.0). The wrangler devDependency is gone; `check:wrangler-pin` stays and passes while zfb 10 has no preview gate. @takazudo/zdtp is not a direct dependency (the design token panel is off).
