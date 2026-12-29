import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, statSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import test from "node:test";

const guide = readFileSync(new URL("../.claude/skills/verify-ui/SKILL.md", import.meta.url), "utf8");
const example = guide.split("## Step 2:")[1].split("```bash\n")[1].split("```")[0];

function fixture(t) {
  const root = realpathSync(mkdtempSync(join(tmpdir(), "verify-ui guide-")));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const helper = join(root, ".claude/scripts/get-logdir.js");
  const recorder = join(root, "args.cjs");
  // Record arguments only. Even a regression must never write to /verify-ui.
  writeFileSync(recorder, "console.log(JSON.stringify(process.argv.slice(2)))");
  function run(expected = 0) {
    const result = spawnSync("bash", ["-c", example], {
      cwd: root,
      env: { PATH: process.env.PATH, HOME: root, TMPDIR: root, VERIFY_UI_SCRIPT: recorder },
      encoding: "utf8",
      timeout: 5000,
    });
    assert.equal(result.status, expected, result.stderr);
    if (expected) return assert.equal(result.stdout, "");
    const args = JSON.parse(result.stdout);
    assert.deepEqual(args, ["<URL>", "<SELECTOR>", args[2], "<WIDTHS>", "<SCHEMES>"]);
    return args[2];
  }
  function configure(path) {
    mkdirSync(dirname(helper), { recursive: true });
    writeFileSync(helper, "console.log(" + JSON.stringify(path) + ")");
  }
  return { root, helper, configure, run };
}

test("missing helper uses a distinct private directory on each run", (t) => {
  const { root, run } = fixture(t);
  const a = run(), b = run();
  assert.notEqual(a, b);
  for (const dir of [a, b]) {
    assert.equal(dirname(dir), root);
    assert.equal(statSync(dir).mode & 0o777, 0o700);
  }
});

test("canonicalizes configured paths with spaces and allows a new leaf", (t) => {
  const { root, configure, run } = fixture(t);
  const logs = join(root, "my logs");
  const alias = join(root, "alias");
  mkdirSync(logs);
  symlinkSync(logs, alias);
  configure(alias + "/./");
  assert.equal(run(), join(logs, "verify-ui"));
  configure(join(alias, "new logs"));
  assert.equal(run(), join(logs, "new logs/verify-ui"));
  symlinkSync("/", join(logs, "verify-ui"));
  configure(logs);
  run(1);
});

test("rejects equivalent roots, bad paths and helper failures before invocation", (t) => {
  const { root, helper, configure, run } = fixture(t);
  const alias = join(root, "root-link");
  symlinkSync("/", alias);
  for (const path of ["/", "//", "/.", "/tmp/..", "/tmp/../.", alias, "", "relative", "/first\n/second", "/first\rsecond"]) {
    configure(path);
    run(1);
  }
  writeFileSync(helper, "process.exit(37)");
  run(37);
  rmSync(helper);
  symlinkSync(join(root, "missing"), helper);
  run(1);
});
