
Respo UI for calcit-js
----

在 <a href="https://viewer.calcit-lang.org/?repo=Respo/respo-ui.calcit" target="_blank" rel="noopener noreferrer">Calcit Viewer</a> 中在线浏览 `calcit.cirru` 源码。

### 0.24.0 / AI 原生组件体系、深色模式、移动端触控适配与 Stage 2 设计护栏

配对 Calcit `>=0.80.9`、Respo `0.25.0`、Router `0.13.3` 和 JS-FFI `0.2.59`（100% 向后兼容 `0.23.0`）：

- **5 个 AI 优先组件与响应式升级（`respo-ui.schema` / `respo-ui.comp`）**：新增 `comp-segmented`（支持方向键与 IME `isComposing` 保护）、`comp-setting-row`、`comp-page-header`、`comp-sheet`（桌面侧边抽屉，`<640px` 自动 morph 为 `85dvh` 底部弹窗）与 `comp-app-shell`（桌面左侧内凹栏，`<760px` 滑出抽屉）；`comp-table` 新增 `:mobile-stack?` 窄屏卡片堆叠；`style-popover-panel`、`comp-dialog`、`comp-drawer`、`comp-sheet` 统一接入 `@starting-style` + `allow-discrete` 过渡动画，并对未知 `:size`/`:placement`、空列表及越界数值提供告警降级保护。
- **移动端与触控 CSS 平台能力（`respo-ui.tokens` / `respo-ui.core` / `respo-ui.css`）**：新增 `--rui-safe-bottom`、`@media (pointer: coarse)` 触控高度自动放大（`32/40/46px`）与 16px 防 iOS 聚焦缩放、`touch-action: manipulation`、`100dvh` 视口高度、`css/lazy-section` 与 `css/safe-bottom-bar`。
- **全量深色模式与 52 组件双语文档站**：支持首页与顶部栏 Light/Dark 主题切换（同步 `html[data-theme="dark"]` 与 `tokens/dark-theme`）；8 组全部 52 个组件与 46 个 Struct 文档完整上线并补齐中英文交互演示；新增中英文交互式 AI 指南页（`#/ai.html`，含 L0–L3 导航层级、基数选型矩阵、6 条硬性视觉护栏与实时演示）；[vite.config.mjs](vite.config.mjs) 启用 `manualChunks` 分包（单包 `< 500 kB`）。
- **AI 知识索引与 Stage 2 静态设计护栏**：新增 [`llms.txt`](llms.txt)（由 `yarn gen:llms` 从 `calcit.cirru` 确定性生成）与 [`llms/recipes.md`](llms/recipes.md) 蓝图手册；新增 `scripts/lint-ui-design.mjs`（`yarn lint:design` / `yarn lint:design:self-test`）接入 CI，强制拦截 `respo-ui.comp` 中的裸色值、原始色板 Token、禁止的 UI 嵌套反模式以及缺失文档/示例的组件。

### 0.23.0 / 中英文双语文档站、白底微圆角视觉升级与自绘动画 `comp-select`

配对 Calcit `>=0.80.9`、Respo `0.25.0`、Router `0.13.3` 和 JS-FFI `0.2.59`（100% 向后兼容 `0.22.0`）：

- **自绘顶层动画下拉选择（`comp-select`）**：替换浏览器原生 `<select>` 为自定义触发按钮与 Top-Layer `popover="auto"` 下拉菜单，结合独立实例 CSS Anchor Positioning（`--rui-select-*` + `flip-block, flip-inline`）与 `@starting-style` / `allow-discrete` 160ms 淡入淡出过渡动画，支持旋转箭头、选中勾选标记、禁用项防护、键盘导航与点击外部 / `Escape` 自动收起，保持 `(comp-select value items options)` 签名不变。
- **微圆角几何与柔和实心功能色阶（`respo-ui.tokens` / `respo-ui.core` / `respo-ui.css` / `respo-ui.comp`）**：全局圆角阶梯收紧为 `2px` / `3px` / `5px`（`999px` 仅用于头像、开关轨道、状态小红点与加载环）；优化中性灰与功能色阶并新增 `red-600` / `color-danger-hover`，主按钮与危险按钮采用清透柔和的实心蓝/珊瑚红填充搭配白色文字，默认按钮、Tag（禁止换行）、Snippet 复制按钮（默认浅灰 + 8px 内边距）、Badge、Pagination、Steps、Switch 与 Tooltip 全面统一视觉语言。
- **中英文双语文档站与样式件重构（`respo-ui.i18n`）**：顶部栏新增 `EN | 中文` 切换器，覆盖首页、设计系统（新增「白底层级与分区」实景工作台范式）、全部 37 个组件总览与详情页（支持中英文检索）、重构后的 Widgets（样式件与样式键）、Layouts、Fonts 与 Utils 页面，并补齐中文字体栈（`PingFang SC` / `Noto Sans SC`）与中文行高呼吸感。

### 0.20.0 / 原生 Popover API 顶层浮层、封闭 Enum 变体与高阶 SaaS 组件

配对 Calcit `>=0.80.8`、Respo `0.23.1`、Router `0.13.1` 和 JS-FFI `0.2.59`（100% 向后兼容 `0.19.0`）：

