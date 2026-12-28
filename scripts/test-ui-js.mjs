import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { copyFileSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, symlinkSync } from "node:fs";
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
  const routes = ["index", "design", "layouts", "widgets", "fonts", "components", "utils"];
  // Every exported component needs a card on the overview and its own page.
  const categoryTitles = ["Form controls", "Navigation", "Disclosure and hints", "Feedback", "Data display", "Code and utilities"];
  const componentIds = ["button", "input", "textarea", "select", "checkbox", "switch", "radio-group", "field", "tabs", "breadcrumb",
    "pagination", "steps", "sticky-bar", "back-top", "collapse", "tooltip", "kbd", "alert", "progress", "spinner", "skeleton", "empty", "badge", "card", "avatar",
    "tag", "attributes", "divider", "time", "cirru-snippet", "snippet", "copy", "close", "placeholder", "catoptric-text"];
  const designSections = ["color", "typography", "spacing", "shape", "sizing", "elevation", "motion", "conventions", "usage"];
  const pageScenarios = routes.flatMap((route) => [["println", `|Showcase route: ${route}`], ["let", [["html", ["respo.render.html/make-string", ["comp-container",
    ["respo-ui.schema/Store", ":router", ["respo-router.parser/parse-address-typed", `|/${route}.html`, "respo-ui.router/dict"], ":states", ["{}"]]]]]],
    ["assert", [".includes?", "html", "|Respo UI"], `|Showcase route ${route} must render`],
    ...(route === "components" ? [...categoryTitles, ...componentIds.map((id) => `>comp-${id}<`), 'id="component-search"', `>${componentIds.length} components<`].map((text) =>
      ["assert", [".includes?", "html", `|${text}`], `|Missing component showcase section: ${text}`]) : []),
    ...(route === "design" ? designSections.map((id) => `id="design-${id}"`).map((text) =>
      ["assert", [".includes?", "html", `|${text}`], `|Missing design system section: ${text}`]) : []),
  ]]);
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
      "quote $ Fn (-> respo.schema/Component)"]);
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
    "quote $ Fn TestScrollCarrier (-> respo.schema/Component)"]);
  calls.push(["respo-ui.comp/replay-back-top-carrier"]);
  const entry = "respo-ui.util/replay-all-attached";
  operations.push(["edit", "def", entry, "--input-format", "json-ast", "--code",
    JSON.stringify(["defn", "replay-all-attached", [], ...calls, "&unit"])]);
  operations.push(["edit", "schema", entry, "--input-format", "cirru", "--code",
    "quote $ Fn (-> Unit) (:features :io :state)"]);
  operations.push(["config", "set", "init-fn", entry]);
  operations.push(["config", "set", "reload-fn", entry]);
  const code = JSON.stringify(operations);
  const preview = JSON.parse(run(snapshot, "edit", "transaction", "--code", code, "--dry-run", "--format", "json"));
  run(snapshot, "edit", "transaction", "--code", code, "--expect-revision", preview.scoped_revision, "--format", "json");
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
  const select = eventHandler("select", "select", "change");
  for (const [input, expected] of [["{}", ""], ["{} (:value nil)", ""], ["{} (:value false)", "false"],
    ["{} (:value 0)", "0"], ["{} (:value |)", ""], ["{} (:value |中文😀)", "中文😀"]]) {
    const dispatched = [];
    assert.equal(select(respoEvent(input), value => { dispatched.push(value); }), undefined);
    assert.deepEqual(dispatched, [expected], `select: ${input}`);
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
  assert.throws(() => select(respoEvent("{} (:value |a)"), () => { throw failure; }), error => error === failure);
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
  console.log(`Generated JS replay passed: ${listed.selected}/${listed.selected} attached ASTs, ${scenarios.length} skeleton scenarios, ${routes.length} showcase routes and checked/value host-event boundaries`);
} finally {
  assert.deepEqual(readFileSync(path.join(root, "calcit.cirru")), original, "Canonical Snapshot changed during replay");
  // This uniquely created child contains only this run's copied Snapshot and output.
  rmSync(scratch, { recursive: true, force: true });
}
