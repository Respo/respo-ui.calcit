// Stage 2 Compiler/AST Design Guardrail Linter for respo-ui.calcit.
// Parses a Calcit snapshot via `calcit cirru parse-edn --file <path>` and enforces
// 4 deterministic design/guardrail rules, plus an in-memory --self-test mode.
import { execFileSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../", import.meta.url));
const cli = process.env.CALCIT_BIN ?? "calcit";

// Rule 1: Raw hex / hsl(a) / rgb(a) color literals forbidden in respo-ui.comp.
const RAW_HEX_RE = /(?:^|[\s:,(])#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})(?=$|[\s;,)])/;
const RAW_FUNC_COLOR_RE = /\b(?:hsla?|rgba?)\s*\(/i;

// Rule 2: Raw palette tokens forbidden in respo-ui.comp (must use semantic tokens/color-*).
const RAW_PALETTE_FAMILIES = "slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose";
const RAW_PALETTE_SYM_RE = new RegExp(`^(?:respo-ui\\.tokens|tokens)/(?:${RAW_PALETTE_FAMILIES})-\\d+$`);
const RAW_PALETTE_VAR_RE = new RegExp(`var\\(--rui-(?:${RAW_PALETTE_FAMILIES})-\\d+\\)`);

// Rule 3: Forbidden UI nesting anti-patterns in respo-ui.comp.* pages/demos.
const MODAL_COMPS = new Set(["comp-dialog", "comp-drawer", "comp-sheet"]);
const CARD_STACK_WHITELIST = new Set([
  // 2x2 showcase component preview gallery on the home page
  "respo-ui.comp.home/comp-home-gallery",
]);

const stripKey = (k) => (typeof k === "string" && k.startsWith("'") ? k.slice(1) : k);
const unwrapCode = (c) => (c && typeof c === "object" && !Array.isArray(c) && "__edn_quote" in c ? c.__edn_quote : c);
const stripPipe = (s) => (typeof s === "string" && s.startsWith("|") ? s.slice(1) : s);
const shortSym = (s) => (typeof s === "string" ? s.replace(/^.*\//, "") : "");

function extractComponentDocIds(files) {
  const docsFile = files["'respo-ui.comp.component-docs"] ?? files["respo-ui.comp.component-docs"];
  if (!docsFile) return new Set();
  const defs = docsFile.defs ?? {};
  const docsDef = defs["'component-docs"] ?? defs["component-docs"];
  if (!docsDef) return new Set();
  const code = unwrapCode(docsDef.code);
  const ids = new Set();
  // (def component-docs ([] (ComponentDoc :id |button ...) ...))
  if (Array.isArray(code) && Array.isArray(code[2]) && code[2][0] === "[]") {
    for (const entry of code[2].slice(1)) {
      if (!Array.isArray(entry)) continue;
      for (let i = 1; i + 1 < entry.length; i += 2) {
        if (entry[i] === ":id" && typeof entry[i + 1] === "string") {
          ids.add(stripPipe(entry[i + 1]));
        }
      }
    }
  }
  return ids;
}

function checkRawColorsAndPalette(node, defName, violations) {
  if (typeof node === "string") {
    if (RAW_PALETTE_SYM_RE.test(node)) {
      violations.push({
        rule: "no-raw-palette-token",
        location: `respo-ui.comp/${defName}`,
        message: `Raw palette token "${node}" is forbidden in respo-ui.comp; use a semantic tokens/color-* token instead.`,
      });
      return;
    }
    const text = stripPipe(node);
    if (RAW_PALETTE_VAR_RE.test(text)) {
      violations.push({
        rule: "no-raw-palette-token",
        location: `respo-ui.comp/${defName}`,
        message: `Raw palette CSS variable in "${text}" is forbidden in respo-ui.comp; use a semantic var(--rui-color-*) token instead.`,
      });
    }
    if (RAW_HEX_RE.test(text) || RAW_FUNC_COLOR_RE.test(text)) {
      violations.push({
        rule: "no-raw-color",
        location: `respo-ui.comp/${defName}`,
        message: `Raw color literal "${text}" is forbidden in respo-ui.comp; use semantic tokens from respo-ui.tokens.`,
      });
    }
    return;
  }
  if (Array.isArray(node)) {
    // Skip comment nodes
    if (node[0] === ";") return;
    for (const child of node) {
      checkRawColorsAndPalette(child, defName, violations);
    }
  }
}

function checkForbiddenNesting(node, ns, defName, ctx, violations) {
  if (!Array.isArray(node) || node.length === 0) return;
  if (node[0] === ";") return;

  const head = typeof node[0] === "string" ? shortSym(node[0]) : null;
  const location = `${ns}/${defName}`;

  if (head === "comp-tabs" && ctx.inTabs) {
    violations.push({
      rule: "no-forbidden-nesting",
      location,
      message: "Nested comp-tabs inside comp-tabs is forbidden; use comp-segmented for L2 sub-views.",
    });
  }

  if (MODAL_COMPS.has(head) && ctx.inModal) {
    violations.push({
      rule: "no-forbidden-nesting",
      location,
      message: `Nested modal ${head} inside ${ctx.inModal} is forbidden; never stack overlays.`,
    });
  }

  // Count direct sibling comp-card invocations inside a single block.
  let cardCount = 0;
  let whitelisted = CARD_STACK_WHITELIST.has(location);
  for (const child of node) {
    if (typeof child === "string" && child.includes("lint-allow-card-stack")) {
      whitelisted = true;
    } else if (Array.isArray(child) && child.length > 0) {
      const childHead = typeof child[0] === "string" ? shortSym(child[0]) : null;
      if (childHead === "comp-card") {
        cardCount += 1;
      } else if (childHead === ";" && child.some((t) => typeof t === "string" && t.includes("lint-allow-card-stack"))) {
        whitelisted = true;
      }
    }
  }
  if (cardCount >= 3 && !whitelisted) {
    violations.push({
      rule: "no-forbidden-nesting",
      location,
      message: `Found ${cardCount} stacked comp-card siblings in one block (max 2 unless annotated with lint-allow-card-stack).`,
    });
  }

  const nextCtx = {
    inTabs: ctx.inTabs || head === "comp-tabs",
    inModal: ctx.inModal || (MODAL_COMPS.has(head) ? head : null),
  };

  for (const child of node) {
    if (Array.isArray(child)) {
      checkForbiddenNesting(child, ns, defName, nextCtx, violations);
    }
  }
}

export function lintSnapshot(snapshot) {
  const violations = [];
  const files = snapshot?.[":files"] ?? snapshot?.files ?? {};

  // Rules 1, 2, 4 on respo-ui.comp
  const compFile = files["'respo-ui.comp"] ?? files["respo-ui.comp"];
  const docIds = extractComponentDocIds(files);

  if (compFile?.defs) {
    for (const [rawKey, def] of Object.entries(compFile.defs)) {
      const defName = stripKey(rawKey);
      const code = unwrapCode(def.code);

      // Rules 1 & 2: Check code of all defs in respo-ui.comp
      checkRawColorsAndPalette(code, defName, violations);

      // Rule 4: Every defcomp comp-* in respo-ui.comp needs :doc, >=1 :examples, and a component-docs entry
      const isDefcomp = Array.isArray(code) && code[0] === "defcomp";
      if (isDefcomp && defName.startsWith("comp-")) {
        const doc = typeof def.doc === "string" ? def.doc.trim() : "";
        const examples = Array.isArray(def.examples) ? def.examples : [];
        const compId = defName.slice("comp-".length);

        if (!doc) {
          violations.push({
            rule: "require-component-docs",
            location: `respo-ui.comp/${defName}`,
            message: `${defName} must have a non-empty :doc string.`,
          });
        }
        if (examples.length === 0) {
          violations.push({
            rule: "require-component-docs",
            location: `respo-ui.comp/${defName}`,
            message: `${defName} must have at least 1 :examples entry.`,
          });
        }
        if (!docIds.has(compId)) {
          violations.push({
            rule: "require-component-docs",
            location: `respo-ui.comp/${defName}`,
            message: `${defName} is missing a matching ComponentDoc (:id |${compId}) in respo-ui.comp.component-docs/component-docs.`,
          });
        }
      }
    }
  }

  // Rule 3: Forbidden UI nesting in respo-ui.comp.* pages/demos
  for (const [rawNs, fileObj] of Object.entries(files)) {
    const ns = stripKey(rawNs);
    if (!ns.startsWith("respo-ui.comp.")) continue;
    for (const [rawDef, def] of Object.entries(fileObj?.defs ?? {})) {
      const defName = stripKey(rawDef);
      const code = unwrapCode(def.code);
      checkForbiddenNesting(code, ns, defName, { inTabs: false, inModal: null }, violations);
    }
  }

  return violations;
}

function makeFixture({ compDefs = {}, pageDefs = {}, docIds = ["button"] } = {}) {
  return {
    ":files": {
      "'respo-ui.comp": {
        defs: compDefs,
      },
      "'respo-ui.comp.demo-page": {
        defs: pageDefs,
      },
      "'respo-ui.comp.component-docs": {
        defs: {
          "'component-docs": {
            code: {
              __edn_quote: [
                "def",
                "component-docs",
                ["[]", ...docIds.map((id) => ["ComponentDoc", ":id", `|${id}`])],
              ],
            },
          },
        },
      },
    },
  };
}

function runSelfTest() {
  const cases = [
    {
      name: "clean fixture passes with 0 violations",
      fixture: makeFixture({
        compDefs: {
          "'comp-button": {
            doc: "A clean semantic button.",
            examples: [{ __edn_quote: ["comp-button", "|Save", "None"] }],
            code: {
              __edn_quote: [
                "defcomp",
                "comp-button",
                ["content", "options"],
                ["div", ["{}", [":color", "tokens/color-text"], [":background-color", "tokens/color-surface"]]],
              ],
            },
          },
        },
        pageDefs: {
          "'comp-demo": {
            code: {
              __edn_quote: [
                "defcomp",
                "comp-demo",
                [],
                ["div", ["{}"], ["comp-card", "|A", "None"], ["comp-card", "|B", "None"]],
              ],
            },
          },
        },
        docIds: ["button"],
      }),
      expectRules: [],
    },
    {
      name: "Rule 1 catches raw #hex color literal in respo-ui.comp",
      fixture: makeFixture({
        compDefs: {
          "'style-bad-hex": {
            code: { __edn_quote: ["defstyle", "style-bad-hex", ["{}", [":color", "|#3b82f6"]]] },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-raw-color"],
    },
    {
      name: "Rule 1 catches raw hsl(...) color literal in respo-ui.comp",
      fixture: makeFixture({
        compDefs: {
          "'style-bad-hsl": {
            code: { __edn_quote: ["defstyle", "style-bad-hsl", ["{}", [":background", "|hsl(220 50% 50%)"]]] },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-raw-color"],
    },
    {
      name: "Rule 1 catches raw rgb(...) color literal in respo-ui.comp",
      fixture: makeFixture({
        compDefs: {
          "'style-bad-rgb": {
            code: { __edn_quote: ["defstyle", "style-bad-rgb", ["{}", [":border-color", "|rgba(0, 0, 0, 0.2)"]]] },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-raw-color"],
    },
    {
      name: "Rule 2 catches raw palette tokens (tokens/blue-500, tokens/slate-200) in respo-ui.comp",
      fixture: makeFixture({
        compDefs: {
          "'style-bad-palette": {
            code: {
              __edn_quote: [
                "defstyle",
                "style-bad-palette",
                ["{}", [":color", "tokens/blue-500"], [":border-color", "tokens/slate-200"]],
              ],
            },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-raw-palette-token", "no-raw-palette-token"],
    },
    {
      name: "Rule 3 catches nested comp-tabs inside comp-tabs",
      fixture: makeFixture({
        pageDefs: {
          "'comp-bad-tabs": {
            code: {
              __edn_quote: [
                "defcomp",
                "comp-bad-tabs",
                [],
                ["comp-tabs", "opts", ["[]", ["comp-tabs", "inner-opts", ["[]"]]]],
              ],
            },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-forbidden-nesting"],
    },
    {
      name: "Rule 3 catches nested modals (comp-dialog inside comp-sheet)",
      fixture: makeFixture({
        pageDefs: {
          "'comp-bad-modal": {
            code: {
              __edn_quote: [
                "defcomp",
                "comp-bad-modal",
                [],
                ["comp-sheet", ["comp-dialog", "states", "|Inner", "None"], "None"],
              ],
            },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-forbidden-nesting"],
    },
    {
      name: "Rule 3 catches 3+ stacked comp-card in a single block",
      fixture: makeFixture({
        pageDefs: {
          "'comp-bad-cards": {
            code: {
              __edn_quote: [
                "defcomp",
                "comp-bad-cards",
                [],
                ["div", ["{}"], ["comp-card", "|1", "None"], ["comp-card", "|2", "None"], ["comp-card", "|3", "None"]],
              ],
            },
          },
        },
        docIds: [],
      }),
      expectRules: ["no-forbidden-nesting"],
    },
    {
      name: "Rule 3 allows 3+ comp-card when explicitly annotated with lint-allow-card-stack",
      fixture: makeFixture({
        pageDefs: {
          "'comp-allowed-cards": {
            code: {
              __edn_quote: [
                "defcomp",
                "comp-allowed-cards",
                [],
                [
                  "div",
                  ["{}"],
                  [";", "lint-allow-card-stack"],
                  ["comp-card", "|1", "None"],
                  ["comp-card", "|2", "None"],
                  ["comp-card", "|3", "None"],
                ],
              ],
            },
          },
        },
        docIds: [],
      }),
      expectRules: [],
    },
    {
      name: "Rule 4 catches missing :doc, empty :examples, and missing component-docs entry",
      fixture: makeFixture({
        compDefs: {
          "'comp-undocumented": {
            doc: "",
            examples: [],
            code: { __edn_quote: ["defcomp", "comp-undocumented", [], ["div", ["{}"]]] },
          },
        },
        docIds: [],
      }),
      expectRules: ["require-component-docs", "require-component-docs", "require-component-docs"],
    },
  ];

  let failed = 0;
  for (const tc of cases) {
    const violations = lintSnapshot(tc.fixture);
    const actualRules = violations.map((v) => v.rule).sort();
    const expectedRules = [...tc.expectRules].sort();
    const ok = JSON.stringify(actualRules) === JSON.stringify(expectedRules);
    if (!ok) {
      failed += 1;
      console.error(`FAIL [self-test]: ${tc.name}`);
      console.error(`  expected rules: ${JSON.stringify(expectedRules)}`);
      console.error(`  actual rules:   ${JSON.stringify(actualRules)}`);
      console.error(`  violations:     ${JSON.stringify(violations, null, 2)}`);
    } else {
      console.log(`PASS [self-test]: ${tc.name}`);
    }
  }

  if (failed > 0) {
    console.error(`\nSelf-test failed: ${failed}/${cases.length} cases failed.`);
    process.exit(1);
  }
  console.log(`\nlint-ui-design self-test passed: ${cases.length}/${cases.length} cases.`);
}

function main() {
  const args = process.argv.slice(2);
  if (args.includes("--self-test")) {
    runSelfTest();
    return;
  }

  let filePath = path.join(root, "calcit.cirru");
  const fileIdx = args.indexOf("--file");
  if (fileIdx !== -1 && args[fileIdx + 1]) {
    filePath = path.resolve(process.cwd(), args[fileIdx + 1]);
  }

  const rawJson = execFileSync(cli, ["cirru", "parse-edn", "--file", filePath], {
    cwd: root,
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
    stdio: ["ignore", "pipe", "pipe"],
  });
  const snapshot = JSON.parse(rawJson);
  const violations = lintSnapshot(snapshot);

  if (violations.length > 0) {
    console.error(`Design guardrail lint failed with ${violations.length} violation(s) in ${path.relative(root, filePath) || filePath}:`);
    for (const v of violations) {
      console.error(`  [${v.rule}] ${v.location}: ${v.message}`);
    }
    process.exit(1);
  }

  console.log(`lint-ui-design passed: 0 violations in ${path.relative(root, filePath) || filePath}`);
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isMain) {
  main();
}