- **原生 HTML Popover API 顶层支持**：新增 `respo-ui.comp/effect-popover-layer`（检测 `js-ffi.browser/popover-supported?` 并管理 `popover-show!` / `popover-hide!` 挂载与卸载生命周期）；`comp-popover`、`comp-dropdown` 及受控模式（`:open?`）的 `comp-tooltip` 为浮层节点启用 `:popover |manual`，在不支持 Popover API 的旧浏览器、SSR 或测试环境下自动回退至 CSS 定位。
- **封闭名义 `defenum` 变体类型（`respo-ui.schema`）**：新增 `ButtonKind`（`button-kind->tag`）、`AlertKind`（`alert-kind->tag`）、`BadgeKind`（`badge-kind->tag`）、`AvatarSize`（`avatar-size->tag`）与 `OverlayPlacement`（`placement->tag`），在保留现有 `Option Tag` 选项字段完全兼容的同时，提供编译期穷尽校验的变体构造入口。
- **高阶 SaaS 组件**：
  - `comp-combobox`（`ComboboxItem` / `ComboboxOptions` / `default-combobox-options`）：支持 `role="combobox"`、`aria-expanded`、`aria-autocomplete="list"`、按 `:label` / `:value` / `:keywords` 大小写不敏感检索、`ArrowDown` / `ArrowUp` / `Enter` / `Escape` 键盘导航（含 IME 组合输入防护）、空状态提示与可选清除按钮。
  - `comp-command-palette`（`CommandItem` / `CommandPaletteOptions` / `default-command-palette-options`）：基于原生顶层 `<dialog>`（复用 `effect-dialog-modal`）与全局 `Cmd+K` / `Ctrl+K` 快捷键（`respo.hooks/use-keydown`），支持按 `:label` / `:group` / `:keywords` 实时过滤、键盘导航、快捷键徽章与 `:on-select` 分发。

### 0.19.0 / 原生 `<dialog>` 顶层模态、系统深色主题与无障碍增强

配对 Calcit `>=0.80.8`、Respo `0.22.1`、Router `0.13.0` 和 JS-FFI `0.2.59`：

- **原生 `<dialog>` 顶层模态框（`comp-dialog`）**：改用原生 `<dialog>` 元素与 `js-ffi.browser/dialog-show-modal!` / `dialog-close!` 管理顶层（Top Layer）展示、焦点捕获与受控 `:cancel` / 背景遮罩关闭。
- **语义化按钮与键盘无障碍**：`comp-tabs` 渲染 `role="tablist"` 与 `<button type="button" role="tab">`（支持 `ArrowLeft` / `ArrowRight` / `Home` / `End` 键盘导航并忽略 IME 组合输入）；`comp-copy`（切换至 `respo.hooks/write-clipboard-safe!`）与 `comp-close` 改为语义化 `<button>`；`comp-dropdown` 与 `comp-popover` 补齐触发器 `aria-haspopup` / `aria-expanded` 与菜单项上下方向键导航；`comp-switch`、`comp-progress`、`comp-input`（`InputOptions` 新增可选 `:invalid?`、`:read-only?`、`:name`、`:aria-label`、`:aria-describedby`）与 `comp-field`（支持 `:for` / `:html-for`）补齐 WAI-ARIA 状态属性。
- **现代 CSS Token 与动效偏好**：`respo-ui.tokens/theme` 与 `dark-theme` 分别声明 `color-scheme: light` / `dark`，并导出 `system-dark-theme`（基于 `@media (prefers-color-scheme: dark)` 自动跟随系统深色模式）；`respo-ui.css/preset`、`comp-spinner`、`comp-skeleton` 补齐标准 `scrollbar-width: thin` 与 `@media (prefers-reduced-motion: reduce)`。
- **可观测性诊断**：组件未知 `:kind` / `:size` / `:placement` 回退、`comp-time` 非法日期（且 `dayjs.extend(isToday)` 收敛为单次初始化）及 `respo-ui.util/tab-echo!` 弹窗拦截均通过 `respo.schema/warn-log!` 输出明确告警；`respo-ui.util` 新增导出拼写修正后的 `sanitize-html-text`（保留 `santinize-html-text` 兼容别名）。

### 0.17.0 / Respo 0.21.0 与 Scrollable 组件

配对 Calcit `>=0.80.1`、Respo `0.21.0`、Router `0.12.42` 和 JS-FFI `0.2.55`。在 `respo-ui.comp` 中新增面向 `respo.hooks/Scrollable` 多态约束的可复用滚动组件 `comp-sticky-bar`（吸顶容器，滚动越过阈值后自动激活底边框与阴影）与 `comp-back-top`（滚动后显示无障碍返回顶部按钮并触发 `.scroll-to-top!`，顶部保持占位 `span`），演示站容器与组件检索改用 `respo.hooks/bind-states-op`、`use-state` 和 `use-scroll`。原有 `respo-ui.core`、`respo-ui.css`、`respo-ui.comp` 和 `respo-ui.schema` 导出保持兼容。

### 0.16.15 候选 / Calcit 0.62.0-alpha.6

配对 Calcit / `@calcit/procs` 0.62.0-alpha.6、Respo 0.20.13、Router 0.12.29 和 JS-FFI 0.2.44。`AttributeItem` 改用 nominal struct 构造，JS FFI 边界使用 `js-nullish->option` 与 typed JS FFI。升级后重新安装依赖并生成 JS。正式 tag 发布前为候选。

