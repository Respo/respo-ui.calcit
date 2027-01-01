// Deterministically generates llms.txt at the repo root from calcit.cirru.
// Reads component-docs, struct-docs, respo-ui.tokens/design-tokens, and respo-ui.css.
import { execFileSync } from "node:child_process";
import { writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../", import.meta.url));
const cli = process.env.CALCIT_BIN ?? "calcit";

const stripKey = (k) => (typeof k === "string" && k.startsWith("'") ? k.slice(1) : k);
const unwrapCode = (c) => (c && typeof c === "object" && !Array.isArray(c) && "__edn_quote" in c ? c.__edn_quote : c);
const stripPipe = (s) => (typeof s === "string" && s.startsWith("|") ? s.slice(1) : s);

function parseConstructorFields(node) {
  const fields = {};
  if (!Array.isArray(node)) return fields;
  for (let i = 1; i + 1 < node.length; i += 2) {
    fields[node[i]] = node[i + 1];
  }
  return fields;
}

function parseLiteralList(node) {
  if (!Array.isArray(node) || node[0] !== "[]") return [];
  return node.slice(1);
}

function extractStringOption(node) {
  if (Array.isArray(node) && node[0] === "Some" && typeof node[1] === "string") {
    return stripPipe(node[1]);
  }
  if (typeof node === "string" && node.startsWith("|")) return stripPipe(node);
  return "";
}

function main() {
  const args = process.argv.slice(2);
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
  const files = snapshot?.[":files"] ?? snapshot?.files ?? {};

  const getDefCode = (ns, name) => {
    const f = files[`'${ns}`] ?? files[ns];
    const d = f?.defs?.[`'${name}`] ?? f?.defs?.[name];
    return d ? unwrapCode(d.code) : null;
  };

  // Version
  const versionCode = getDefCode("respo-ui.config", "version");
  const version = Array.isArray(versionCode) && typeof versionCode[2] === "string"
    ? stripPipe(versionCode[2])
    : "0.23.0";

  // Component groups
  const groupsCode = getDefCode("respo-ui.comp.sidebar", "component-groups");
  const groups = parseLiteralList(groupsCode?.[2]).map((g) => {
    const f = parseConstructorFields(g);
    return {
      id: stripPipe(f[":id"] ?? ""),
      title: stripPipe(f[":title"] ?? ""),
    };
  });

  // Component docs
  const compDocsCode = getDefCode("respo-ui.comp.component-docs", "component-docs");
  const compDocs = parseLiteralList(compDocsCode?.[2]).map((entry) => {
    const f = parseConstructorFields(entry);
    return {
      id: stripPipe(f[":id"] ?? ""),
      group: stripPipe(f[":group"] ?? ""),
      signature: stripPipe(f[":signature"] ?? ""),
      summary: stripPipe(f[":summary"] ?? ""),
      structs: parseLiteralList(f[":structs"]).map(stripPipe),
      directOptions: Array.isArray(f[":direct-options?"]) && f[":direct-options?"][0] === "Some" && f[":direct-options?"][1] === "true",
    };
  });

  // Struct docs
  const structDocsCode = getDefCode("respo-ui.comp.component-docs", "struct-docs");
  const structDocs = parseLiteralList(structDocsCode?.[2]).map((entry) => {
    const f = parseConstructorFields(entry);
    const fields = parseLiteralList(f[":fields"]).map((fld) => {
      const ff = parseConstructorFields(fld);
      return {
        name: stripPipe(ff[":name"] ?? ""),
        type: stripPipe(ff[":type"] ?? ""),
      };
    });
    return {
      name: stripPipe(f[":name"] ?? ""),
      fields,
    };
  });

  // Design tokens
  const tokensCode = getDefCode("respo-ui.tokens", "design-tokens");
  const tokens = parseLiteralList(tokensCode?.[2]).map((entry) => {
    const f = parseConstructorFields(entry);
    return {
      name: stripPipe(f[":name"] ?? ""),
      value: stripPipe(f[":value"] ?? ""),
      section: stripPipe(f[":section"] ?? extractStringOption(f[":group"])),
      role: stripPipe(f[":role"] ?? ""),
    };
  });

  // Static CSS classes
  const cssFile = files["'respo-ui.css"] ?? files["respo-ui.css"];
  const cssDefs = Object.keys(cssFile?.defs ?? {})
    .map(stripKey)
    .filter((name) => !name.endsWith("!") && name !== "hsl")
    .sort();

  const out = [];
  out.push(`# Respo UI (\`respo-ui.calcit\` v${version})`);
  out.push("");
  out.push("> AI-native typed UI component library, semantic design tokens, and static CSS helpers for Calcit + Respo.");
  out.push("");
  out.push("## Documentation & Blueprints");
  out.push("");
  out.push("- [AI Recipes & Copy-Paste Blueprints](llms/recipes.md): L0-L3 app shell, settings page, mobile-stackable data table + sheet drawer, and guardrails checklist.");
  out.push("- [Component API Reference](docs/components.md): Full signatures, descriptions, and Cirru examples for all components.");
  out.push("- [Design System Guide](docs/design-system.md): Semantic tokens, micro-radius geometry, dark mode, and layout rules.");
  out.push("- [Calcit CLI Reference](llms/Calcit.md): Canonical `calcit` commands for inspecting and editing `calcit.cirru`.");
  out.push("- Interactive AI Guide: `#/ai.html` in the live showcase site.");
  out.push("");
  out.push("## Hard Guardrails (Enforced by `yarn lint:design`)");
  out.push("");
  out.push("1. **Semantic tokens only**: Never write raw `#hex`, `hsl(...)`, or `rgb(...)` literals in components. Always use `respo-ui.tokens/color-*` semantic tokens.");
  out.push("2. **No raw palette tokens in components**: Never reference `tokens/slate-*`, `tokens/gray-*`, `tokens/blue-*`, `tokens/red-*`, `tokens/green-*`, or `tokens/amber-*` directly in `respo-ui.comp`.");
  out.push("3. **No forbidden UI nesting**: Never nest `comp-tabs` inside `comp-tabs`, never nest modals (`comp-dialog` / `comp-drawer` / `comp-sheet`) inside each other, and avoid 3+ stacked `comp-card` blocks.");
  out.push("4. **Typed Option structs**: Pass `None` for defaults or `(Some (XOptions :field (Some val)))` / `(respo-ui.schema/opts XOptions :field val)`.");
  out.push("5. **Cardinality rule**: 2-5 options -> `comp-segmented`; 6-15 options -> `comp-select`; 15+ searchable options -> `comp-combobox`.");
  out.push("");
  out.push(`## Components (${compDocs.length} total)`);
  out.push("");

  const groupMap = new Map(groups.map((g) => [g.id, g.title]));
  const grouped = new Map();
  for (const doc of compDocs) {
    if (!grouped.has(doc.group)) grouped.set(doc.group, []);
    grouped.get(doc.group).push(doc);
  }
  const orderedGroupIds = groups.length > 0 ? groups.map((g) => g.id) : [...grouped.keys()];
  for (const gid of orderedGroupIds) {
    const items = grouped.get(gid) ?? [];
    if (!items.length) continue;
    const title = groupMap.get(gid) ?? gid;
    out.push(`### ${title} (\`${gid}\`)`);
    out.push("");
    for (const item of items) {
      const structsNote = item.structs.length ? ` | Structs: ${item.structs.map((s) => `\`${s}\``).join(", ")}` : "";
      const directNote = item.directOptions ? " (direct struct)" : "";
      out.push(`- \`comp-${item.id}\`: \`${item.signature || `comp-${item.id}`}\`${directNote} — ${item.summary}${structsNote}`);
    }
    out.push("");
  }

  out.push(`## Option & Item Structs (\`respo-ui.schema\`, ${structDocs.length} structs)`);
  out.push("");
  for (const s of structDocs) {
    const fieldsStr = s.fields.map((f) => `\`${f.name}\``).join(", ");
    out.push(`- \`${s.name}\`: ${fieldsStr}`);
  }
  out.push("");

  const semanticTokens = tokens.filter((t) =>
    t.name.startsWith("color-")
    || t.name.startsWith("radius-")
    || t.name.startsWith("space-")
    || t.name.startsWith("control-")
    || t.name.startsWith("shadow-")
    || t.name.startsWith("text-")
    || t.name.startsWith("safe-")
    || t.name.startsWith("z-")
  );
  out.push(`## Semantic Design Tokens (\`respo-ui.tokens\`, ${semanticTokens.length} of ${tokens.length} tokens)`);
  out.push("");
  for (const t of semanticTokens) {
    out.push(`- \`tokens/${t.name}\` (\`--rui-${t.name}\`): \`${t.value}\``);
  }
  out.push("");

  out.push(`## Static CSS Helpers (\`respo-ui.css\`, ${cssDefs.length} classes)`);
  out.push("");
  out.push(cssDefs.map((name) => `\`css/${name}\``).join(", "));
  out.push("");

  const outputPath = path.join(root, "llms.txt");
  writeFileSync(outputPath, out.join("\n"));
  console.log(`llms.txt: ${compDocs.length} components, ${structDocs.length} structs, ${tokens.length} tokens, ${cssDefs.length} css helpers`);
}

main();
