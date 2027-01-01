# Respo UI Recipes for AI Agents

Copy-paste-ready Calcit + Respo blueprints using semantic tokens (`respo-ui.tokens/color-*`), typed option structs (`respo-ui.schema`), and Stage 2 guardrails.

> See also [llms.txt](../llms.txt) for the full component/token index and [docs/components.md](../docs/components.md) for per-component API examples.

---

## 1. L0–L3 Application Shell

Use `comp-app-shell` (L0) with `comp-page-header` (L1), `comp-tabs` (L1 view switcher), and `comp-sheet` (L3 detail overlay). Never nest tabs inside tabs or modals inside modals.

```cirru
ns app.comp.workspace $ :require
  respo.core :refer $ defcomp div <>
  respo-ui.css :as css
  respo-ui.comp :refer $ comp-app-shell comp-page-header comp-tabs comp-button comp-sheet
  respo-ui.schema :refer $ AppShellOptions PageHeaderOptions TabsOptions TabRoute ButtonOptions SheetOptions

defcomp comp-workspace (active-tab mobile-nav? sheet-open?)
  let
      nav $ div
        {} $ :class-name $ str-spaced css/column css/gap8
        comp-button "|Overview" None
        comp-button "|Settings" None
      header $ comp-page-header "|Workspace"
        Some $ PageHeaderOptions
          :eyebrow $ Some "|L1 Console"
          :description $ Some "|Manage projects and environments."
          :primary-action $ Some $ comp-button "|Inspect"
            Some $ ButtonOptions :kind (Some :primary)
      tabs $ comp-tabs
        assert-type (TabsOptions :selected (Some active-tab)) (TabsOptions String)
        []
          TabRoute :tab |projects |Projects
          TabRoute :tab |activity |Activity
        fn (item d!)
          match item
            (:tab val _label) (d! val)
      main $ div
        {} $ :class-name $ str-spaced css/column css/gap16
        , header tabs
        comp-sheet
          div ({}) (<> "|Detail drawer content")
          Some $ SheetOptions
            :open? $ Some sheet-open?
            :placement $ Some :right
            :title $ Some "|Details"
    comp-app-shell nav main
      Some $ AppShellOptions
        :mobile-open? $ Some mobile-nav?
        :nav-width $ Some "|220px"
```

---

## 2. Settings Page (`comp-setting-row` + `comp-segmented`)

Use `comp-setting-row` for clean horizontal label/control pairs that stack automatically on mobile (`< 640px`). Use `comp-segmented` when there are **2–5 mutually exclusive choices** (use `comp-select` for 6–15, `comp-combobox` for 15+).

```cirru
ns app.comp.settings $ :require
  respo.core :refer $ defcomp div
  respo-ui.css :as css
  respo-ui.comp :refer $ comp-page-header comp-setting-row comp-segmented comp-switch comp-divider
  respo-ui.schema :refer $ PageHeaderOptions SettingRowOptions SegmentedOptions SelectOption SwitchOptions

defcomp comp-settings-page (density auto-save?)
  div
    {} $ :class-name $ str-spaced css/column css/gap16
    comp-page-header "|Preferences"
      Some $ PageHeaderOptions
        :description $ Some "|Tune display density and editor behavior."
    comp-setting-row "|Density"
      comp-segmented
        []
          SelectOption :value |compact :label |Compact
          SelectOption :value |default :label |Default
          SelectOption :value |relaxed :label |Relaxed
        , density
        Some $ SegmentedOptions :aria-label (Some "|Display density")
      Some $ SettingRowOptions
        :description $ Some "|Adjust vertical rhythm across tables and lists."
    comp-divider None
    comp-setting-row "|Auto-save"
      comp-switch auto-save? None
      Some $ SettingRowOptions
        :description $ Some "|Persist snapshot edits automatically."
        :hint $ Some "|Recommended for local workflows."
```

---

## 3. Mobile-Stackable Data Table + `comp-sheet` Detail Drawer

Enable `:mobile-stack? (Some true)` on `TableOptions` so narrow viewports (`< 640px`) render each row as a labeled card via `data-label` attributes. Open a `comp-sheet` (desktop right drawer, mobile `85dvh` bottom sheet) for row details.

```cirru
ns app.comp.deployments $ :require
  respo.core :refer $ defcomp div <>
  respo-ui.css :as css
  respo-ui.comp :refer $ comp-table comp-tag comp-sheet
  respo-ui.schema :refer $ TableColumn TableOptions SheetOptions Content

defcomp comp-deployments (rows selected-row)
  let
      columns $ []
        TableColumn :key |name :title |Service
          :render $ fn (row)
            , row
        TableColumn :key |status :title |Status
          :render $ fn (_row)
            comp-tag :success |Healthy None
    div
      {} $ :class-name $ str-spaced css/column css/gap16
      comp-table columns rows
        Some $ TableOptions
          :striped? $ Some true
          :mobile-stack? $ Some true
          :aria-label $ Some "|Deployments"
      comp-sheet
        div ({}) (<> selected-row)
        Some $ SheetOptions
          :open? $ Some (not= selected-row |)
          :placement $ Some :right
          :title $ Some "|Deployment detail"
          :description $ Some "|Slides from right on desktop, rises as bottom sheet on mobile."
```

---

## 4. AI Guardrails Checklist

Before finishing any UI change in Calcit/Respo, verify every item:

- [ ] **No raw colors**: Zero `#hex`, `hsl(...)`, or `rgb(...)` literals in components; use `respo-ui.tokens/color-*`.
- [ ] **No raw palette tokens**: Never use `tokens/slate-*`, `tokens/gray-*`, `tokens/blue-*`, `tokens/red-*`, `tokens/green-*`, or `tokens/amber-*` in `respo-ui.comp`.
- [ ] **No forbidden nesting**: Never nest `comp-tabs` inside `comp-tabs`, never nest `comp-dialog` / `comp-drawer` / `comp-sheet` inside each other, and keep at most 2 sibling `comp-card` blocks per container.
- [ ] **Cardinality**: 2–5 options -> `comp-segmented`; 6–15 -> `comp-select`; 15+ -> `comp-combobox`.
- [ ] **Mobile-ready**: Use `comp-app-shell`, `comp-setting-row`, `comp-sheet`, and `TableOptions :mobile-stack? (Some true)`.
- [ ] **Run static checks**:
  ```bash
  yarn lint:design
  yarn lint:design:self-test
  yarn test:js
  ```