### 0.16.14 候选 / Calcit 0.61.0

配对 Calcit / `@calcit/procs` 0.61.0、Respo 0.20.9、Router 0.12.26 和 JS-FFI 0.2.36。升级后重新安装依赖并生成 JS；组件 API、反射边界与样式保持不变。正式 tag 发布前为候选。

### 0.16.12 候选 / Calcit 0.57.0

配对 Calcit / `@calcit/procs` 0.57.0、Respo 0.20.7、Router 0.12.24 和 JS-FFI 0.2.34。升级后统一依赖图、重新安装依赖并生成 JS；组件 API、反射边界与样式保持不变。正式 tag 发布前为候选。

### 0.16.11 候选 / Calcit 0.53.0

配对正式 Calcit / `@calcit/procs` 0.53.0、Respo 0.20.5、Router 0.12.23 和 JS-FFI 0.2.31。升级后统一依赖图、重新安装依赖并生成 JS；组件 API、反射边界与样式保持不变。正式 tag 发布前为候选。

### 0.16.10 / Calcit 0.52.0

配对正式 Calcit / `@calcit/procs` 0.52.0、Respo 0.20.4、Router 0.12.22 和 JS-FFI 0.2.30。升级后统一依赖图、重新安装依赖并生成 JS；组件 API、反射边界与样式保持不变。

### 0.16.9 / Calcit 0.52.0

配对正式 Calcit / `@calcit/procs` 0.52.0，使用已发布的 Respo 0.20.3、Router 0.12.21 和 JS-FFI 0.2.29。升级后重新安装依赖并生成 JS；组件 API、反射边界与样式保持不变。

### 0.16.8 候选 / Calcit 0.51.0

配对正式 Calcit / `@calcit/procs` 0.51.0、Respo 0.20.2、Router 0.12.20 和 JS-FFI 0.2.27。升级后重新安装依赖并生成 JS；属性组件继续接受异构值，其反射边界保留。

### 0.16.7 候选 / Calcit 0.47.0

配对正式 Calcit / `@calcit/procs` 0.47.0、Respo 0.20.1、Router 0.12.19 与 JS-FFI 0.2.26；重新安装依赖并生成 JS。清理 `comp-card` 与 `comp-attributes` 中的非空标题检查，并将 `comp-tag` 收敛到 `Content` union，组件公开 API 与样式保持不变。

### 0.16.6 候选 / Calcit 0.46.0

配对正式 Calcit / `@calcit/procs` 0.46.0、Respo 0.20.0、Router 0.12.18 与 JS-FFI 0.2.26；重新安装依赖并生成 JS。页签开放值比较保持原有语义，正式 tag 发布后再升级。

### 0.16.5 候选 / Calcit 0.45.1

配套正式 Router 0.12.17、Respo 0.19.18、Calcit 及 `@calcit/procs` 0.45.1。更新后请重新安装依赖并生成 JS；页签高亮保持原有方向判断。正式标签发布前请勿将候选当作已发布版本。

### 0.16.3：对齐正式依赖

重新安装依赖并生成 JS；配对 Calcit 0.44.0、Router 0.12.15、Respo 0.19.16 和 JS-FFI 0.2.23。组件 API、样式和演示行为不变；请在正式 tag 发布后升级。

### 0.16.2：对齐正式依赖

重新安装依赖并生成 JS；配对 Calcit 0.44.0、Router 0.12.14、Respo 0.19.15 和 JS-FFI 0.2.22。组件 API、样式和演示行为不变；正式 tag 发布前为候选。

### 0.16.1：对齐正式依赖

重新安装依赖并生成 JS；配对 Calcit 0.44.0、Router 0.12.13、Respo 0.19.14 和 JS-FFI 0.2.20。组件 API、样式和演示行为不变；正式 tag 发布前此版本为候选。

### 0.16.0：演示站使用具名路由

升级时请配对 Calcit 0.44.0、Router 0.12.12、Respo 0.19.13 和 JS-FFI 0.2.19，重新安装依赖并生成 JS。演示站的 `Store.router` 和 `Op :router/route` 现在使用 `ParsedRouter`；直接构造这些演示类型的调用方需要迁移。`route-from-router` 的参数改为旧 `Router` 本身；具名路由使用 `route-from-parsed`。组件 API 和样式未改。

### 0.15.7：对齐正式依赖

请配对 Calcit 0.44.0、Respo 0.19.13、Router 0.12.11 与 JS-FFI 0.2.19 后重新安装并生成 JS；组件行为和 API 不变。

### 0.15.6：Calcit 0.44.0

请配对 Calcit CLI 与 `@calcit/procs` 0.44.0、Respo 0.19.12 和 Router 0.12.10 后重新生成 JS。输入框和文本域的 `:on-input` 收到 RespoEvent，分发回调与 `:on-change` 使用同一个应用 Op。原事件载荷和回调优先级保持。

组件索引从 Respo 状态边界读取 String 搜索词和具名 CoordKey 路径，再用应用 Op 更新搜索状态。

### 历史 0.15.2：Calcit 0.37.0

