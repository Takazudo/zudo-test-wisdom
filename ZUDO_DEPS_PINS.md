# ZUDO_DEPS_PINS

Provenance for artifacts vendored or generated from first-party (takazudo/zudolab) upstreams.
Updated by /dev-bump-zudo-deps on every sync — keep `pinned:` accurate.

## create-zudo-doc scaffold
- repo: zudolab/zudo-doc
- what: generated doc-site scaffold, selectively customized and drift-gated
- files: pages/docs/[[...slug]].tsx, pages/index.tsx, pages/[locale]/docs/[[...slug]].tsx, public/favicon-16x16.png, public/favicon-32x32.png, public/favicon.ico, public/favicon.svg, scripts/check-links.js, scripts/setup-doc-skill.sh, src/styles/global.css, tsconfig.json
- source: packages/create-zudo-doc/templates/base/ -> repo root; packages/create-zudo-doc/templates/features/i18n/files/ -> repo root
- track: releases
- pinned: 70c574747e498c47f35fa9051ab36b0a69ac808d (v10.0.0; published create-zudo-doc@10.0.0)
- updated: 2026-11-10
- notes: Reconciled the v7.0.0 pin (82049856397927077c5288465db34e44d0939260) against published create-zudo-doc@10.0.0. The only template path that changed under source: was scripts/setup-doc-skill.sh (worktree porcelain, locale presence, AUTHORING placement); it was copied verbatim. The test-wisdom skill name stays the package.json `$1` override, not a script edit. global.css matches the v10 scaffold again — the Futura Noto Sans JP override was removed with the Graphite switch and dropped from .template-drift-allowlist. DocHistoryBoundary patches in both doc route stubs are still the only intentional divergences; they re-apply cleanly onto the unchanged v10 route templates. tsconfig, home route, check-links.js, and favicons were unchanged upstream and remain byte-identical. Theme pack is omitted so a light/dark config resolves to Graphite. Wrangler stays 4.85.0 (zfb 6.0.1's tested baseline; this repo's check:wrangler-pin is exact). ZDTP and workers-types are not direct deps here.
