import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { copyFileSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const root = fileURLToPath(new URL("../", import.meta.url));
const cli = process.env.CALCIT_BIN ?? "calcit";
const run = (...args) => execFileSync(cli, args, {
  cwd: root, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"],
});
const queryDef = (target) => JSON.parse(run("query", "def", target, "--format", "json")).data;
// Runtime values alone cannot catch stale source metadata exposed to agents.
assert.equal(queryDef("respo-ui.schema/Store").schema, "'StructDef");
assert.equal(queryDef("respo-ui.schema/store").schema, "'Store");
const literalList = (code) => {
  assert.equal(code[0], "[]", "Expected a literal metadata list");
  return code.slice(1);
};
const constructorFields = (code) => {
  assert.ok(Array.isArray(code) && code.length % 2 === 1, "Expected constructor key/value pairs");
  return Object.fromEntries(
    Array.from({ length: (code.length - 1) / 2 }, (_, i) => [code[1 + i * 2], code[2 + i * 2]]));
};
const stringValue = (code) => {
  assert.equal(typeof code, "string");
  assert.ok(code.startsWith("|"), "Expected a metadata string literal");
  return code.slice(1);
};
// These existing discovery APIs expose JSON; executable ASTs come from the CLI.
const listed = JSON.parse(run("test", "--list", "--require-match", "--format", "json"));
assert.ok(listed.selected > 0, "No attached ui tests selected");
assert.equal(listed.tests.length, listed.selected);
const targets = [...new Set(listed.tests.map(({ id }) => id.split("#")[0]))];
const definitions = new Map(targets.map((target) => [target,
  queryDef(target)]));
const scratch = mkdtempSync(path.join(root, ".calcit", "ui-js-replay-"));
const snapshot = path.join(scratch, "calcit.cirru");
const original = readFileSync(path.join(root, "calcit.cirru"));
try {
  copyFileSync(path.join(root, "calcit.cirru"), snapshot);
  copyFileSync(path.join(root, "deps.cirru"), path.join(scratch, "deps.cirru"));
  mkdirSync(path.join(scratch, ".calcit"));
  symlinkSync(path.join(root, ".calcit", "modules"), path.join(scratch, ".calcit", "modules"), "dir");
  const operations = [];
  const calls = [];
  const trapTests = [];
  listed.tests.forEach(({ id }, index) => {
    const separator = id.indexOf("#");
    const target = id.slice(0, separator);
    const name = id.slice(separator + 1);
    const test = definitions.get(target).tests.find((test) => test.name === name);
    assert.ok(test?.code, `Missing test AST: ${id}`);
    const namespace = target.split("/")[0];
    const hasExpectTrap = test.expect_trap != null;
    const helper = hasExpectTrap ? `replay-trap-${index}` : `&calcit:test:replay-${index}`;
    operations.push(["edit", "def", `${namespace}/${helper}`, "--input-format", "json-ast", "--code",
      JSON.stringify(["defn", helper, [], test.code, "&unit"])]);
    operations.push(["edit", "schema", `${namespace}/${helper}`, "--input-format", "cirru", "--code",
      "quote $ Fn (-> Unit) (:features :io :state)"]);
    if (hasExpectTrap) {
      trapTests.push({ id, namespace, exportName: `replay_trap_${index}`, expectTrap: test.expect_trap });
    } else {
      calls.push([`${namespace}/${helper}`]);
    }
  });
  // Styles are a JS-host API; keep these render assertions outside native tests.
  const options = (values = {}) => ["respo-ui.schema/SkeletonOptions",
    ...["label", "kind", "width", "height", "class-name", "style"].flatMap((field) => [
      `:${field}`, field in values ? ["Some", values[field]] : "None",
    ])];
  const render = (value) => ["respo.render.html/make-string", ["comp-skeleton", value]];
  const browser = "respo-ui.comp/replay-js-skeleton";
  const scenarios = [
    ["let", [["html", render("None")]],
      ["assert", [".includes?", "html", "style-skeleton-text"], "|Missing options must use text skeleton"],
      ["assert", [".includes?", "html", '|aria-hidden="true"'], "|Unlabeled skeleton must be decorative"]],
    ["let", [["html", render(["Some", options()])]],
      ["assert", [".includes?", "html", "style-skeleton-text"], "|Missing kind must use text skeleton"],
      ["assert", [".includes?", "html", '|aria-hidden="true"'], "|Missing label must remain decorative"]],
    ["let", [["html", render(["Some", options({
      label: "|Loading 中文", kind: ":circle", width: "|20px", height: "|20px", "class-name": "|custom-skeleton",
      style: ["{}", [":width", "|48px"], [":color", "|red"]],
    })])]],
      ["assert", [".includes?", "html", "style-skeleton-circle"], "|Explicit circle kind must be preserved"],
      ["assert", [".includes?", "html", "|custom-skeleton"], "|Custom class must be preserved"],
      ["assert", [".includes?", "html", '|role="status"'], "|Labeled skeleton must expose status"],
      ["assert", [".includes?", "html", '|aria-label="Loading 中文"'], "|Label must be preserved"],
      ["assert", [".includes?", "html", "|width:48px"], "|Explicit style overrides dimensions"],
      ["assert", [".includes?", "html", "|height:20px"], "|Other dimensions must remain"],
      ["assert", [".includes?", "html", "|color:red"], "|Other style properties must remain"]],
  ];
  operations.push(["edit", "def", browser, "--input-format", "json-ast", "--code",
    JSON.stringify(["defn", "replay-js-skeleton", [], ...scenarios, "&unit"])]);
  operations.push(["edit", "schema", browser, "--input-format", "cirru", "--code",
    "quote $ Fn (-> Unit) (:features :io :state)"]);
  calls.push([browser]);
  // Exercise every real showcase route, not only isolated component examples.
  const pages = "respo-ui.comp.container/replay-js-pages";
  const routes = ["index", "design", "layouts", "widgets", "fonts", "components", "utils", "ai"];
  // Every exported component needs a card on the overview and its own page.
  const categoryTitles = [
    "Form controls",
    "App shells and blocks",
    "Navigation",
    "Overlays and menus",
    "Disclosure and hints",
    "Feedback",
    "Data display",
    "Code and utilities",
  ];
  const componentIds = [
    "button", "input", "textarea", "select", "segmented", "checkbox", "switch", "radio-group", "field", "combobox",
    "app-shell", "page-header", "setting-row",
    "tabs", "breadcrumb", "pagination", "steps", "sticky-bar", "back-top", "command-palette",
    "dialog", "drawer", "sheet", "popover", "dropdown",
    "collapse", "tooltip", "kbd",
    "alert", "toast-list", "progress", "spinner", "skeleton", "empty", "badge",
    "card", "table", "virtual-list", "virtual-list-dynamic", "tree", "split-pane", "avatar", "tag", "attributes", "divider", "time",
    "cirru-snippet", "snippet", "copy", "close", "placeholder", "catoptric-text",
  ];
  const designSections = ["color", "typography", "spacing", "shape", "sizing", "elevation", "motion", "conventions", "usage"];
  const pageScenarios = routes.flatMap((route) => {
    const parseRoute = ["respo-router.parser/parse-address-typed", `|/${route}.html`, "respo-ui.router/dict"];
    return [
      ["println", `|Showcase route: ${route} (light/dark/zh)`],
      ["let", [
        ["html", ["respo.render.html/make-string", ["comp-container",
          ["respo-ui.schema/Store", ":router", parseRoute, ":states", ["{}"]]]]],
        ["dark-html", ["respo.render.html/make-string", ["comp-container",
          ["respo-ui.schema/Store", ":router", parseRoute, ":states", ["{}"], ":theme", ["Some", ":dark"]]]]],
        ["zh-html", ["respo.render.html/make-string", ["comp-container",
          ["respo-ui.schema/Store", ":router", parseRoute, ":states", ["{}"], ":lang", ["Some", ":zh"]]]]],
      ],
        ["assert", [".includes?", "html", "|Respo UI"], `|Showcase route ${route} (light) must render`],
        ["assert", [".includes?", "dark-html", "|Respo UI"], `|Showcase route ${route} (dark) must render`],
        ["assert", [".includes?", "dark-html", "|dark-theme"], `|Showcase route ${route} (dark) must apply dark-theme class`],
        ["assert", [".includes?", "zh-html", "|Respo UI"], `|Showcase route ${route} (zh) must render`],
        ["assert", [".includes?", "zh-html", "|css-lang-zh"], `|Showcase route ${route} (zh) must apply css-lang-zh class`],
        ...(route === "components" ? [...categoryTitles, ...componentIds.map((id) => `>comp-${id}<`), 'id="component-search"', `>${componentIds.length} components<`].map((text) =>
          ["assert", [".includes?", "html", `|${text}`], `|Missing component showcase section: ${text}`]) : []),
        ...(route === "design" ? designSections.map((id) => `id="design-${id}"`).map((text) =>
          ["assert", [".includes?", "html", `|${text}`], `|Missing design system section: ${text}`]) : []),
      ],
    ];
  });
  const searchHtml = ["respo.render.html/make-string", ["comp-container", ["respo-ui.schema/Store", ":router",
    ["respo-router.parser/parse-address-typed", "|/components.html", "respo-ui.router/dict"], ":states", ["{}", [":components", ["{}", [":data", "|TOOLTIP"]]]]]]];
  pageScenarios.push(["println", "|Showcase route: components search"], ["let", [["html", searchHtml]],
    ["assert", [".includes?", "html", "|>comp-tooltip<"], "|Search must keep matching components"],
    ["assert", ["not", [".includes?", "html", "|>comp-button<"]], "|Search must hide components that do not match"],
    ["assert", [".includes?", "html", `|>1 of ${componentIds.length} components<`], "|Search must report the match count"]]);
  // Component pages and API tables must cover every component and match respo-ui.schema.
  const componentDocs = literalList(queryDef("respo-ui.comp.component-docs/component-docs").code[2]).map(constructorFields);
  const directOptionsIds = new Set(componentDocs
    .filter((doc) => Array.isArray(doc[":direct-options?"]) && doc[":direct-options?"][0] === "Some" && doc[":direct-options?"][1] === "true")
    .map((doc) => stringValue(doc[":id"])));
  const hasOptionStruct = (node, structName) => {
    if (!Array.isArray(node)) return false;
    if (node[0] === "::" && node[1] === "'Option" && JSON.stringify(node[2]).includes(`'schema/${structName}`)) return true;
    return node.some((child) => hasOptionStruct(child, structName));
  };
  for (const doc of componentDocs) {
    const id = stringValue(doc[":id"]);
    const structs = literalList(doc[":structs"]).map(stringValue);
    if (!structs.length) continue;
    const primaryStruct = structs[0];
    const compSchema = queryDef(`respo-ui.comp/comp-${id}`).schema;
    const takesOption = hasOptionStruct(compSchema, primaryStruct);
    assert.equal(directOptionsIds.has(id), !takesOption,
      `ComponentDoc :direct-options? for ${id} must match comp-${id} schema (${JSON.stringify(compSchema)})`);
  }
  for (const id of componentIds) {
    const doc = componentDocs.find((entry) => stringValue(entry[":id"]) === id);
    const structs = literalList(doc[":structs"]).map(stringValue);
    const noteChecks = !structs.length ? [] : directOptionsIds.has(id)
      ? [
          ["assert", [".includes?", "html", `|Pass ${structs[0]} directly (not wrapped in Option).`],
            `|Component page ${id} must document direct struct options`],
          ["assert", ["not", [".includes?", "html", "|Pass options as None or (Some"]],
            `|Component page ${id} must not suggest Option wrapping`],
        ]
      : [
          ["assert", [".includes?", "html", `|Pass options as None or (Some (${structs[0]} ...)).`],
            `|Component page ${id} must document Option-wrapped options`],
        ];
    pageScenarios.push(["let", [["html", ["respo.render.html/make-string", ["comp-container",
      ["respo-ui.schema/Store", ":router", ["respo-router.parser/parse-address-typed", `|/component/${id}`, "respo-ui.router/dict"], ":states", ["{}"]]]]]],
      ...[`>comp-${id}<`, "style-demo-stage", ">API<"].map((text) =>
        ["assert", [".includes?", "html", `|${text}`], `|Component page ${id} is missing ${text}`]),
      ...noteChecks]);
  }
  const docIds = componentDocs.map((doc) => stringValue(doc[":id"]));
  assert.deepEqual(docIds, componentIds, "respo-ui.comp.component-docs/component-docs must list every component in sidebar order");
  // The sidenav and pager both read component-docs, so its groups must appear in component-groups order.
  const groupIds = literalList(queryDef("respo-ui.comp.sidebar/component-groups").code[2])
    .map((group) => stringValue(constructorFields(group)[":id"]));
  const docGroups = componentDocs.map((doc) => stringValue(doc[":group"]));
  assert.equal(docGroups.length, componentIds.length, "every ComponentDoc must declare its :group");
  assert.deepEqual([...new Set(docGroups)], groupIds, "component-docs must be grouped in component-groups order");
  assert.ok(docGroups.every((g, i) => i === 0 || groupIds.indexOf(g) >= groupIds.indexOf(docGroups[i - 1])), "component-docs must keep each group contiguous");
  // Every struct a component page references needs a StructDoc, or its field table silently disappears.
  const referencedStructs = new Set(componentDocs.flatMap((doc) => literalList(doc[":structs"]).map(stringValue)));
  const structDocs = literalList(queryDef("respo-ui.comp.component-docs/struct-docs").code[2]).map(constructorFields);
  const structDocNames = new Set(structDocs.map((doc) => stringValue(doc[":name"])));
  assert.deepEqual([...referencedStructs].filter((n) => !structDocNames.has(n)), [], "every struct in ComponentDoc :structs must have a StructDoc");
  assert.ok(referencedStructs.size > 0, "ComponentDoc :structs must be parsed");
  for (const doc of structDocs) {
    const name = stringValue(doc[":name"]);
    const documented = literalList(doc[":fields"]).map((field) => stringValue(constructorFields(field)[":name"]).slice(1));
    const def = queryDef(`respo-ui.schema/${name}`).code;
    assert.equal(def[0], "defstruct", `respo-ui.schema/${name} must exist`);
    const declared = def.slice(2).filter((field) => Array.isArray(field) && field[0]?.startsWith(":"))
      .map((field) => field[0].slice(1));
    assert.deepEqual(documented, declared, `struct-docs for ${name} must list the fields of respo-ui.schema/${name}`);
  }
  operations.push(["edit", "def", pages, "--input-format", "json-ast", "--code",
    JSON.stringify(["defn", "replay-js-pages", [], ...pageScenarios, "&unit"])]);
  operations.push(["edit", "schema", pages, "--input-format", "cirru", "--code",
    "quote $ Fn (-> Unit) (:features :io :state)"]);
  calls.push([pages]);
  // Build typed callbacks in Calcit, then invoke the actual DOM-host handlers.
  // The event table intentionally exposes opaque host-callable functions.
  for (const [name, type] of [["checkbox", "Bool"], ["switch", "Bool"], ["select", "String"], ["radio-group", "String"], ["input", "String"], ["textarea", "String"], ["pagination", "Number"]]) {
    const helper = `replay-${name}-event`;
    const items = "([] (respo-ui.schema/SelectOption :value |a :label |A) (respo-ui.schema/SelectOption :value |b :label |B))";
    const component = { select: `comp-select |a ${items}`, "radio-group": `comp-radio-group |a ${items}`,
      input: "comp-input |a", textarea: "comp-textarea |a", pagination: "comp-pagination 2 3" }[name] ?? `comp-${name} false`;
    const options = { select: "respo-ui.schema/SelectOptions", "radio-group": "respo-ui.schema/RadioGroupOptions",
      input: "respo-ui.schema/InputOptions", textarea: "respo-ui.schema/InputOptions",
      pagination: "respo-ui.schema/PaginationOptions" }[name]
      ?? "respo-ui.schema/SwitchOptions";
    operations.push(["edit", "def", `respo-ui.comp/${helper}`, "--input-format", "cirru", "--code", `quote $ defn ${helper} ()
  ${component} $ Some $ ${options} :on-change
    Some $ fn (value d!)
      fn-type $ Fn ${type} (Fn ${type} (-> Unit)) (-> Unit)
      d! value`]);
    operations.push(["edit", "schema", `respo-ui.comp/${helper}`, "--input-format", "cirru", "--code",
      "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);
    calls.push([`respo-ui.comp/${helper}`]);
  }
  operations.push(["edit", "def", "respo-ui.comp/replay-back-top-carrier", "--input-format", "cirru", "--code", `quote $ defn replay-back-top-carrier ()
  TestScrollCarrier :scrolled true :near-bottom false :*top (ref 160) :*resets (ref 0)`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-back-top-carrier", "--input-format", "cirru", "--code",
    "quote $ Fn (-> TestScrollCarrier)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-carrier-stats", "--input-format", "cirru", "--code", `quote $ defn replay-carrier-stats (carrier)
  [] (.raw-top carrier) (deref (:*resets carrier))`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-carrier-stats", "--input-format", "cirru", "--code",
    "quote $ Fn TestScrollCarrier (-> (List Number)) (:features :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-back-top-event", "--input-format", "cirru", "--code", `quote $ defn replay-back-top-event (carrier)
  comp-back-top carrier None`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-back-top-event", "--input-format", "cirru", "--code",
    "quote $ Fn TestScrollCarrier (-> respo.schema/Component) (:features :io :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-tabs-event", "--input-format", "cirru", "--code", `quote $ defn replay-tabs-event ()
  comp-tabs
    assert-type (respo-ui.schema/TabsOptions :selected (Some |a)) (respo-ui.schema/TabsOptions String)
    [] (respo-ui.schema/TabRoute :tab |a |Alpha) (respo-ui.schema/TabRoute :tab |b |Beta) (respo-ui.schema/TabRoute :tab |c |Gamma)
    fn (item d!)
      fn-type $ Fn (respo-ui.schema/TabRoute String) (Fn String (-> Unit)) (-> Unit)
      match item
        (:tab val _label) (d! val)`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-tabs-event", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/*dialog-closed-count", "--input-format", "cirru", "--code",
    "quote $ def *dialog-closed-count $ ref 0"]);
  operations.push(["edit", "schema", "respo-ui.comp/*dialog-closed-count", "--input-format", "cirru", "--code",
    "quote $ Ref Number"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-dialog-closed-count", "--input-format", "cirru", "--code",
    "quote $ defn replay-dialog-closed-count () $ deref *dialog-closed-count"]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-dialog-closed-count", "--input-format", "cirru", "--code",
    "quote $ Fn (-> Number) (:features :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-dialog-event", "--input-format", "cirru", "--code", `quote $ defn replay-dialog-event ()
  comp-dialog
    assert-type ({}) (Map Tag respo-ui.schema/DemoStateNode)
    , |Body
    Some $ respo-ui.schema/DialogOptions :open? (Some true) :title (Some |Confirm) :on-close $ Some
      fn ()
        fn-type $ Fn (-> Unit) (:features :io :state)
        swap! *dialog-closed-count inc
        , &unit`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-dialog-event", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-dropdown-event", "--input-format", "cirru", "--code", `quote $ defn replay-dropdown-event ()
  comp-dropdown
    assert-type ({}) (Map Tag respo-ui.schema/DemoStateNode)
    , |Actions
    [] (respo-ui.schema/DropdownItem :key |rename :label |Rename)
      respo-ui.schema/DropdownItem :key |archive :label |Archive :disabled? $ Some true
      respo-ui.schema/DropdownItem :key |delete :label |Delete :danger? $ Some true
    Some $ respo-ui.schema/DropdownOptions :open? $ Some true`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-dropdown-event", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/*combobox-selected", "--input-format", "cirru", "--code",
    "quote $ def *combobox-selected $ ref |"]);
  operations.push(["edit", "schema", "respo-ui.comp/*combobox-selected", "--input-format", "cirru", "--code",
    "quote $ Ref String"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-combobox-selected", "--input-format", "cirru", "--code",
    "quote $ defn replay-combobox-selected () $ deref *combobox-selected"]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-combobox-selected", "--input-format", "cirru", "--code",
    "quote $ Fn (-> String) (:features :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-combobox-event", "--input-format", "cirru", "--code", `quote $ defn replay-combobox-event ()
  comp-combobox
    assert-type ({}) (Map Tag respo-ui.schema/DemoStateNode)
    , |cr
    [] (respo-ui.schema/ComboboxItem :value |ts :label |TypeScript :keywords $ Some |js)
      respo-ui.schema/ComboboxItem :value |cr :label |Calcit :keywords $ Some |cirru
    Some $ respo-ui.schema/ComboboxOptions :open? (Some true) :clearable? (Some true) :on-select $ Some
      fn (val)
        fn-type $ Fn String (-> Unit) (:features :io :state)
        reset! *combobox-selected val
        , &unit`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-combobox-event", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/*palette-selected", "--input-format", "cirru", "--code",
    "quote $ def *palette-selected $ ref |"]);
  operations.push(["edit", "schema", "respo-ui.comp/*palette-selected", "--input-format", "cirru", "--code",
    "quote $ Ref String"]);
  operations.push(["edit", "def", "respo-ui.comp/*palette-closed-count", "--input-format", "cirru", "--code",
    "quote $ def *palette-closed-count $ ref 0"]);
  operations.push(["edit", "schema", "respo-ui.comp/*palette-closed-count", "--input-format", "cirru", "--code",
    "quote $ Ref Number"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-palette-stats", "--input-format", "cirru", "--code",
    "quote $ defn replay-palette-stats () $ [] (deref *palette-selected) (to-string (deref *palette-closed-count))"]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-palette-stats", "--input-format", "cirru", "--code",
    "quote $ Fn (-> (List String)) (:features :state)"]);
  operations.push(["edit", "def", "respo-ui.comp/replay-command-palette-event", "--input-format", "cirru", "--code", `quote $ defn replay-command-palette-event ()
  comp-command-palette
    assert-type ({}) (Map Tag respo-ui.schema/DemoStateNode)
    [] (respo-ui.schema/CommandItem :id |new-file :label "|New File" :group (Some |File) :shortcut $ Some |Cmd+N)
      respo-ui.schema/CommandItem :id |toggle-theme :label "|Toggle Dark Mode" :group (Some |View) :shortcut $ Some |Cmd+D
    Some $ respo-ui.schema/CommandPaletteOptions :open? (Some true)
      , :on-select $ Some
        fn (cmd-id)
          fn-type $ Fn String (-> Unit) (:features :io :state)
          reset! *palette-selected cmd-id
          , &unit
      , :on-close $ Some
        fn ()
          fn-type $ Fn (-> Unit) (:features :io :state)
          swap! *palette-closed-count inc
          , &unit`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-command-palette-event", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);
  // Inspect comp-segmented and comp-sheet signatures from the snapshot so replay helpers match exact arg order.
  const segDef = queryDef("respo-ui.comp/comp-segmented");
  const segArgs = Array.isArray(segDef?.code?.[2]) ? segDef.code[2] : ["items", "value", "options"];
  const segItemsFirst = segArgs[0] === "items" || JSON.stringify(segDef?.schema?.args?.[0] ?? "").includes("List");
  const segCall = (itemsExpr, valueExpr, optsExpr) =>
    segItemsFirst ? `comp-segmented ${itemsExpr} ${valueExpr} ${optsExpr}` : `comp-segmented ${valueExpr} ${itemsExpr} ${optsExpr}`;
  const sheetDef = queryDef("respo-ui.comp/comp-sheet");
  const sheetArgs = Array.isArray(sheetDef?.code?.[2]) ? sheetDef.code[2] : ["content", "options"];
  const sheetTakesStates = sheetArgs.length >= 3;
  const sheetCall = (contentExpr, optsExpr) =>
    sheetTakesStates
      ? `comp-sheet (assert-type ({}) (Map Tag respo-ui.schema/DemoStateNode)) ${contentExpr} ${optsExpr}`
      : `comp-sheet ${contentExpr} ${optsExpr}`;

  operations.push(["edit", "def", "respo-ui.comp/replay-segmented-event", "--input-format", "cirru", "--code", `quote $ defn replay-segmented-event ()
  ${segCall(
    "([] (respo-ui.schema/SelectOption :value |a :label |Alpha) (respo-ui.schema/SelectOption :value |b :label |Beta) (respo-ui.schema/SelectOption :value |c :label |Gamma))",
    "|a",
    "(Some (respo-ui.schema/SegmentedOptions :on-change (Some (fn (value d!) (fn-type (Fn String (Fn String (-> Unit)) (-> Unit))) (d! value)))))"
  )}`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-segmented-event", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);

  operations.push(["edit", "def", "respo-ui.comp/replay-sheet-open", "--input-format", "cirru", "--code", `quote $ defn replay-sheet-open ()
  ${sheetCall("|SheetBody", "(Some (respo-ui.schema/SheetOptions :open? (Some true) :placement (Some :right) :title (Some |Details)))")}`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-sheet-open", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);

  operations.push(["edit", "def", "respo-ui.comp/replay-sheet-closed", "--input-format", "cirru", "--code", `quote $ defn replay-sheet-closed ()
  ${sheetCall("|SheetBody", "(Some (respo-ui.schema/SheetOptions :open? (Some false) :placement (Some :left) :title (Some |Details)))")}`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-sheet-closed", "--input-format", "cirru", "--code",
    "quote $ Fn (-> respo.schema/Component) (:features :io :state)"]);

  operations.push(["edit", "def", "respo-ui.comp/replay-stage2-abnormal-states", "--input-format", "cirru", "--code", `quote $ defn replay-stage2-abnormal-states ()
  let
      empty-select-opts $ assert-type ([]) (List respo-ui.schema/SelectOption)
      sample-select-opts $ [] (respo-ui.schema/SelectOption :value |a :label |A) (respo-ui.schema/SelectOption :value |b :label |B)
      empty-tabs $ assert-type ([]) (List (respo-ui.schema/TabRoute String))
      sample-tabs $ [] (respo-ui.schema/TabRoute :tab |a |Alpha) (respo-ui.schema/TabRoute :tab |b |Beta)
      empty-steps $ assert-type ([]) (List respo-ui.schema/StepItem)
      sample-steps $ [] (respo-ui.schema/StepItem :title |One) (respo-ui.schema/StepItem :title |Two)
      noop-tab $ fn (_item _d!)
        fn-type $ Fn (respo-ui.schema/TabRoute String) (Fn String (-> Unit)) (-> Unit)
        , &unit
      h1 $ respo.render.html/make-string (${segCall("empty-select-opts", "|a", "None")})
      h2 $ respo.render.html/make-string (comp-select |a empty-select-opts None)
      h3 $ respo.render.html/make-string (comp-tabs (assert-type (respo-ui.schema/TabsOptions :selected (Some |a)) (respo-ui.schema/TabsOptions String)) empty-tabs noop-tab)
      h4 $ respo.render.html/make-string (comp-radio-group |a empty-select-opts None)
      h5 $ respo.render.html/make-string (comp-steps 0 empty-steps None)
      h6 $ respo.render.html/make-string (${segCall("sample-select-opts", "|non-existent", "None")})
      h7 $ respo.render.html/make-string (comp-select |non-existent sample-select-opts None)
      h8 $ respo.render.html/make-string (comp-tabs (assert-type (respo-ui.schema/TabsOptions :selected (Some |non-existent)) (respo-ui.schema/TabsOptions String)) sample-tabs noop-tab)
      h9 $ respo.render.html/make-string (comp-radio-group |non-existent sample-select-opts None)
      h10 $ respo.render.html/make-string (comp-progress -25 None)
      h11 $ respo.render.html/make-string (comp-progress 250 None)
      h12 $ respo.render.html/make-string (comp-pagination -5 0 None)
      h13 $ respo.render.html/make-string (comp-pagination 999 3 None)
      h14 $ respo.render.html/make-string (comp-steps -2 sample-steps None)
      h15 $ respo.render.html/make-string (comp-steps 99 sample-steps None)
      h16 $ respo.render.html/make-string (replay-sheet-open)
      h17 $ respo.render.html/make-string (replay-sheet-closed)
      table-cols $ []
        respo-ui.schema/TableColumn :key |name :title |Name :render
          fn (row)
            fn-type $ Fn String (-> respo-ui.schema/Content)
            , row
        respo-ui.schema/TableColumn :key |role :title |Role :render
          fn (_row)
            fn-type $ Fn String (-> respo-ui.schema/Content)
            , |Engineer
      h18 $ respo.render.html/make-string
        comp-table table-cols ([] |Ada)
          Some $ respo-ui.schema/TableOptions :mobile-stack? (Some true) :aria-label (Some |Team)
    assert (> (count h1) 0) "|empty comp-segmented must render"
    assert (> (count h2) 0) "|empty comp-select must render"
    assert (> (count h3) 0) "|empty comp-tabs must render"
    assert (> (count h4) 0) "|empty comp-radio-group must render"
    assert (> (count h5) 0) "|empty comp-steps must render"
    assert (> (count h6) 0) "|unmatched comp-segmented must render"
    assert (> (count h7) 0) "|unmatched comp-select must render"
    assert (> (count h8) 0) "|unmatched comp-tabs must render"
    assert (> (count h9) 0) "|unmatched comp-radio-group must render"
    assert (.includes? h10 "|aria-valuenow=\\"0\\"") "|negative comp-progress must clamp to 0"
    assert (.includes? h11 "|aria-valuenow=\\"100\\"") "|overflow comp-progress must clamp to 100"
    assert (> (count h12) 0) "|negative comp-pagination must render"
    assert (> (count h13) 0) "|overflow comp-pagination must render"
    assert (> (count h14) 0) "|negative comp-steps must render"
    assert (> (count h15) 0) "|overflow comp-steps must render"
    assert (.includes? h16 "|<dialog") "|open comp-sheet must render <dialog>"
    assert (> (count h17) 0) "|closed comp-sheet must render safely"
    assert (.includes? h18 "|data-label=\\"Name\\"") "|mobile-stack comp-table must render data-label for Name"
    assert (.includes? h18 "|data-label=\\"Role\\"") "|mobile-stack comp-table must render data-label for Role"
    , &unit`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-stage2-abnormal-states", "--input-format", "cirru", "--code",
    "quote $ Fn (-> Unit) (:features :io :state)"]);

  operations.push(["edit", "def", "respo-ui.comp/replay-unknown-fallbacks", "--input-format", "cirru", "--code", `quote $ defn replay-unknown-fallbacks ()
  let
      states $ assert-type ({}) (Map Tag respo-ui.schema/DemoStateNode)
      _ $ comp-button |Save $ Some $ respo-ui.schema/ButtonOptions :kind $ Some :bogus-kind
      _ $ comp-alert :danger |Alert None
      _ $ comp-tag :bogus-tag |Tag None
      _ $ comp-badge |1 $ Some $ respo-ui.schema/BadgeOptions :kind $ Some :bogus-badge
      _ $ comp-avatar |CY $ Some $ respo-ui.schema/AvatarOptions :size $ Some :huge
      _ $ comp-drawer states |Body $ Some $ respo-ui.schema/DrawerOptions :open? (Some true) :placement $ Some :upwards
      _ $ comp-popover states |Open |Body $ Some $ respo-ui.schema/PopoverOptions :open? (Some true) :placement $ Some :center
      _ $ comp-dropdown states |Open ([]) $ Some $ respo-ui.schema/DropdownOptions :open? (Some true) :placement $ Some :diagonal
      _ $ comp-toast-list
        [] $ respo-ui.schema/ToastItem :id |1 :kind (Some :fatal) :message |Oops
        Some $ respo-ui.schema/ToastListOptions :placement $ Some :middle
      _ $ comp-tooltip |Save |Tip $ Some $ respo-ui.schema/TooltipOptions :placement $ Some :sideways
      _ $ comp-skeleton $ Some $ respo-ui.schema/SkeletonOptions :kind $ Some :hexagon
      _ $ ${segCall("([] (respo-ui.schema/SelectOption :value |a :label |A))", "|a", "(Some (respo-ui.schema/SegmentedOptions :size (Some :gigantic)))")}
      _ $ ${sheetCall("|Body", "(Some (respo-ui.schema/SheetOptions :open? (Some true) :placement (Some :diagonal)))")}
      _ $ format-time-mark |not-a-valid-date
    , &unit`]);
  operations.push(["edit", "schema", "respo-ui.comp/replay-unknown-fallbacks", "--input-format", "cirru", "--code",
    "quote $ Fn (-> Unit) (:features :io :js-ffi :state)"]);
  calls.push(
    ["respo-ui.comp/replay-back-top-carrier"],
    ["respo-ui.comp/replay-tabs-event"],
    ["respo-ui.comp/replay-segmented-event"],
    ["respo-ui.comp/replay-sheet-open"],
    ["respo-ui.comp/replay-sheet-closed"],
    ["respo-ui.comp/replay-stage2-abnormal-states"],
    ["respo-ui.comp/replay-dialog-event"],
    ["respo-ui.comp/replay-dialog-closed-count"],
    ["respo-ui.comp/replay-dropdown-event"],
    ["respo-ui.comp/replay-combobox-event"],
    ["respo-ui.comp/replay-combobox-selected"],
    ["respo-ui.comp/replay-command-palette-event"],
    ["respo-ui.comp/replay-palette-stats"],
    ["identity", "respo-ui.comp/effect-popover-layer"],
    ["identity", "respo-ui.comp/replay-unknown-fallbacks"],
    ["identity", "respo-ui.tokens/theme"],
    ["identity", "respo-ui.tokens/dark-theme"],
    ["identity", "respo-ui.tokens/system-dark-theme"],
    ["identity", "respo-ui.css/preset"],
  );
  const entry = "respo-ui.util/replay-all-attached";
  operations.push(["edit", "def", entry, "--input-format", "json-ast", "--code",
    JSON.stringify(["defn", "replay-all-attached", [], ...calls, "&unit"])]);
  operations.push(["edit", "schema", entry, "--input-format", "cirru", "--code",
    "quote $ Fn (-> Unit) (:features :io :state)"]);
  operations.push(["config", "set", "init-fn", entry]);
  operations.push(["config", "set", "reload-fn", entry]);
  const txFile = path.join(scratch, "transaction.json");
  writeFileSync(txFile, JSON.stringify(operations));
  const preview = JSON.parse(run(snapshot, "edit", "transaction", "--file", txFile, "--dry-run", "--format", "json"));
  run(snapshot, "edit", "transaction", "--file", txFile, "--expect-revision", preview.scoped_revision, "--format", "json");
  const output = path.join(scratch, "js-out");
  run("--emit-path", output, snapshot, "js");
  const generated = await import(pathToFileURL(path.join(output, "respo-ui.util.mjs")).href);
  assert.equal(typeof generated.replay_all_attached, "function");
  generated.replay_all_attached();
  for (const { id, namespace, exportName, expectTrap } of trapTests) {
    const mod = await import(pathToFileURL(path.join(output, `${namespace}.mjs`)).href);
    assert.equal(typeof mod[exportName], "function", `Missing trap replay export ${exportName} for ${id}`);
    assert.throws(
      () => mod[exportName](),
      (err) => {
        const message = String(err?.message ?? err);
        return expectTrap === "" || message.includes(expectTrap);
      },
      `Expected ${id} to trap with "${expectTrap}"`
    );
  }
  // Every var(--rui-*) in the generated code must name a declared design token.
  const declared = new Set(literalList(queryDef("respo-ui.tokens/design-tokens").code[2])
    .map((token) => stringValue(constructorFields(token)[":name"])));
  assert.ok(declared.size > 100, "design tokens must be declared in respo-ui.tokens/design-tokens");
  for (const file of readdirSync(output).filter((name) => name.startsWith("respo-ui.") && name.endsWith(".mjs"))) {
    for (const [, name] of readFileSync(path.join(output, file), "utf8").matchAll(/var\(--rui-([\w-]+)\)/g)) {
      assert.ok(declared.has(name), `${file} reads undeclared token --rui-${name}`);
    }
  }
  const core = await import(pathToFileURL(path.join(output, "calcit.core.mjs")).href);
  const components = await import(pathToFileURL(path.join(output, "respo-ui.comp.mjs")).href);
  // Handlers receive respo.schema/RespoEvent; build one from a Cirru EDN map of the fields under test.
  const { RespoEvent, EffectParams } = await import(pathToFileURL(path.join(output, "respo.schema.mjs")).href);
  const respoEvent = (source) => {
    const fields = core.parse_cirru_edn(source);
    return core._$n__PCT__$M_(RespoEvent, ...RespoEvent.fields.flatMap((name) => {
      const tag = typeof name === "string" ? core.newTag(name) : name;
      const key = typeof name === "string" ? name : name.value;
      const found = fields.get(tag);
      const fallback = key === "type" ? core.newTag("input") : null;
      return [tag, found == null ? fallback : found];
    }));
  };
  const tagName = (value) => typeof value === "symbol"
    ? value.description.replace(/^:/, "")
    : (typeof value === "string" ? value : value?.value);
  const field = (value, name) => value instanceof Map ? value.get(core.newTag(name)) : value[name];
  const enumPayload = (value) => Array.isArray(value.fields) ? value.fields[0] : value.get(1);
  const elements = (option) => {
    if (tagName(option.tag) === "none") return [];
    assert.equal(tagName(option.tag), "some");
    const node = enumPayload(option);
    if (tagName(node.tag) === "component") return elements(field(enumPayload(node), "tree"));
    assert.equal(tagName(node.tag), "element");
    const element = enumPayload(node);
    const children = core.listToArray(field(element, "children"));
    return [element, ...children.flatMap((child) => elements(field(child, "node")))];
  };
  const eventHandler = (name, elementName, eventName) => {
    const component = components[`replay_${name}_event`]();
    const element = elements(field(component, "tree")).find(element => tagName(field(element, "name")) === elementName);
    assert.ok(element, `${name} must render its native ${elementName}`);
    const handler = field(element, "event").get(core.newTag(eventName));
    assert.equal(typeof handler, "function", `${name} must expose its DOM event handler`);
    return handler;
  };
  for (const name of ["checkbox", "switch"]) {
    const handler = eventHandler(name, "input", "input");
    for (const [input, expected] of [["{}", false], ["{} (:checked nil)", false],
      ["{} (:checked false)", false], ["{} (:checked true)", true]]) {
      const dispatched = [];
      assert.equal(handler(respoEvent(input), value => { dispatched.push(value); }), undefined);
      assert.deepEqual(dispatched, [expected], `${name}: ${input}`);
    }
    for (const input of ["{} (:checked |wrong)", "{} (:checked 0)", "{} (:checked |)"]) {
      const dispatched = [];
      assert.throws(() => handler(respoEvent(input), value => { dispatched.push(value); }), /Bool|bool/);
      assert.deepEqual(dispatched, [], "rejected checked payload must not dispatch");
    }
    const failure = new Error(`${name} dispatch failure`);
    assert.throws(() => handler(respoEvent("{} (:checked true)"), () => { throw failure; }), error => error === failure);
  }
  const selectElements = elements(field(components.replay_select_event(), "tree"));
  const selectTrigger = selectElements.find(element => {
    if (tagName(field(element, "name")) !== "button") return false;
    const attrs = core.listToArray(field(element, "attrs"));
    return attrs.some(([k, v]) => tagName(k) === "aria-haspopup" && v === "listbox");
  });
  assert.ok(selectTrigger, "comp-select must render a custom listbox trigger button");
  const selectOptions = selectElements.filter(element => {
    if (tagName(field(element, "name")) !== "button") return false;
    const attrs = core.listToArray(field(element, "attrs"));
    return attrs.some(([k, v]) => tagName(k) === "role" && v === "option");
  });
  assert.equal(selectOptions.length, 2, "comp-select must render one option button per item");
  for (const [index, expected] of [[0, "a"], [1, "b"]]) {
    const dispatched = [];
    const handler = field(selectOptions[index], "event").get(core.newTag("click"));
    assert.equal(typeof handler, "function", `comp-select option ${index} must attach click handler`);
    assert.equal(handler(respoEvent("{}"), value => { dispatched.push(value); }), undefined);
    assert.deepEqual(dispatched, [expected], `select: option ${index}`);
  }
  for (const name of ["input", "textarea"]) {
    const handler = eventHandler(name, name, "input");
    for (const [input, expected] of [["{}", ""], ["{} (:value |)", ""], ["{} (:value |中文😀)", "中文😀"], ["{} (:value 0)", "0"]]) {
      const dispatched = [];
      assert.equal(handler(respoEvent(input), value => { dispatched.push(value); }), undefined);
      assert.deepEqual(dispatched, [expected], `${name}: ${input}`);
    }
  }
  const failure = new Error("select dispatch failure");
  assert.throws(
    () => field(selectOptions[0], "event").get(core.newTag("click"))(respoEvent("{}"), () => { throw failure; }),
    error => error === failure
  );
  // Radio inputs dispatch their own item value, whatever the host event carries.
  const radios = elements(field(components.replay_radio_group_event(), "tree"))
    .filter(element => tagName(field(element, "name")) === "input");
  assert.equal(radios.length, 2, "radio group must render one input per item");
  for (const [index, expected] of [[0, "a"], [1, "b"]]) {
    const dispatched = [];
    const handler = field(radios[index], "event").get(core.newTag("change"));
    assert.equal(handler(respoEvent("{}"), value => { dispatched.push(value); }), undefined);
    assert.deepEqual(dispatched, [expected], `radio-group: item ${index}`);
  }
  // Page buttons dispatch their target page; the current page does not dispatch.
  const pageButtons = elements(field(components.replay_pagination_event(), "tree"))
    .filter(element => tagName(field(element, "name")) === "button");
  assert.equal(pageButtons.length, 5, "pagination 2 of 3 renders prev, three pages and next");
  for (const [index, expected] of [[0, [1]], [1, [1]], [2, []], [3, [3]], [4, [3]]]) {
    const dispatched = [];
    const handler = field(pageButtons[index], "event").get(core.newTag("click"));
    assert.equal(handler(core.parse_cirru_edn("{}"), value => { dispatched.push(value); }), undefined);
    assert.deepEqual(dispatched, expected, `pagination: button ${index}`);
  }
  // Back-to-top button click invokes .scroll-to-top! on polymorphic Scrollable carriers.
  const activeCarrier = components.replay_back_top_carrier();
  assert.deepEqual(core.listToArray(components.replay_carrier_stats(activeCarrier)), [160, 0]);
  const backTopButtons = elements(field(components.replay_back_top_event(activeCarrier), "tree"))
    .filter(element => tagName(field(element, "name")) === "button");
  assert.equal(backTopButtons.length, 1, "comp-back-top must render one button when scrolled");
  const backTopClick = field(backTopButtons[0], "event").get(core.newTag("click"));
  assert.equal(typeof backTopClick, "function", "comp-back-top button must attach a click handler");
  backTopClick(respoEvent("{}"), () => {});
  assert.deepEqual(core.listToArray(components.replay_carrier_stats(activeCarrier)), [0, 1],
    "comp-back-top click must reset scroll position to 0 and call .scroll-to-top! once");

  // Preserve horizontal and vertical highlight placement through the 0.45 Bool migration.
  for (const vertical of [false, true]) {
    const target = { offsetTop: 12, offsetLeft: 13, clientHeight: 14, clientWidth: 15 };
    const cursor = { style: {} };
    const root = { querySelector: selector => selector.includes("style-selected-tab") ? target : cursor };
    const effect = components.effect_tab_highlight("selected", vertical);
    const params = core._$n__PCT__$M_(EffectParams,
      core.newTag("action"), core.newTag("mount"), core.newTag("target"), root,
      core.newTag("at-place?"), false);
    field(effect, "method")(field(effect, "args"), params);
    assert.deepEqual(cursor.style, vertical
      ? { top: "12px", bottom: "0px", height: "14px" }
      : { left: "13px", width: "15px" });
  }

  // Verify native <dialog> Top Layer showModal() / close() lifecycle and :cancel handler.
  const dialogEl = elements(field(components.replay_dialog_event(), "tree")).find(
    element => tagName(field(element, "name")) === "dialog"
  );
  assert.ok(dialogEl, "comp-dialog must render a native <dialog> root element");
  const mockDialogDom = {
    open: false,
    showCalls: 0,
    closeCalls: 0,
    show() { this.open = true; },
    showModal() { this.open = true; this.showCalls += 1; },
    close(val) { this.open = false; this.returnValue = val; this.closeCalls += 1; },
  };
  const openDialogEffect = components.effect_dialog_modal(true);
  field(openDialogEffect, "method")(
    field(openDialogEffect, "args"),
    core._$n__PCT__$M_(EffectParams, core.newTag("action"), core.newTag("mount"), core.newTag("target"), mockDialogDom, core.newTag("at-place?"), false)
  );
  assert.equal(mockDialogDom.open, true, "effect_dialog_modal(true) must open <dialog> via showModal()");
  assert.equal(mockDialogDom.showCalls, 1);
  const closeDialogEffect = components.effect_dialog_modal(false);
  field(closeDialogEffect, "method")(
    field(closeDialogEffect, "args"),
    core._$n__PCT__$M_(EffectParams, core.newTag("action"), core.newTag("update"), core.newTag("target"), mockDialogDom, core.newTag("at-place?"), false)
  );
  assert.equal(mockDialogDom.open, false, "effect_dialog_modal(false) must close <dialog> via close()");
  assert.equal(mockDialogDom.closeCalls, 1);
  field(openDialogEffect, "method")(
    field(openDialogEffect, "args"),
    core._$n__PCT__$M_(EffectParams, core.newTag("action"), core.newTag("mount"), core.newTag("target"), mockDialogDom, core.newTag("at-place?"), false)
  );
  field(openDialogEffect, "method")(
    field(openDialogEffect, "args"),
    core._$n__PCT__$M_(EffectParams, core.newTag("action"), core.newTag("unmount"), core.newTag("target"), mockDialogDom, core.newTag("at-place?"), false)
  );
  assert.equal(mockDialogDom.open, false, "unmounting an open <dialog> must close it");
  const dialogCancel = field(dialogEl, "event").get(core.newTag("cancel"));
  assert.equal(typeof dialogCancel, "function", "comp-dialog must attach a native :cancel handler");
  let cancelPrevented = false;
  const cancelEvent = core._$n__PCT__$M_(RespoEvent, ...RespoEvent.fields.flatMap((name) => {
    const tag = typeof name === "string" ? core.newTag(name) : name;
    const key = typeof name === "string" ? name : name.value;
    if (key === "type") return [tag, core.newTag("cancel")];
    if (key === "original-event") return [tag, { preventDefault() { cancelPrevented = true; } }];
    if (key === "is-composing?") return [tag, false];
    return [tag, null];
  }));
  const beforeCloseCount = components.replay_dialog_closed_count();
  dialogCancel(cancelEvent, () => {});
  assert.equal(cancelPrevented, true, "comp-dialog :cancel must prevent uncontrolled native close");
  assert.equal(components.replay_dialog_closed_count(), beforeCloseCount + 1, "comp-dialog :cancel must invoke :on-close");

  // Verify comp-tabs semantic <button role="tab"> and keyboard navigation (ArrowLeft/ArrowRight/Home/End + IME guard).
  const tabButtons = elements(field(components.replay_tabs_event(), "tree")).filter(
    element => tagName(field(element, "name")) === "button"
  );
  assert.equal(tabButtons.length, 3, "comp-tabs must render one <button role=tab> per TabRoute");
  let focusedTabIndex = -1;
  const mockTabDoms = [0, 1, 2].map((idx) => ({
    matches: (sel) => sel === '[role="tab"]',
    focus() { focusedTabIndex = idx; },
    closest: (sel) => sel === '[role="tablist"]' ? mockTabListDom : null,
  }));
  const mockTabListDom = {
    children: {
      length: mockTabDoms.length,
      item: (idx) => mockTabDoms[idx] ?? null,
    },
  };
  const makeKeyEvent = (keyName, targetDom, isComposing = false) => {
    let prevented = false;
    const ev = core._$n__PCT__$M_(RespoEvent, ...RespoEvent.fields.flatMap((name) => {
      const tag = typeof name === "string" ? core.newTag(name) : name;
      const key = typeof name === "string" ? name : name.value;
      if (key === "type") return [tag, core.newTag("keydown")];
      if (key === "key") return [tag, keyName];
      if (key === "is-composing?") return [tag, isComposing];
      if (key === "original-event") return [tag, { target: targetDom, preventDefault() { prevented = true; } }];
      return [tag, null];
    }));
    return { ev, wasPrevented: () => prevented };
  };
  {
    const tab0Keydown = field(tabButtons[0], "event").get(core.newTag("keydown"));
    const composing = makeKeyEvent("ArrowRight", mockTabDoms[0], true);
    const composingDispatched = [];
    tab0Keydown(composing.ev, (v) => composingDispatched.push(v));
    assert.deepEqual(composingDispatched, [], "comp-tabs must ignore keydown during IME composition");
    assert.equal(composing.wasPrevented(), false);

    const right = makeKeyEvent("ArrowRight", mockTabDoms[0], false);
    const rightDispatched = [];
    tab0Keydown(right.ev, (v) => rightDispatched.push(v));
    assert.deepEqual(rightDispatched, ["b"], "ArrowRight from tab 0 must activate tab 1");
    assert.equal(focusedTabIndex, 1, "ArrowRight must focus tab button 1");
    assert.equal(right.wasPrevented(), true);

    const leftWrap = makeKeyEvent("ArrowLeft", mockTabDoms[0], false);
    const leftDispatched = [];
    tab0Keydown(leftWrap.ev, (v) => leftDispatched.push(v));
    assert.deepEqual(leftDispatched, ["c"], "ArrowLeft from tab 0 must wrap to last tab");
    assert.equal(focusedTabIndex, 2);

    const endKey = makeKeyEvent("End", mockTabDoms[0], false);
    const endDispatched = [];
    tab0Keydown(endKey.ev, (v) => endDispatched.push(v));
    assert.deepEqual(endDispatched, ["c"], "End key must jump to last tab");

    const tab2Keydown = field(tabButtons[2], "event").get(core.newTag("keydown"));
    const homeKey = makeKeyEvent("Home", mockTabDoms[2], false);
    const homeDispatched = [];
    tab2Keydown(homeKey.ev, (v) => homeDispatched.push(v));
    assert.deepEqual(homeDispatched, ["a"], "Home key must jump to first tab");
    assert.equal(focusedTabIndex, 0);
  }

  // Verify comp-dropdown keyboard navigation skips disabled menuitems and ignores IME composition.
  {
    const dropdownEls = elements(field(components.replay_dropdown_event(), "tree"));
    const anchorEl = dropdownEls[0];
    const dropdownKeydown = field(anchorEl, "event").get(core.newTag("keydown"));
    assert.equal(typeof dropdownKeydown, "function", "open comp-dropdown must attach keydown navigation handler");
    let focusedMenuKey = null;
    const mockMenuItems = [
      { key: "rename", disabled: false },
      { key: "archive", disabled: true },
      { key: "delete", disabled: false },
    ].map((item) => ({
      matches: (sel) => sel === '[role="menuitem"]:not([disabled])' ? !item.disabled : false,
      contains: () => false,
      focus() { focusedMenuKey = item.key; },
      closest: (sel) => sel === '[data-name="dropdown-anchor"]' ? mockDropdownAnchor : null,
    }));
    const mockMenuDom = {
      children: {
        length: mockMenuItems.length,
        item: (idx) => mockMenuItems[idx] ?? null,
      },
    };
    const mockDropdownAnchor = {
      closest: (sel) => sel === '[data-name="dropdown-anchor"]' ? mockDropdownAnchor : null,
      querySelector: (sel) => sel === '[role="menu"]' ? mockMenuDom : null,
    };
    dropdownKeydown(makeKeyEvent("ArrowDown", mockDropdownAnchor, true).ev, () => {});
    assert.equal(focusedMenuKey, null, "comp-dropdown must ignore keydown during IME composition");
    dropdownKeydown(makeKeyEvent("ArrowDown", mockDropdownAnchor, false).ev, () => {});
    assert.equal(focusedMenuKey, "rename", "ArrowDown from trigger must focus first enabled menuitem");
    dropdownKeydown(makeKeyEvent("ArrowDown", mockMenuItems[0], false).ev, () => {});
    assert.equal(focusedMenuKey, "delete", "ArrowDown must skip disabled Archive menuitem and focus Delete");
    dropdownKeydown(makeKeyEvent("ArrowUp", mockMenuItems[2], false).ev, () => {});
    assert.equal(focusedMenuKey, "rename", "ArrowUp from Delete must skip disabled Archive and focus Rename");
  }

  // Verify unknown variant/placement/date fallbacks emit console.warn diagnostics instead of failing silently.
  {
    const warnings = [];
    const origWarn = console.warn;
    console.warn = (...args) => { warnings.push(args.join(" ")); };
    try {
      components.replay_unknown_fallbacks();
    } finally {
      console.warn = origWarn;
    }
    for (const expected of [
      "comp-button received unknown :kind :bogus-kind",
      "comp-alert received unknown :kind :danger",
      "comp-tag received unknown :kind :bogus-tag",
      "comp-badge received unknown :kind :bogus-badge",
      "comp-avatar received unknown :size :huge",
      "comp-drawer received unknown :placement :upwards",
      "comp-popover received unknown :placement :center",
      "comp-dropdown received unknown :placement :diagonal",
      "comp-toast-list received unknown :placement :middle",
      "comp-toast-list item received unknown :kind :fatal",
      "comp-tooltip received unknown :placement :sideways",
      "comp-skeleton received unknown :kind :hexagon",
      "comp-segmented",
      "comp-sheet",
      "comp-time received invalid time string",
    ]) {
      assert.ok(
        warnings.some((w) => w.includes("[respo-ui]") && w.includes(expected)),
        `Expected console.warn containing "${expected}", got:\n${warnings.join("\n")}`
      );
    }
  }

  // Verify modern CSS tokens (color-scheme, system_dark_theme, scrollbar-width: thin, prefers-reduced-motion).
  {
    const tokensMod = await import(pathToFileURL(path.join(output, "respo-ui.tokens.mjs")).href);
    const respoCssMod = await import(pathToFileURL(path.join(output, "respo.css.mjs")).href);
    assert.equal(typeof tokensMod.system_dark_theme, "string");
    assert.ok(tokensMod.system_dark_theme.includes("system-dark-theme"));
    const allCss = core.listToArray(core.deref(respoCssMod._$starstyle_list_in_nodejs)).join("\n");
    assert.ok(allCss.includes("color-scheme:light;"), "theme :root must declare color-scheme: light");
    assert.ok(allCss.includes("color-scheme:dark;"), "dark-theme/system-dark-theme must declare color-scheme: dark");
    assert.ok(allCss.includes("@media (prefers-color-scheme: dark)"), "system-dark-theme must emit @media (prefers-color-scheme: dark)");
    assert.ok(allCss.includes("scrollbar-width:thin;"), "preset must emit standard scrollbar-width: thin");
    assert.ok(allCss.includes("@media (prefers-reduced-motion: reduce)"), "styles must emit @media (prefers-reduced-motion: reduce)");
  }

  // Verify HTML Popover API top-layer effect (graceful fallback when unsupported + showPopover/hidePopover lifecycle).
  {
    const mockPopoverDom = {
      open: false,
      showCalls: 0,
      hideCalls: 0,
      showPopover() { this.open = true; this.showCalls += 1; },
      hidePopover() { this.open = false; this.hideCalls += 1; },
      togglePopover() { this.open = !this.open; },
    };
    const openPopEffect = components.effect_popover_layer(true);
    const closePopEffect = components.effect_popover_layer(false);
    const makeEffectParams = (action) => core._$n__PCT__$M_(EffectParams,
      core.newTag("action"), core.newTag(action), core.newTag("target"), mockPopoverDom, core.newTag("at-place?"), false);
    // In Node without HTMLElement.prototype.showPopover, effect must gracefully no-op.
    field(openPopEffect, "method")(field(openPopEffect, "args"), makeEffectParams("mount"));
    assert.equal(mockPopoverDom.showCalls, 0, "effect_popover_layer must no-op when Popover API is unsupported");
    // When HTMLElement.prototype.showPopover exists, effect must call showPopover / hidePopover.
    const origHtmlElement = globalThis.HTMLElement;
    globalThis.HTMLElement = { prototype: { showPopover() {}, hidePopover() {} } };
    try {
      field(openPopEffect, "method")(field(openPopEffect, "args"), makeEffectParams("mount"));
      assert.equal(mockPopoverDom.open, true, "effect_popover_layer(true) must call showPopover() on mount");
      assert.equal(mockPopoverDom.showCalls, 1);
      field(closePopEffect, "method")(field(closePopEffect, "args"), makeEffectParams("update"));
      assert.equal(mockPopoverDom.open, false, "effect_popover_layer(false) must call hidePopover() on update");
      assert.equal(mockPopoverDom.hideCalls, 1);
      field(openPopEffect, "method")(field(openPopEffect, "args"), makeEffectParams("mount"));
      field(openPopEffect, "method")(field(openPopEffect, "args"), makeEffectParams("unmount"));
      assert.equal(mockPopoverDom.open, false, "effect_popover_layer must call hidePopover() on unmount");
      assert.equal(mockPopoverDom.hideCalls, 2);
    } finally {
      if (origHtmlElement === undefined) delete globalThis.HTMLElement;
      else globalThis.HTMLElement = origHtmlElement;
    }
  }

  // Verify comp-combobox keyboard navigation (IME guard, Enter select, clear button).
  {
    const comboboxEls = elements(field(components.replay_combobox_event(), "tree"));
    const inputEl = comboboxEls.find(el => tagName(field(el, "name")) === "input");
    assert.ok(inputEl, "comp-combobox must render an input[role=combobox]");
    const keydown = field(inputEl, "event").get(core.newTag("keydown"));
    assert.equal(typeof keydown, "function", "comp-combobox input must attach a keydown handler");
    keydown(makeKeyEvent("Enter", {}, true).ev, () => {});
    assert.equal(components.replay_combobox_selected(), "", "comp-combobox must ignore Enter during IME composition");
    keydown(makeKeyEvent("Enter", {}, false).ev, () => {});
    assert.equal(components.replay_combobox_selected(), "ts", "comp-combobox Enter must select highlighted item");
    const clearBtn = comboboxEls.find(el => {
      if (tagName(field(el, "name")) !== "button") return false;
      const attrs = core.listToArray(field(el, "attrs"));
      return attrs.some(([k, v]) => tagName(k) === "data-name" && v === "combobox-clear");
    });
    assert.ok(clearBtn, "clearable comp-combobox must render clear button");
    field(clearBtn, "event").get(core.newTag("click"))(respoEvent("{}"), () => {});
    assert.equal(components.replay_combobox_selected(), "", "comp-combobox clear button must reset selection");
  }

  // Verify comp-command-palette <dialog>, IME guard, Enter select + close, Escape close.
  {
    const paletteEls = elements(field(components.replay_command_palette_event(), "tree"));
    const dialogEl = paletteEls.find(el => tagName(field(el, "name")) === "dialog");
    assert.ok(dialogEl, "comp-command-palette must render a native <dialog> root");
    const inputEl = paletteEls.find(el => tagName(field(el, "name")) === "input");
    assert.ok(inputEl, "comp-command-palette must render its search input");
    const keydown = field(inputEl, "event").get(core.newTag("keydown"));
    assert.equal(typeof keydown, "function", "comp-command-palette input must attach a keydown handler");
    keydown(makeKeyEvent("Enter", {}, true).ev, () => {});
    assert.deepEqual(core.listToArray(components.replay_palette_stats()), ["", "0"],
      "comp-command-palette must ignore Enter during IME composition");
    keydown(makeKeyEvent("Enter", {}, false).ev, () => {});
    assert.deepEqual(core.listToArray(components.replay_palette_stats()), ["new-file", "1"],
      "comp-command-palette Enter must select active command and close");
    keydown(makeKeyEvent("Escape", {}, false).ev, () => {});
    assert.deepEqual(core.listToArray(components.replay_palette_stats()), ["new-file", "2"],
      "comp-command-palette Escape must close");
  }

  // Verify comp-segmented keyboard navigation (ArrowRight/ArrowLeft/Home/End) & IME isComposing guard.
  {
    const segEls = elements(field(components.replay_segmented_event(), "tree"));
    const segButtons = segEls.filter((el) => tagName(field(el, "name")) === "button");
    assert.equal(segButtons.length, 3, "comp-segmented must render one button per option");
    const mockSegDoms = [0, 1, 2].map(() => ({
      matches: () => true,
      focus() {},
      closest: () => mockSegGroupDom,
    }));
    const mockSegGroupDom = {
      children: {
        length: mockSegDoms.length,
        item: (idx) => mockSegDoms[idx] ?? null,
      },
      querySelectorAll: () => mockSegDoms,
    };
    const seg0Keydown = field(segButtons[0], "event").get(core.newTag("keydown"))
      ?? field(segEls[0], "event").get(core.newTag("keydown"));
    assert.equal(typeof seg0Keydown, "function", "comp-segmented must attach a keydown handler");

    const composing = makeKeyEvent("ArrowRight", mockSegDoms[0], true);
    const composingDispatched = [];
    seg0Keydown(composing.ev, (v) => composingDispatched.push(v));
    assert.deepEqual(composingDispatched, [], "comp-segmented must ignore keydown during IME composition");

    const right = makeKeyEvent("ArrowRight", mockSegDoms[0], false);
    const rightDispatched = [];
    seg0Keydown(right.ev, (v) => rightDispatched.push(v));
    assert.deepEqual(rightDispatched, ["b"], "comp-segmented ArrowRight from index 0 must select index 1");

    const leftWrap = makeKeyEvent("ArrowLeft", mockSegDoms[0], false);
    const leftDispatched = [];
    seg0Keydown(leftWrap.ev, (v) => leftDispatched.push(v));
    assert.deepEqual(leftDispatched, ["c"], "comp-segmented ArrowLeft from index 0 must wrap to last option");

    const endKey = makeKeyEvent("End", mockSegDoms[0], false);
    const endDispatched = [];
    seg0Keydown(endKey.ev, (v) => endDispatched.push(v));
    assert.deepEqual(endDispatched, ["c"], "comp-segmented End key must jump to last option");

    const seg2Keydown = field(segButtons[2], "event").get(core.newTag("keydown")) ?? seg0Keydown;
    const homeKey = makeKeyEvent("Home", mockSegDoms[2], false);
    const homeDispatched = [];
    seg2Keydown(homeKey.ev, (v) => homeDispatched.push(v));
    assert.deepEqual(homeDispatched, ["a"], "comp-segmented Home key must jump to first option");
  }

  // Verify comp-sheet <dialog> lifecycle (:open? true and :open? false).
  {
    const openSheetDialog = elements(field(components.replay_sheet_open(), "tree")).find(
      (el) => tagName(field(el, "name")) === "dialog"
    );
    assert.ok(openSheetDialog, "comp-sheet (:open? true) must render a native <dialog> element");
    const closedSheetEls = elements(field(components.replay_sheet_closed(), "tree"));
    assert.ok(closedSheetEls.length >= 1, "comp-sheet (:open? false) must render a valid element tree");
  }

  console.log(`Generated JS replay passed: ${listed.selected}/${listed.selected} attached ASTs, ${scenarios.length} skeleton scenarios, ${routes.length} showcase routes (light/dark/zh), ${componentIds.length} components, Stage 2 guards and host-event boundaries`);
} finally {
  assert.deepEqual(readFileSync(path.join(root, "calcit.cirru")), original, "Canonical Snapshot changed during replay");
  // This uniquely created child contains only this run's copied Snapshot and output.
  rmSync(scratch, { recursive: true, force: true });
}