CLI / `@calcit/procs` 配对正式 **0.37.0**，依赖升到 Respo **0.19.5**、Router **0.12.2**、JS-FFI **0.2.13**（与 Respo 0.19.5 一致；0.36.0 候选未打 tag，直接并入本版）；tests 里的复合类型去掉 quote，Message 源码夹具改指向 0.37 候选提交（0.3.1 把 `:dispatch-op` 绑到 `Dynamic`，0.37 不再接受）。

### 历史 0.15.1：使用者影响

CLI / `@calcit/procs` 配对正式 **0.35.1**，Respo **0.19.4**、Router **0.12.1** 和 JS-FFI **0.2.13** 须统一精确依赖图并重新生成 JS；正式 tag 发布前仍为候选。

本 patch 除同步 Demo 展示版本和首页快速入门工具链文本外，不改组件、Options、样式/内容 union、泛型 `merge-styles`、回调和 HUD。原完整 strict、公开定义、附带测试、真实事件 JS 回放、Message 源码夹具、文档生成检查与 COS 内置 verify 保留。两个独立样式 Map 的泛型推断限制继续跟踪 #2608，本次不放宽类型；本轮验收结果以 PR 为准，不沿用历史版本数字。

### 历史 0.15.0：Calcit 0.35.0 与样式泛型

使用者注意：须同步正式 Calcit CLI / `@calcit/procs` **0.35.0**、Respo **0.19.3**、Router **0.12.0** 与 JS-FFI **0.2.12** 后重新生成 JS。以上三个依赖已发布并通过 Caps strict 安装与工具链验证，临时候选链接已移除；该版本的正式发布状态以对应 Git tag 为准。

`merge-styles` 现在以同一泛型 V 关联两个 `Map Tag V` 和返回值，删除三个无必要的 Dynamic；调用方已经声明的 `StyleValue` / `InlineStyleValue` union 因而保留到结果，不再被擦除。若两个独立 Map 分别推断为 String、Number 等不同值类型，需要先声明共同的有限 CSS union，再合并。此类型要求可能使旧调用不能直接编译，因此发布 minor；运行时仍是原有的覆盖合并，不改样式优先级或缺省行为。已知内部 CSS 字面量可使用静态受检的类型标注；外部原始数据仍需在入口解码，不能用强转代替检查。

