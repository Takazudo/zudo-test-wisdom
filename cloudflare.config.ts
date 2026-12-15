// Local `pnpm preview` for zfb 9. Adapter preview serves the packaged
// Cloudflare Build Output through Workerd and reads this file. It no longer
// runs `wrangler dev`. Production deploys keep wrangler.toml (worker name,
// workers.dev, preview aliases, and the custom domain).
import { bindings, defineConfig } from "cf/config";
import * as entrypoint from "./dist/_worker.js" with { type: "cf-worker" };

export default defineConfig({
  worker: {
    name: "zudo-test-wisdom",
    entrypoint,
    compatibilityDate: "2024-12-01",
    compatibilityFlags: ["nodejs_compat"],
    assets: { notFoundHandling: "404-page", runWorkerFirst: false },
    env: {
      ASSETS: bindings.assets(),
    },
  },
});
