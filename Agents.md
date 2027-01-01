# Agent notes

Respo UI is a Calcit module of typed Respo components (`respo-ui.comp`), their
option structs (`respo-ui.schema`), and static CSS classes (`respo-ui.css`). The
showcase site lives in `respo-ui.comp.*-page`, `respo-ui.comp.components`, and
`respo-ui.comp.home`.

Before editing, read the current language, Respo, and AI-native UI guidance instead of relying
on memory:

- [llms.txt](llms.txt) — generated machine-readable index of all 52 components, option structs, semantic tokens, and CSS helpers (`yarn gen:llms`).
- [llms/recipes.md](llms/recipes.md) — copy-paste Calcit/Respo blueprints (L0–L3 app shell, settings page, mobile-stackable data table + `comp-sheet`, and guardrails checklist).
- Interactive AI Guide at `#/ai.html` in the live showcase site.

```bash
calcit docs agents --full
calcit docs read upgrade --full
calcit docs remote-libs readme respo.calcit --file docs/Respo-Agent.md --full
```

## Editing the snapshot

- `calcit.cirru` is the only source; do not use or add `compact.cirru`.
- Change definitions with `calcit edit def|schema|doc|examples|add-test`, then
  run `calcit calcit.cirru edit format`. Put multi-line input in
  `.calcit/snippets/` or pipe it through stdin.
- Inspect with `calcit query defs <ns>` and `calcit query def <ns>/<name>`.
- Use `calcit`, not the retired `cr` command.

## Component conventions

- Signature: positional data first, an `Option` of a named options struct last,
  for example `comp-badge (content options)`. Return `respo.schema/Component`.
- Options are `defstruct XOptions` in `respo-ui.schema` with every field an
  `Option`. Callers write only the fields they use; the constructor fills the
  rest with `Option :none`:
  `ButtonOptions :kind (Option :some :primary)`.
- Read a field with `respo-ui.schema/field-or options :field default`, or keep
  it as an Option with `respo-ui.schema/option-field options :field`. DOM props
  take that Option directly (none leaves the attribute out), and
  `respo-ui.schema/with-class-name` appends an optional `:class-name`. Do not
  turn the Option back into nil.
- Callbacks that dispatch take the value and `d!`, and the struct carries an
  `Op` generic: `:on-change (Fn (String, Fn (Op) -> Unit) -> Unit)`. Inside
  the DOM handler, give the `fn (e d!)` a single `hint-fn` contract,
  `hint-fn $ Fn respo.schema/RespoEvent (Fn Op (-> Unit)) (-> Unit)`.
  Read named fields directly (`:value e`); normalize or check the raw field for
  the callback's value contract, as the existing `respo-ui.comp/input-handler`
  does. Pass `d!` straight to the callback. RespoEvent is a nominal Struct,
  so do not annotate it as a Map or read it with `get`.
- Callers' inline callbacks also need a `hint-fn`; the strict workflow rejects
  an unannotated `fn` in a typed options field. When constructor pairs continue
  on the next line, start that line with `,` (`, :on-change $ Option :some ...`);
  a plain `:on-change $ ...` child line becomes a field access instead of a pair.
- Prefer native elements for behaviour: `<details>` for disclosure, radio inputs
  sharing `:name`, `role`/`aria-*` attributes for state.
- Reuse existing item structs (`SelectOption` serves both select and radio
  group) before adding new ones.
- Every component has its own page at `#/component/<id>`. A new component needs:
  a branch in `respo-ui.comp.components/component-demo`, whose `demo-example`
  macro renders the expressions live and shows the same expressions as Cirru
  code, so write short struct names (`ButtonOptions`, referred from
  `respo-ui.schema`) and wrap siblings in one `div` only when the layout needs it;
  a `ComponentDoc` in `respo-ui.comp.component-docs/component-docs` (title,
  group, signature, summary, positional arguments, structs shown in the API
  tables), placed next to the other docs of its group because the sidenav,
  the home cards and the previous/next pager all read that order; a `StructDoc`
  in `struct-docs` for any new options or item struct; and its id in
  `componentIds` in `scripts/test-ui-js.mjs`. The replay test renders every page
  and fails when `component-docs` is out of group order, a referenced struct has
  no `StructDoc`, or a `StructDoc` field list drifts from `respo-ui.schema`.
- The site shell lives in `respo-ui.comp.sidebar` (`comp-topbar`, `comp-sidenav`, and
  `component-groups`, the category ids and titles; `group-item-ids` lists a group's
  components from `component-docs`).
  The version shown there comes from `respo-ui.config/version`; bump it with `deps.cirru`.

## Styles

- Design tokens live in `respo-ui.tokens` and are documented in
  `docs/design-system.md` and on the site's Design system page. Read colors,
  sizes, radii, shadows and durations through `tokens/<name>` instead of
  writing `hsl` values or pixel literals. Add a token to `design-tokens` (the
  `:root` style and the page are generated from it) and give it a matching def.
- `defstyle` generates class names such as `style-badge__respo-ui_comp`, so
  never write another style's class name into a selector. Apply the class
  directly, or target children by attribute (`"|&:hover > [role=tooltip]"`).
- Use `|&&` to raise specificity when a modifier class must beat the base
  class's `:hover` rule.
- CSS values with spaces need a quoted string: `(:gap "|8px 16px")`.
- Numbers become pixels, so unitless values must be strings:
  `(:line-height |1.6)`, not `(:line-height 1.6)`.
- `max` and `min` take a list; use `&max` and `&min` for two numbers.

## Tests and examples

- Give every public component a `:doc` and one example. `docs/components.md`
  is generated from them by `node scripts/gen-components-doc.mjs`, and CI fails
  when the file is out of date. A new component also needs a section entry in
  that script.
- HTML rendering (`respo.render.html/make-string`) depends on the JS host:
  tag those tests `js-only`; `yarn test:js` replays them in generated JS.
  Pure helpers such as `pagination-pages` get untagged native tests.
- Strings containing `"` or spaces are written as `"|aria-label=\"Pick one\""`.
- SSR currently writes boolean props as `disabled="true"` / `disabled="false"`;
  assert on the exact text rather than on the attribute name.
- `scripts/test-ui-js.mjs` also calls real DOM event handlers in generated JS.
  When a component dispatches from a DOM event, add it to the event table there.

## Validation

Run the same steps as `.github/workflows/upload.yaml` before pushing:

```bash
caps --ci
yarn install --immutable
calcit calcit.cirru edit format
git diff --exit-code -- calcit.cirru
node scripts/gen-components-doc.mjs
git diff --exit-code -- docs/components.md
node scripts/gen-llms-txt.mjs
git diff --exit-code -- llms.txt
yarn lint:design:self-test
yarn lint:design
calcit calcit.cirru --check-only --all-defs
calcit fix --workflow strict --verify --format json | jq -e '.data.workflow.status == "passed" and .diagnostics == []'
calcit calcit.cirru test --exclude-tag js-only --require-match --summary-only
yarn test:js
calcit calcit.cirru analyze check-examples --ns respo-ui.schema
calcit calcit.cirru analyze check-examples --ns respo-ui.comp --js
calcit calcit.cirru analyze weak-types --only dynamic-method --format json | jq -e '.data.summary.findings == 0'
calcit docs check-md README.md --dep ./ --failures-only
calcit calcit.cirru js
```

`--check-only` alone misses type errors that the strict workflow reports, so
always run the strict step. For a visual check, `yarn vite build` and serve
`dist/` statically; the dev server can loop on symlinked `.calcit/modules`.