泛型实参顺序对推断的影响已提供无依赖最小复现，见 [Calcit #2608](https://github.com/calcit-lang/calcit/issues/2608)；本候选保留显式共同 union，不放宽为 Dynamic 等待上游优化。

Demo 的九条路由规则跟随 Router 改为 `RouteRule` 构造器，路径和参数 Tag 保持；控件回调、Option、样式 union 与页面 `hud!` 错误提示保留。原类型门禁、全部测试、Message 消费者夹具及 COS action 内置 verify 保持。

### 0.14.1 候选：统一 Respo 0.19.2 正式图

使用者需同步正式 Calcit / `@calcit/procs` **0.34.2**、Respo **0.19.2**、Router **0.11.2** 与 JS-FFI **0.2.10** 的精确依赖图，再重新生成 JS。本 patch 保留 0.14.0 的全部组件、Options、有限样式 union 和 RespoEvent 回调合同；协调宿主依赖和展示版本号，并迁移下述旧间距写法，不扩大 Dynamic 或改变控件交互。

Fonts、Widgets 和侧栏共 17 处旧 `=<` 改为 `space-x`，按原合同保留非 nil 宽度优先：`=< 0 16` 实际渲染宽度 0，因此迁为 `space-x 0`，不猜测改成高度 16。三个页面除 spacer 的组件标签外，布局、样式与内容保持；不借迁移调整间距。

Router 0.11.2 是已发布 0.11.1 的 0.34.2 维护补丁，不包含 Router main 要求 0.34.3 的 RouteRule 参数收紧。以上精确正式 tag 已严格安装并核对工具链；不使用 main/hash 或本地 module 链接冒充正式依赖。原完整 strict、附带断言、所有页面与真实事件的 JS 回放、Message 源码夹具、文档和 COS action 内置 verify 保留；本候选发布状态以精确提交 CI、评审及正式 tag 为准。

### Usages

Find details in https://ui.respo-mvc.org/ .

```css
@import url(cirru-color/assets/cirru.css);
```

### 0.14.0 / Calcit 0.34.2

使用者需同步 Calcit CLI / `@calcit/procs` 0.34.2、Respo 0.19.1、Router 0.11.1 和 JS-FFI 0.2.10 的精确正式依赖图，再生成 JS。0.13 的 RespoEvent、Router struct 和有限内容 union 合同保持，已有控件的 String / Bool 值回调不变；页面错误提示 `hud!` 保留。上述依赖均已正式发布并通过 Caps 严格安装。UI 0.14.0 的发行状态以正式 Git tag 为准；tag 只在原 CI 通过、评审无阻塞后创建。

公开 Options 的 23 个 `style` / `tab-style` / `selected-tab-style` 字段收紧为 `Option (Map Tag respo-ui.schema/InlineStyleValue)`，`InlineStyleValue` 是现有标量 `respo-ui.schema/StyleValue`（String、Number、Tag）与 `Option StyleValue` 的有限 union。原有效 CSS 值、每个属性的 Option some/none 与外层 Option 缺省行为保持；声明为 `Map Tag Dynamic` 的样式须改用该 union 或在真实外部输入处解码，Bool、集合、函数本就不属于 Respo 支持的 CSS 值，本次提前拒绝；旧 nil 省略值则改为 Option :none。因为公开类型收紧，升级 minor 为 0.14.0。混合标量与 Option 的内联 Map 可能推断为 Dynamic，也需要明确标注；已知字面量可用静态受检的 assert-type，真实外部输入应解码。

```cirru
let
    style $ assert-type
      {} (:opacity 0.5) (:color |red) (:display :block)
        :border-color $ Option :none
      quote $ Map Tag respo-ui.schema/InlineStyleValue
  respo-ui.schema/ButtonOptions :style $ Option :some style
```

保留原完整 strict、测试、Message 源码兼容夹具及 COS 内置 verify，不增加额外脚本或放宽基线。

### 0.13.0 事件 API 历史

事件回调参数显式声明为 Map 的调用方需要迁移到 `respo.schema/RespoEvent`，使用字段或受检 helper 读取。受控控件的值回调继续返回 String 或 Bool。0.13.0 原依赖图为 Calcit / JS 运行时 0.34.1、Respo 0.19.0、Router 0.11.0 与 JS-FFI 0.2.10。0.13.0 已正式发布；升级时仍须严格安装完整图并重新构建。

### 0.12.0 历史：路由合同跟随 Router struct

使用者影响：CLI / `@calcit/procs` 配对正式 **0.34.1**，依赖改为正式 Router **0.10.0**、Respo **0.18.0**、JS-FFI **0.2.9**；重新安装完整精确图、生成 JS 并完整刷新。旧 Git 0.11.0 保持不动。

`respo-ui.schema/Store.router` 与 `Op` 的 `:router/route` payload 改为
`respo-router.schema/Router`，`updater` 接收 `respo-ui.schema/Op`。直接构造 Store 的
调用方须传 `respo-router.schema/router`（空路由）或 `parse-address` 的结果，不能再传 Map；
路由操作也须用声明的 Op 构造器。此公开合同不兼容，因此升 minor。展示规则中的 Tag 参数保留，
组件正文和样式的 union 合同沿用 0.11.0，未用强转或扩大 Dynamic 绕过检查。

原类型门禁、测试、Message 源码兼容夹具、HUD 与 COS 内置 verify/部署路径保留。
本轮验收和正式依赖解析结果见 PR；下文浏览器记录属于历史迁移。

### 0.11.0 历史：用 union 收窄节点和正文

使用者影响：CLI 与 `@calcit/procs` 配对正式 **0.34.1**。`EmptyOptions.icon`、
`EmptyOptions.action` 和 `CardOptions.footer` 使用 `Option ContentNode`，其中
`respo-ui.schema/ContentNode` 是 `Element | Component` 的透明 union。现有 Element 和
Component 仍直接放入 `Option :some`，无需增加节点包装；空内容使用 `Option :none`。
数字、字符串、Effect 和 `Option :some nil` 现在会在类型检查时被拒绝。

组件正文参数使用 `Content` union：String、Number、Tag、Bool 按文本渲染，
Element/Component 原样插入；没有正文时传空字符串。nil 和未收窄的 Dynamic
不再作为正文。DOM 数据合同保持。31 个静态样式常量使用
`Map Tag respo-ui.schema/StyleValue`，其中 `StyleValue` 是 `String | Number | Tag`；
样式值和生成的 CSS 不变，读取这些常量的代码可保留具体类型。
`merge-styles` 仍接受调用方的开放样式 Map，保留 Option 尺寸和不同值类型合并的原合同；
静态常量的 union 不替代调用方样式边界校验。声明采用 0.34 的类型名写法，prototype 的
schema 按实际定义使用 `StructDef` / `EnumDef`。0.11.0 已发布，后续修改仍需完整原门禁和评审；
不把仅加载成功或局部类型检查当作渲染验收。
0.34.1 修复了混合 Map 初始化可能漏检非法 union 成员的问题；CLI 与 runtime 须一起升级，
不要使用 0.34.0 的绿灯替代此门禁。CI 的 Message 源码兼容夹具使用正式 `0.1.2` tag，
仍只验证当前 UI 宿主图下的源码兼容性，不代表 Message 自身完整发布图验收。



### 0.10.0：保留 Option 的组件选项

使用者影响：CLI / `@calcit/procs` 继续配对正式 **0.32.1**，需要统一使用
Respo **0.18.0**、Router **0.9.0**、JS-FFI **0.2.9** 的精确依赖图再重新生成 JS。
`respo-ui.schema/read-field` 已移除；下游如直接调用此 helper，需按用途改用
`respo-ui.schema/option-field`、`field-or` 或 `with-class-name`（同属 respo-ui.schema），不要把 Option 擦回 nil。
组件已有选项、缺省样式及渲染行为保持；Respo 的具名 DomProps 字段则须按上游 Option 合同迁移。

属性和可选子节点直接传 Option，可选回调通过 if-let 消费，class-name 仍保留原有组合。
首页版本提示同步为 0.10.0。原完整 strict、native/JS、示例/文档及真实 Message 源码夹具门禁保留。
候选不是已发布依赖，最终验收须使用正式 tag 的 Caps 严格安装；不能用本地链接冒称公开图已通过。
Actions 改用已核对指向原提交的精确正式 tag，保留可移动 tag 的维护取舍；
npm 新候选继续一小时包龄，移除旧单包豁免，COS 只用 action 内置 verify，部署目录不变。

### 0.9.0：Calcit 0.32.1 配对

使用者影响：Calcit CLI 与 `@calcit/procs` 成对升级到 `0.32.1`，依赖 Respo `0.17.1`、Router `0.9.0-alpha.4`，并通过它们解析 JS-FFI `0.2.9`。0.32 拒绝旧的 `:: 'Fn` 类型写法，Snapshot 已用 `calcit edit format` 迁移；组件接口不变。消费者须同步工具链并重新生成 JS，不要与 0.31 的库混装。以下历史记录仅供参考。

### 0.9.0-alpha.4 候选：0.31 依赖图配对修正

Calcit CLI 与 `@calcit/procs` 成对固定为已发布的 `0.31.0`，使用
Respo `0.17.0-alpha.4`、Router `0.9.0-alpha.3` 和 JS-FFI `0.2.7`。
消费者需与 Reel 等模块协调同一精确依赖图，重新安装并生成 JS；不混入 0.30 维护线。
先用 `calcit --version` 与 `caps deps.cirru verify --toolchain` 核对实际配对，
再执行下文的全定义、完整 strict、附带测试、示例和 JS 构建命令。

本轮调整依赖/版本元数据、首页版本提示和配对文档，组件实现、33 个公开组件的
签名、选项字段、事件合同、原断言和上传路径不变。此前无隐式 nil 的条件样式、
属性与子节点修复，以及 Store 元数据和 updater 分离均保留；具体语义见下文。
直接引用原内部 `respo-ui.main/updater` 的代码需改为 `respo-ui.updater/updater`。
默认 proof audit、完整 strict 与原行为测试保留，开放宿主/状态边界不宣称已经闭合。

模块版本和首页 Quick start 同步为 UI `0.9.0-alpha.4` / Calcit `0.31.0`。
正式 tag 发布前，本候选不能替代已发布依赖，main 或 commit 也不是发布证据；
下文 `0.8.0` 对应历史稳定配对。Yarn 保留一小时新包隔离，不增加逐版本豁免。

JS-FFI 旧 0.2.6 tag 实际声明 0.30.1，本次改为真正配对 0.31 的已发布 0.2.7；详见 [发布配对问题](https://github.com/calcit-lang/js-ffi/issues/195)。Respo alpha.4 已发布，Router alpha.3 也已完成原 CI 与 Demo 部署并发版，本候选仍需执行全部原门禁及独立消费者验收。只同步首页版本提示，不更改组件接口或类型预算。

### 主线的 Store 类型合同

文档站的 `Store` 定义使用 `StructDef` 元数据，初始值保留名义 `Store` 类型；
`calcit query type respo-ui.schema/Store` 因而展示真实 Struct 的方法，而非 Enum 方法。
Store 字段更新和 CSS token Map 写入使用已有 `.assoc`，由编译器完成字段与容器 lowering。
状态 updater 位于 `respo-ui.updater/updater`，与浏览器启动代码分开，便于独立回放状态行为。
这项 Store 调整不改变组件接口或样式；状态 payload 仍保留原开放边界。自 0.12.0 起 `Store` 的 `:router`
是 `respo-router.schema/Router`，不再接受路由 Map，见上文 0.12.0 一节。

### 0.8.0

New components: `comp-radio-group`, `comp-field`, `comp-badge`, `comp-breadcrumb`,
`comp-pagination`, `comp-steps`, `comp-collapse`, `comp-kbd` and `comp-tooltip`.
`comp-input` and `comp-textarea` take an `:on-change` callback that receives the
value and `d!`. The full list with signatures and examples is in
[docs/components.md](docs/components.md); it is generated from the definitions.

新增组件：单选组、表单字段、徽标、面包屑、分页、步骤条、折叠面板、按键提示和
文字提示。`comp-input` 与 `comp-textarea` 新增 `:on-change`，回调收到输入值和 `d!`。
完整列表见 [docs/components.md](docs/components.md)。0.8.0 已正式发布，配对正式 Calcit 0.30.1；
依赖版本及升级边界见下文。

### Dependency boundary

`respo-ui` provides styles and UI primitives. It depends on the lower-level
`respo-router`, but no longer depends on `respo-markdown`; Markdown rendering
depends on UI in the opposite direction. Showcase pages use the lightweight
local `respo-ui.comp.docs/comp-doc-block`, which keeps the package graph
acyclic and allows releases to use stable tags without cross-version pins.

`respo-ui` 提供样式与 UI 原语。它依赖更底层的 `respo-router`，但不再依赖
`respo-markdown`；Markdown 渲染保持从 Markdown 指向 UI 的单向依赖。展示页面
使用本地轻量 `respo-ui.comp.docs/comp-doc-block`，从而保持依赖图无环，并允许
所有模块使用稳定 tag 发版而不产生交叉版本 pin。

CI 使用 `caps --strict --ci` 安装正式发布图，检查 Snapshot
格式、严格类型、附带测试与实际 JS/SSR 语义，再使用 Node 24/Vite 构建。

### COS / CDN 部署

前端资源使用 COS Action 正式版 1.2.0；配置 `public-base-url` 即启用
Action 内置的逐文件公网下载与 checksum 校验，沿用默认 `verify-*` 参数，
不额外维护上传校验脚本。同仓库 PR 的资源路径为
`Respo/respo-ui.calcit/pr/<PR>/<run-id>/<attempt>/`，避免不同 PR 或重跑相互覆盖。
生产 COS 前缀仍为 `Respo/respo-ui.calcit/`，原服务器部署路径不变；
生产运行排队执行，不取消正在上传的任务。Fork PR 仅构建，不使用部署 secrets。

### Calcit 0.30.1 配对迁移

使用者影响：UI `0.8.0` 正式版使用已发布的 Respo `0.16.124`、Router `0.8.37`
和 JS-FFI `0.2.5`，Calcit CLI/runtime 成对固定为正式 `0.30.1`。
保留 main 现有的 0.8.0 新组件和输入回调 API，不退回 0.7.x，也不切换至
Respo 0.17 的破坏性 dispatch 接口。本次配对不改组件源码、样式、路由或渲染行为；
应用中的其他模块也需请求相同的 Respo / Router / JS-FFI
版本，不能只改根依赖或放宽 Caps strict。使用正式 tag `0.8.0`，不要以候选分支代替发布依赖。

路由适配先处理 Map 查询的 Option，再校验路径 List 与首个 Enum；缺失或空路径
回到首页。404 payload 按 Router 的真实契约校验为 `List<String>`，再以 `/` 拼接为
`PageRoute :not-found` 的 String，不使用 `assert-type` 假装运行时解码。
Skeleton 缺省 kind 为文本形状，缺省 style 为无覆盖；显式 circle、可访问标签和
样式覆盖保持不变。

升级与排查优先使用现有 CLI：

```bash
caps --strict --ci
yarn install --immutable
caps deps.cirru verify --toolchain
calcit calcit.cirru query context respo-ui.schema/route-from-router --format edn
calcit calcit.cirru --check-only --all-defs
calcit fix --workflow strict --verify --format json | jq -e '.data.workflow.status == "passed" and .diagnostics == []'
calcit calcit.cirru test --exclude-tag js-only --require-match
yarn test:js
calcit calcit.cirru --check-only --ns respo-ui.schema --ns respo-ui.comp
calcit calcit.cirru js
yarn vite build
```

CI 保留 21 个项目命名空间的显式检查，并将普通入口检查替换为全定义检查。
当前基线含 11 项 native 测试，JS 重放全部 22 项附带测试。
路由 `:tests` 在 native 与真实生成 JS 中重放同一份 AST；JS 另验证
3 组 skeleton 渲染、首页、Design、Layouts、Widgets、Fonts、Components、Utils
全部 7 个展示入口，以及 33 个组件独立页面的 SSR。Attributes demo
使用完整的 `AttributesOptions`，组件先解包各 Option 字段再生成 CSS/DOM 属性，
不将业务 Map 冒充具名 Struct。回放只通过 CLI 修改
隔离 Snapshot，不修改 canonical 源码或模块缓存，也不修补生成文件的跨模块路径。
组件 CSS 依赖 JS 宿主，不宣称支持 native 或 WASM 渲染。

`0.8.0` 发布提交为 `2fe5e239010585d11f7283c2aafbf9792bc26cba`，合并后的
[main CI 与原 Demo 部署](https://github.com/Respo/respo-ui.calcit/actions/runs/39570598757)
通过；[正式 release](https://github.com/Respo/respo-ui.calcit/releases/tag/0.8.0)
已发布。Message 原源码在同图下的全定义 181/181、完整 strict、原 unit 4/4 和 JS
codegen 通过；源码回归不代表 Message 自身的 npm 图已迁移，也不代替
Reel/Alerts/Diary 的完整应用验收。

Snapshot 只修正主页 Quick start 中过期的 alpha 编译器版本示例，组件实现不变。
文档生成、组件元数据和设计 token 回归改用官方 CLI 查询的
AST，不再正则解析 Snapshot 序列化文本；示例通过 runtime 的 Cirru formatter
生成，排版变化不改变表达式。原测试断言保留，不新增上传校验或另一套质量脚本。
正式配对由 Linux CI 的正常 Caps 安装、不可变 Yarn 锁文件、完整 strict、公开定义、
示例和原 JS 回归验证。原 CI 还加载已发布 Message 0.1.0-alpha.4 源码，使用隔离模块视图
验证当前 UI 候选和同一正式底层依赖图：全定义、完整 strict、原 unit 测试及 JS codegen。
消费者 Snapshot 源码不变；兼容性测试副本使用 UI 已通过安装验证的 manifest、lock 和
宿主 runtime，仍执行 strict 版本预检，不修改 Message 自身的包安全策略。
该检查不验收 Message 自己的 npm 发布图，也不是其正式迁移完成的声明。
Message 原 JS 渲染回归、完整浏览器交互另行验收，SSR 不代替它们。
现有开放样式值、状态载荷和 FFI unsafe 边界仍需逐项收窄，本次依赖配对不表示
类型债务清零。

0.7.36 的 demo updater 在操作边界检查状态 cursor 的 List 容器、导航 String 和
路由 Map。状态更新复用原 `update-state-tree`，校验外层状态 Map 后写回已知 Store 字段，
不把已知 Struct 再交给 Map decoder，不插入业务默认值。原根路径及嵌套 String/Number
key 行为保持，未知操作仍返回原 Store。动态状态值和路由载荷的后续收窄仍是未完成项。

### Option 原语迁移与验证

组件内部使用公开 `get` 返回的 Option，明确区分缺失与存在的值；checkbox/switch
保留原缺省与 Bool 校验，select 保留原字符串转换和错误传播。属性表缺失 value 时
仍不生成节点，不用空文本节点替代；`false`、`0`、空字符串和已有子节点保持原行为。
组件参数与业务回调类型不变，不增加 Dynamic 或 unsafe。

验证保留当前 11 项 native 测试，JS 重放全部 22 项附带测试（包含
`js-only` 属性渲染回归），并通过真实生成的事件回调验证缺失、nil、有效值、错误
载荷和 dispatch 失败。原 3 组 skeleton 与 7 个展示入口 SSR、严格检查、示例、
dynamic-method 零命中、文档、构建及浏览器交互验收继续保留。

移除过期的汇总/逐定义纯计数基线，以严格类型和可观察行为判断正确性；不以
Dynamic、nil 等出现次数替代类型安全，不提高预算或放宽类型。历史记录中的旧预算
只表示当时的验证方式。新正式配对 CLI/runtime 与依赖图验收完成前不发布本次迁移。

### 条件样式、属性与子节点

条件 class 在两个分支分别组合完整字符串，不把无 else 的 `if` 结果传给
`str-spaced`；保留原有空白，不能用空字符串代替缺失项。可选 DOM 属性通过
条件 Map 合并表达，不生成空属性。可选子节点通过现有 `create-list-element`
组合带 key 的子列表；关闭条件时使用空列表，不生成占位节点。

数字 key 必须沿用原来的参数位置，例如 card 缺失标题时正文仍为 `1`，不能在
过滤后重新编号。组件 `:tests` 对照正式 alpha.1 配对观察到的精确 SSR，覆盖
条件开关、class 空白和属性缺失；card/badge、侧栏和展示站布局另断言子节点 key。
本轮保留原 27 项附带测试并新增 14 项，原 16 项 native 测试不变。这些测试由原
`yarn test:js` 重放，不新增平行检测入口，也不代替新版工具链的完整 strict、
浏览器交互和发布配对验收。

### Typed tab callbacks / 带类型的 tab 回调

`comp-tabs` preserves the caller's operation type in its `on-route` callback:
the second argument is `Fn<Op, Unit>`, not an opaque `DynFn`. The event adapter
forwards each operation to Respo's dispatch function, like `comp-select` does.
Callers can dispatch their own typed operations without assertions; no global
dispatch type slot is required by this component library.

In the 0.7.37 migration candidate, `tabs` is `List<TabRoute<Value>>`, matching
`TabsOptions<Value>` and the callback's route value. Construct each item with
`respo-ui.schema/TabRoute :tab value label`; the label is a String. Existing
Map or anonymous Enum items must be migrated at the caller before upgrading.
The component no longer maintains an untyped item-normalization branch.

`comp-tabs` 的 `on-route` 回调保留调用方的操作类型，第二个参数为
`Fn<Op, Unit>`，而不是不能直接调用的 `DynFn`。事件适配器与 `comp-select`
一样将操作转发给 Respo dispatch；调用方无需强转即可发送自己的带类型操作，
组件库也不要求绑定全局 dispatch 类型槽。

0.7.37 候选要求项目列表为 `List<TabRoute<Value>>`，与选择值及回调关联。
旧 Map/匿名 Enum 项目需在升级调用方时改用已有的具名 `TabRoute` 构造器，
保留原 value/label；这里不放宽成 Dynamic，也不新增兼容改写规则。

### Typed options shorthand / 组件选项简写

`respo-ui.schema/opts` builds a typed options value without repeating
`Option :some` on every field. Fields you leave out stay `Option :none`.
Inside components, `field-or` reads a field with a default and `option-field`
keeps it as an Option. DOM props take the Option directly (Respo 0.18 leaves the
attribute out for none), and `with-class-name` appends an optional `:class-name`.
`read-field`, which returned nil, has been removed: use `option-field` for DOM
props and `field-or` or `option-field` elsewhere.

`opts` 用于构造组件选项，省去每个字段的 `Option :some`，未写的字段保持
`Option :none`。组件内部用 `field-or` 读取带缺省值的字段，用 `option-field`
保留 Option。DOM 属性直接接收 Option（Respo 0.18 起 none 不写该属性），
`with-class-name` 用来追加可选的 `:class-name`。原先返回 nil 的 `read-field`
已移除：DOM 属性改用 `option-field`，其他位置用 `field-or` 或 `option-field`。

```cirru
ns app.demo $ :require $ respo-ui.schema :refer (opts field-or option-field ButtonOptions)

let
    options $ opts ButtonOptions :kind :primary :type |submit
  assert= :primary $ field-or options :kind :neutral
  assert= false $ field-or options :disabled false
  assert= true $ .none? $ option-field options :on-click
```

### License

MIT
