# Design system

Every Respo UI component follows one set of tokens and rules. The live
reference is the **Design system** page of the showcase site
(`design.html`). It renders every token from the same data this document
describes.

## Tokens

Tokens are CSS custom properties named `--rui-*`. `respo-ui.tokens/theme`
declares all of them on `:root` when the namespace loads. Calcit code reads
them through one def per token, and each def returns a `var()` reference:

```cirru
ns app.comp.panel
  :require
    respo-ui.tokens :as tokens
    respo.css :refer $ defstyle

defstyle style-panel $ {}
  |& $ {} (:padding tokens/space-4) (:border-radius tokens/radius-lg)
    :background-color tokens/color-surface
    :border $ str "|1px solid " tokens/color-border
```

`respo-ui.tokens/design-tokens` lists every token with its group, default
value and usage note. The `:root` declarations and the design system page are
both generated from it, so add or change a token there.

| Group | Tokens | Rule |
| --- | --- | --- |
| Palette | `gray-0`…`gray-900`, `blue-*`, `green-*`, `amber-*`, `red-*` | Raw ramps. Components never read them directly. |
| Color | `color-text*`, `color-bg`, `color-surface*`, `color-border*`, `color-primary*`, `color-{info,success,warning,danger}{,-soft,-border,-text}`, `color-focus`, `color-overlay` | Semantic roles. Components read only these. |
| Font | `font-sans`, `font-mono`, `font-display` | The display font is for brand titles only. |
| Text | `text-xs` 12 · `sm` 13 · `md` 14 · `lg` 16 · `xl` 20 · `2xl` 24 · `3xl` 32; `leading-tight/normal/relaxed`; `weight-regular/medium/semibold` | Body and controls use `text-md`. |
| Space | `space-0-5` 2 · `1` 4 · `1-5` 6 · `2` 8 · `3` 12 · `4` 16 · `5` 20 · `6` 24 · `8` 32 · `10` 40 · `12` 48 · `16` 64 | 4px grid. |
| Radius | `radius-sm` 2 · `md` 3 · `lg` 5 · `full` | Micro-chamfered marks, controls, containers, pills. |
| Control | `control-sm/md/lg` 24/32/40 and `control-*-padding` 8/12/16 | Every interactive control uses these heights. |
| Shadow | `shadow-xs/sm/md/lg`, `focus-ring` | Only floating surfaces have shadows. |
| Motion | `duration-fast/normal/slow`, `ease` | Hover and press use `duration-fast`. |
| Layer | `z-dropdown`, `z-sticky`, `z-overlay`, `z-modal`, `z-tooltip` | Fixed stacking order. |

## Theming

Override the variables after the library styles load. A semantic token points
at a palette step, so changing one ramp re-colors every role that uses it:

```css
:root {
  --rui-blue-500: hsl(262 70% 56%);
  --rui-blue-600: hsl(262 64% 48%);
  --rui-radius-md: 3px;
}
```

## Component conventions

- **Sizes & micro-radius geometry.** Controls are `control-md` high with
  `control-md-padding` and `text-md`, so inputs, selects and buttons line up.
  `control-sm` (with `text-sm`) suits dense toolbars and table rows;
  `control-lg` (with `text-lg`) suits prominent actions. Corners stay crisp
  and architectural: tags, badges, chips and kbd use `radius-sm` (2px);
  controls and nav items use `radius-md` (3px); cards and panels use
  `radius-lg` (5px); `radius-full` is reserved for switches, dots and avatars.
- **States.** Every interactive element styles hover, active, `:focus-visible`
  and disabled. Focus adds `focus-ring` and never removes the outline without
  a replacement. Disabled uses `color-text-disabled` on `color-surface-muted`,
  `cursor: not-allowed` and has no hover style.
- **Intent & pale soft-tinted accents.** `:kind` is `:info`, `:success`,
  `:warning` or `:error`, mapped to the info, success, warning and danger
  tokens. Functional buttons (`button-primary`, `button-danger`), active
  navigation and soft surfaces prefer pale tinted fills (`color-*-soft` +
  `color-*-border` + `color-*-text`) over heavy dark solid blocks for poised,
  low-glare contrast. Solid fills (`color-*`) are reserved for small status
  indicators and progress bars.
- **Validation.** An invalid field has a `color-danger` border and
  `aria-invalid`, with a message in `color-danger-text` below it.
- **Spacing.** Inner padding and gaps use `space-*`. A component sets no outer
  margin; the parent layout (`css/stack`, `css/cluster`, `css/gap8`) spaces it.
- **Text.** Body and controls use `text-md` and `leading-normal`. Labels use
  `text-sm` and `weight-medium`. Captions use `text-xs` and `color-text-muted`.
  Titles use `weight-semibold`, not the display font.
- **Motion.** Animate only color, background, opacity and transform, with
  `duration-fast` and `ease`. Respect `prefers-reduced-motion` for anything
  larger.
- **Accessibility.** Text contrast is at least 4.5:1. Icon-only controls carry
  `aria-label`. Targets are at least 24px. State is exposed through aria
  attributes, not only through color.
- **Naming.** Options structs are `<Component>Options` in `respo-ui.schema`.
  Style defs are `style-<component>-<part>`. Components read colors, font
  sizes, radii, control heights, shadows and durations from `tokens/<name>` and
  contain no raw `hsl` values. Paddings and gaps stay on the 4px grid.

## Status

`respo-ui.core`, `respo-ui.css` and every `respo-ui.comp` component read
their colors, sizes and motion from the tokens. The replay test
(`npm run test:js`) fails when generated code reads a `--rui-*` variable that
`design-tokens` does not declare.
