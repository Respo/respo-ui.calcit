
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |respo-ui
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'respo-ui.main/main!) (:mode :js) (:reload-fn 'respo-ui.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo-router.calcit/ |respo.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'respo-ui.schema/Op
  :files $ {}
    'respo-ui.comp $ %{} 'FileEntry
      :defs $ {}
        'DayjsFactoryHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DayjsFactoryHost
            .extend! $ Fn respo-ui.comp/DayjsFactoryHost JsObject $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :extend! |extend
          :schema $ quote Trait
        'DayjsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DayjsHost
            .format $ Fn respo-ui.comp/DayjsHost String $ -> String
            .is-today? $ Fn respo-ui.comp/DayjsHost $ -> Bool
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:format |format) (:is-today? |isToday)
          :schema $ quote Trait
        'comp-alert $ %{} 'CodeEntry
          :doc "|Render an accessible alert. Kinds are :info, :success, :warning, and :error; content may be text or a Respo node."
          :code $ quote $ defcomp comp-alert (kind content options)
            div
              {} (:role |alert)
                :class-name $ respo-ui.schema/with-class-name
                  str-spaced style-alert $ match kind (:success style-alert-success) (:warning style-alert-warning) (:error style-alert-error) (_ style-alert-info)
                  respo-ui.schema/option-field options :class-name
                :style $ respo-ui.schema/option-field options :style
              render-content content
          :examples $ [] $ quote (comp-alert :success "|Changes saved")
          :schema $ quote $ Fn Tag schema/Content (Option schema/PresentationOptions) (-> respo.schema/Component)
        'comp-attributes $ %{} 'CodeEntry
          :doc "|Render a responsive label/value grid from AttributesOptions :items. Each item may carry :label, :value (text or a Respo node), and :span; options also set the title, item size, and CSS overrides."
          :code $ quote $ defcomp comp-attributes (options)
            let
                items $ :items options
                item-width $ .unwrap-or (:item-width options) 160
                item-height $ :item-height options
                title $ :title options
                ret $ list->
                  {}
                    :class-name $ .unwrap-or (:class-name options) |
                    :style $ ui/merge-styles
                      {} (:display |grid)
                        :grid-template-columns $ str "|repeat(auto-fit, minmax(" item-width "|px,1fr))"
                        :gap tokens/space-2
                      if (.some? options.:style) (.unwrap options.:style) ({})
                  -> items $ map-indexed $ fn (idx item)
                    [] idx $ div
                      {}
                        :style $ {} $ :grid-column
                          match (:span item)
                            (:some sp) (str-spaced |span sp)
                            (:none) |
                        :class-name $ str-spaced style-item $ .unwrap-or (:css-item options) |
                      div
                        {} $ :class-name $ str-spaced css-item-label
                          .unwrap-or (:css-label options) |
                        <> $ .unwrap-or (:label item) |
                      div
                        {} $ :class-name $ .unwrap-or (:css-value options) |
                        match (:value item)
                          (:some v)
                            Some $ render-content v
                          (:none) None
              match title
                (:some title-text)
                  div ({})
                    div
                      {} $ :class-name $ str-spaced style-attributes-title
                        .unwrap-or (:css-title options) |
                      <> title-text
                    , ret
                (:none) ret
          :examples $ [] $ quote
            comp-attributes $ respo-ui.schema/AttributesOptions :title (Some |Project) :items $ []
              respo-ui.schema/AttributeItem :label (Some |Name) :value (Some |Respo) :span None
              respo-ui.schema/AttributeItem :label (Some |Description) :value (Some "|A virtual DOM library in Calcit") :span $ Some 2
          :schema $ quote $ Fn schema/AttributesOptions (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-attributes)
            :code $ quote $ let
                render $ fn (items)
                  fn-type $ Fn (List schema/AttributeItem) (-> String)
                  respo.render.html/make-string $ comp-attributes $ respo-ui.schema/AttributesOptions :items items
                absent-html $ render $ [] (respo-ui.schema/AttributeItem :label None :value None :span None)
                mixed-html $ render $ []
                  respo-ui.schema/AttributeItem :label (Some |0) :value (Some false) :span $ Some 0
                  respo-ui.schema/AttributeItem :label (Some |empty) :value (Some |) :span $ Some 2
                  respo-ui.schema/AttributeItem :label (Some |false) :value (Some 0) :span None
                child-html $ render $ []
                  respo-ui.schema/AttributeItem :label (Some |child) :value
                    Some $ respo.core/<> |child-boundary
                    , :span None
              assert= true $ .includes? mixed-html "|span 0"
              assert= true $ .includes? mixed-html "|span 2"
              assert= true $ .includes? mixed-html |>false<
              assert= true $ .includes? mixed-html |>0<
              assert= false $ .includes? absent-html |>nil<
              assert= true $ .includes? child-html |child-boundary
            :tags $ #{} :js-only :migration
        'comp-avatar $ %{} 'CodeEntry
          :doc "|Render initials or an image avatar. Options: :src, :alt, :title, :size (:small or :large), :class-name, and :style."
          :code $ quote $ defcomp comp-avatar (text options)
            div
              {}
                :title $ respo-ui.schema/option-field options :title
                :class-name $ respo-ui.schema/with-class-name
                  str-spaced style-avatar $ match (respo-ui.schema/field-or options :size :medium) (:small style-avatar-small) (:large style-avatar-large) (_ |)
                  respo-ui.schema/option-field options :class-name
                :style $ respo-ui.schema/option-field options :style
              if
                .some? $ respo-ui.schema/option-field options :src
                create-element :img $ {}
                  :src $ respo-ui.schema/option-field options :src
                  :alt $ respo-ui.schema/field-or options :alt $ str text
                  :class-name style-avatar-image
                <> text
          :examples $ [] $ quote
            comp-avatar |CY $ respo-ui.schema/opts respo-ui.schema/AvatarOptions :title "|Chen Yong" :size :large
          :schema $ quote $ Fn String (Option schema/AvatarOptions) (-> respo.schema/Component)
        'comp-badge $ %{} 'CodeEntry
          :doc "|Render a small count or status badge. Options: :kind (:info, :success, :warning, :error), :dot? (render a dot and expose content as aria-label), :class-name, and :style."
          :code $ quote $ defcomp comp-badge (content options)
            let
                dot? $ respo-ui.schema/field-or options :dot? false
                kind-class $ match (respo-ui.schema/field-or options :kind :neutral) (:info style-badge-info) (:success style-badge-success) (:warning style-badge-warning) (:error style-badge-error) (_ |)
              create-list-element :span
                .merge
                  {}
                    :class-name $ if dot?
                      respo-ui.schema/with-class-name (str-spaced style-badge kind-class style-badge-dot) (respo-ui.schema/option-field options :class-name)
                      respo-ui.schema/with-class-name (str-spaced style-badge kind-class) (respo-ui.schema/option-field options :class-name)
                    :style $ respo-ui.schema/option-field options :style
                  if dot?
                    {} (:role |img) (:aria-label content)
                    {}
                if dot? ([])
                  [] $ [] 0 $ <> content
          :examples $ [] $ quote
            comp-badge |12 $ respo-ui.schema/opts respo-ui.schema/BadgeOptions :kind :error
          :schema $ quote $ Fn String (Option schema/BadgeOptions) (-> respo.schema/Component)
          :tests $ []
            %{} 'TestEntry (:name |render-options)
              :code $ quote $ let
                  count-html $ respo.render.html/make-string $ comp-badge |12
                    Some $ respo-ui.schema/BadgeOptions :kind $ Some :success
                  dot-html $ respo.render.html/make-string $ comp-badge "|3 unread"
                    Some $ respo-ui.schema/BadgeOptions :dot? $ Some true
                  plain-html $ respo.render.html/make-string $ comp-badge |new None
                assert= true $ .includes? count-html |>12<
                assert= true $ .includes? count-html |style-badge-success
                assert= true $ .includes? dot-html |style-badge-dot
                assert= true $ .includes? dot-html "|aria-label=\"3 unread\""
                assert= true $ .includes? dot-html "|role=\"img\""
                assert= false $ .includes? dot-html "|>3 unread<"
                assert= true $ .includes? plain-html |>new<
              :tags $ #{} :js-only
            %{} 'TestEntry (:name |conditional-absence)
              :code $ quote $ let
                  plain $ comp-badge |Notify $ Some
                    respo-ui.schema/BadgeOptions :dot? $ Some false
                  dot $ comp-badge |Notify $ Some
                    respo-ui.schema/BadgeOptions :dot? $ Some true
                assert= "|<span class=\"style-badge__respo-ui_comp \" data-comp=\"comp-badge\"><span>Notify</span></span>" $ respo.render.html/make-string plain
                assert= "|<span aria-label=\"Notify\" class=\"style-badge__respo-ui_comp  style-badge-dot__respo-ui_comp\" data-comp=\"comp-badge\" role=\"img\"></span>" $ respo.render.html/make-string dot
                let
                    plain-children $ match
                      .unwrap $ :tree plain
                      (:element element) (:children element)
                      (:component _) (raise |expected-element-root)
                    dot-children $ match
                      .unwrap $ :tree dot
                      (:element element) (:children element)
                      (:component _) (raise |expected-element-root)
                  assert= 1 $ count plain-children
                  assert= 0 $ :key $ .unwrap (.get plain-children 0)
                  assert= 0 $ count dot-children
              :tags $ #{} :js-only
        'comp-breadcrumb $ %{} 'CodeEntry
          :doc "|Render a breadcrumb trail. Items with :href render links; the last item is marked aria-current=page. Options: :separator (default /), :class-name, and :style."
          :code $ quote $ defcomp comp-breadcrumb (items options)
            let
                separator $ respo-ui.schema/field-or options :separator |/
                last-idx $ dec $ count items
              create-element :nav
                {} (:aria-label |Breadcrumb)
                  :class-name $ respo-ui.schema/with-class-name (str-spaced style-breadcrumb) (respo-ui.schema/option-field options :class-name)
                  :style $ respo-ui.schema/option-field options :style
                create-list-element :ol
                  {} $ :class-name style-breadcrumb-list
                  -> items $ map-indexed $ fn (idx item)
                    [] (str idx)
                      create-list-element :li
                        {} $ :class-name style-breadcrumb-item
                        concat
                          [] $ [] 0 $ if (= idx last-idx)
                            span $ {} (:aria-current |page) (:class-name style-breadcrumb-current) (:inner-text item.:label)
                            match item.:href
                              (:some href)
                                a $ {} (:href href) (:class-name style-breadcrumb-link) (:inner-text item.:label)
                              (:none)
                                span $ {} $ :inner-text item.:label
                          if (< idx last-idx)
                            [] $ [] 1 $ span
                              {} (:class-name style-breadcrumb-separator) (:aria-hidden |true) (:inner-text separator)
                            []
          :examples $ [] $ quote
            comp-breadcrumb
              []
                respo-ui.schema/BreadcrumbItem :label |Home :href $ Some |#/
                respo-ui.schema/BreadcrumbItem :label |Components
              , None
          :schema $ quote $ Fn (List schema/BreadcrumbItem) (Option schema/BreadcrumbOptions) (-> respo.schema/Component)
          :tests $ []
            %{} 'TestEntry (:name |render-links)
              :code $ quote $ let
                  html $ respo.render.html/make-string $ comp-breadcrumb
                    []
                      respo-ui.schema/BreadcrumbItem :label |Home :href $ Some |#/
                      respo-ui.schema/BreadcrumbItem :label |Docs
                      respo-ui.schema/BreadcrumbItem :label |Badge :href $ Some |#/badge
                    Some $ respo-ui.schema/BreadcrumbOptions :separator $ Some "|›"
                assert= true $ .includes? html "|href=\"#/\""
                assert= true $ .includes? html |>Docs<
                assert= false $ .includes? html "|href=\"#/badge\""
                assert= true $ .includes? html "|aria-current=\"page\""
                assert= true $ .includes? html "|>›<"
              :tags $ #{} :js-only
            %{} 'TestEntry (:name |conditional-absence)
              :code $ quote $ assert= "|<nav aria-label=\"Breadcrumb\" class=\"style-breadcrumb__respo-ui_comp\" data-comp=\"comp-breadcrumb\"><ol class=\"style-breadcrumb-list__respo-ui_comp\"><li class=\"style-breadcrumb-item__respo-ui_comp\"><span>A</span><span aria-hidden=\"true\" class=\"style-breadcrumb-separator__respo-ui_comp\">/</span></li><li class=\"style-breadcrumb-item__respo-ui_comp\"><span aria-current=\"page\" class=\"style-breadcrumb-current__respo-ui_comp\">B</span></li></ol></nav>"
                respo.render.html/make-string $ comp-breadcrumb
                  [] (respo-ui.schema/BreadcrumbItem :label |A) (respo-ui.schema/BreadcrumbItem :label |B)
                  , None
              :tags $ #{} :js-only
        'comp-button $ %{} 'CodeEntry
          :doc "|Render a native button with Respo UI variants. Options: :kind (:primary, :danger, :danger-outline), :type, :disabled, :on-click, :class-name, :style."
          :code $ quote $ defcomp comp-button (content options)
            button
              {}
                :type $ respo-ui.schema/field-or options :type |button
                :disabled $ respo-ui.schema/field-or options :disabled false
                :class-name $ respo-ui.schema/with-class-name
                  str-spaced $ match (respo-ui.schema/field-or options :kind :default) (:primary css/button-primary) (:danger css/button-danger) (:danger-outline css/button-danger-outline) (_ css/button)
                  respo-ui.schema/option-field options :class-name
                :style $ respo-ui.schema/option-field options :style
                :on-click $ respo-ui.schema/option-field options :on-click
              render-content content
          :examples $ [] $ quote
            comp-button |Save $ respo-ui.schema/opts respo-ui.schema/ButtonOptions :kind :primary
          :schema $ quote $ Fn schema/Content (Option schema/ButtonOptions) (-> respo.schema/Component)
        'comp-card $ %{} 'CodeEntry
          :doc "|Render a composable card. Content may be text or a Respo node; options support :title, :footer, :class-name, and :style."
          :code $ quote $ defcomp comp-card (content options)
            create-list-element :div
              {}
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-card) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              concat
                match (respo-ui.schema/option-field options :title)
                  (:some title-text)
                    [] $ [] 0 $ div
                      {} $ :class-name style-card-title
                      <> title-text
                  (:none) ([])
                [] $ [] 1 $ div
                  {} $ :class-name style-card-body
                  render-content content
                if
                  .some? $ respo-ui.schema/option-field options :footer
                  [] $ [] 2 $ div
                    {} $ :class-name style-card-footer
                    .unwrap $ respo-ui.schema/option-field options :footer
                  []
          :examples $ [] $ quote
            comp-card |Content $ respo-ui.schema/opts respo-ui.schema/CardOptions :title |Summary
          :schema $ quote $ Fn schema/Content (Option schema/CardOptions) (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ let
                plain $ comp-card |Body None
                titled $ comp-card |Body $ Some
                  respo-ui.schema/CardOptions :title $ Some |Title
              assert= "|<div class=\"style-card__respo-ui_comp\" data-comp=\"comp-card\"><div class=\"style-card-body__respo-ui_comp\"><span>Body</span></div></div>" $ respo.render.html/make-string plain
              assert= "|<div class=\"style-card__respo-ui_comp\" data-comp=\"comp-card\"><div class=\"style-card-title__respo-ui_comp\"><span>Title</span></div><div class=\"style-card-body__respo-ui_comp\"><span>Body</span></div></div>" $ respo.render.html/make-string titled
              let
                  plain-children $ match
                    .unwrap $ :tree plain
                    (:element element) (:children element)
                    (:component _) (raise |expected-element-root)
                  titled-children $ match
                    .unwrap $ :tree titled
                    (:element element) (:children element)
                    (:component _) (raise |expected-element-root)
                assert= 1 $ count plain-children
                assert= 1 $ :key $ .unwrap (.get plain-children 0)
                assert= 2 $ count titled-children
                assert= 0 $ :key $ .unwrap (.get titled-children 0)
                assert= 1 $ :key $ .unwrap (.get titled-children 1)
            :tags $ #{} :js-only
        'comp-catoptric-text $ %{} 'CodeEntry
          :doc "|by \"catoptric text\" I mean text added with CSS content, thus unsearchable from browser search or select. The text can still be grabbed from DOM tree though."
          :code $ quote $ defcomp comp-catoptric-text (text options)
            [] (effect-dataset-text text)
              span $ {}
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-catoptric) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
          :examples $ [] $ quote (comp-catoptric-text |Respo None)
          :schema $ quote $ Fn String (Option schema/PresentationOptions) (-> respo.schema/Component)
        'comp-checkbox $ %{} 'CodeEntry
          :doc "|Render a controlled native checkbox. Shares SwitchOptions with comp-switch: :label, :disabled, :on-change (receives the next Bool and d!), :class-name, and :style."
          :code $ quote $ defcomp comp-checkbox (checked options) (assert-type checked Bool)
            create-list-element :label
              {}
                :class-name $ respo-ui.schema/with-class-name (str-spaced css/checkbox-label) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              concat
                [] $ [] 0 $ input
                  {} (:type |checkbox) (:class-name css/checkbox) (:checked checked)
                    :disabled $ respo-ui.schema/field-or options :disabled false
                    :on $ {} $ :input
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op $ -> Unit
                          -> Unit
                        if-let
                          on-change $ respo-ui.schema/option-field options :on-change
                          on-change
                            match
                              try-decode-map-as
                                match
                                  js-nullish->option $ :checked e
                                  (:some checked-value) (or checked-value false)
                                  (:none) false
                                , 'Bool
                              (:ok checked-value) checked-value
                              (:err message) (raise message)
                            , d!
                          , &unit
                        , &unit
                if
                  .some? $ respo-ui.schema/option-field options :label
                  [] $ [] 1 $ <>
                    str $ .unwrap $ respo-ui.schema/option-field options :label
                  []
          :examples $ [] $ quote
            comp-checkbox true $ respo-ui.schema/opts respo-ui.schema/SwitchOptions :label "|Remember me"
          :schema $ quote $ Fn Bool
            Option $ schema/SwitchOptions Op
            -> respo.schema/Component
            :generics Op
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ do
              assert= "|<label class=\"checkbox-label__respo-ui_css\" data-comp=\"comp-checkbox\"><input class=\"checkbox__respo-ui_css\" type=\"checkbox\" ></label>" $ respo.render.html/make-string $ comp-checkbox false None
              assert= "|<label class=\"checkbox-label__respo-ui_css\" data-comp=\"comp-checkbox\"><input checked=\"true\" class=\"checkbox__respo-ui_css\" type=\"checkbox\" ><span>Label</span></label>" $ respo.render.html/make-string $ comp-checkbox true
                Some $ respo-ui.schema/SwitchOptions :label $ Some |Label
            :tags $ #{} :js-only
        'comp-cirru-snippet $ %{} 'CodeEntry
          :doc "|Render Cirru code with syntax highlighting. Options: :class-name and :style."
          :code $ quote $ defcomp comp-cirru-snippet (text options)
            let
                highlight $ js-cast generateHtml $ Fn String (-> String) (:features :js-ffi)
              div
                {}
                  :class-name $ schema/with-class-name (str-spaced css/row css-snippet) (schema/option-field options :class-name)
                  :style $ schema/option-field options :style
                pre $ {} (:class-name css/expand)
                  :innerHTML $ highlight text
                span
                  {} $ :class-name style-copy-wrapper
                  comp-copy text
          :examples $ [] $ quote (comp-cirru-snippet "|defn f (x) x" None)
          :schema $ quote $ Fn String (Option schema/PresentationOptions) (-> respo.schema/Component) (:features :js-ffi)
        'comp-close $ %{} 'CodeEntry
          :doc "|Render a clickable close (✕) mark. ButtonOptions :on-click handles the click; :class-name and :style adjust presentation."
          :code $ quote $ defcomp comp-close (options)
            span $ {} (:inner-text "|✕")
              :style $ respo-ui.schema/option-field options :style
              :class-name $ respo-ui.schema/with-class-name (str-spaced style-close) (respo-ui.schema/option-field options :class-name)
              :on-click $ respo-ui.schema/option-field options :on-click
          :examples $ [] $ quote (comp-close None)
          :schema $ quote $ Fn (Option schema/ButtonOptions) (-> respo.schema/Component)
        'comp-collapse $ %{} 'CodeEntry
          :doc "|Render a native details/summary disclosure. Content may be text or a Respo node. Options: :open? (initial state), :name (details sharing a name open one at a time), :class-name, and :style."
          :code $ quote $ defcomp comp-collapse (title content options)
            create-element :details
              {}
                :open $ respo-ui.schema/option-field options :open?
                :name $ respo-ui.schema/option-field options :name
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-collapse) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              create-element :summary
                {} $ :class-name style-collapse-summary
                <> title
              div
                {} $ :class-name style-collapse-body
                render-content content
          :examples $ [] $ quote
            comp-collapse "|What is Respo?" "|A virtual DOM library in Calcit." $ respo-ui.schema/opts respo-ui.schema/CollapseOptions :open? true
          :schema $ quote $ Fn String schema/Content (Option schema/CollapseOptions) (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |render-disclosure)
            :code $ quote $ let
                html $ respo.render.html/make-string $ comp-collapse |Title |Body
                  Some $ respo-ui.schema/CollapseOptions :open? (Some true) :name $ Some |faq
                closed $ respo.render.html/make-string $ comp-collapse |Title (respo.core/<> |Node) None
              assert= true $ .includes? html |<details
              assert= true $ .includes? html "|name=\"faq\""
              assert= true $ .includes? html "|open=\"true\""
              assert= true $ .includes? html |>Title<
              assert= true $ .includes? html |>Body<
              assert= false $ .includes? closed |open=
              assert= true $ .includes? closed |>Node<
            :tags $ #{} :js-only
        'comp-copy $ %{} 'CodeEntry
          :doc "|Render a copy icon. Clicking copies code to the clipboard, unless a handler is passed, which then replaces the default copy."
          :code $ quote $ defcomp comp-copy (code f)
            div
              {}
                :class-name $ str-spaced style-copy-outline style-copy-container
                :on-click $ match f
                  (:some handler) handler
                  (:none) (copy-handler code)
              div $ {} (:class-name style-copy-outline)
                :style $ {} (:top -5) (:right -2)
          :examples $ [] $ quote (comp-copy "|caps --ci" None)
          :schema $ quote $ Fn String (Option respo.schema/EventHandler) (-> respo.schema/Component)
        'comp-divider $ %{} 'CodeEntry
          :doc "|Render a horizontal divider, or a vertical divider with :vertical? true."
          :code $ quote $ defcomp comp-divider (options)
            div $ {} (:role |separator)
              :class-name $ respo-ui.schema/with-class-name
                str-spaced $ if (respo-ui.schema/field-or options :vertical? false) style-divider-vertical style-divider
                respo-ui.schema/option-field options :class-name
              :style $ respo-ui.schema/option-field options :style
          :examples $ [] $ quote
            comp-divider $ respo-ui.schema/opts respo-ui.schema/DividerOptions :vertical? true
          :schema $ quote $ Fn (Option schema/DividerOptions) (-> respo.schema/Component)
        'comp-empty $ %{} 'CodeEntry
          :doc "|Render a richer empty state with optional :icon, :description, :action, :class-name, and :style."
          :code $ quote $ defcomp comp-empty (title options)
            create-list-element :div
              {}
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-empty) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              concat
                [] $ [] 0 $ div
                  {} $ :class-name style-empty-icon
                  if
                    .some? $ respo-ui.schema/option-field options :icon
                    .unwrap $ respo-ui.schema/option-field options :icon
                    <> "|◇"
                [] $ [] 1 $ div
                  {} $ :class-name style-empty-title
                  <> title
                if
                  .some? $ respo-ui.schema/option-field options :description
                  [] $ [] 2 $ div
                    {} $ :class-name style-empty-description
                    <> $ respo-ui.schema/field-or options :description |
                  []
                if
                  .some? $ respo-ui.schema/option-field options :action
                  [] $ [] 3 $ div ({})
                    .unwrap $ respo-ui.schema/option-field options :action
                  []
          :examples $ [] $ quote
            comp-empty "|No results" $ respo-ui.schema/opts respo-ui.schema/EmptyOptions :description "|Try another search term."
          :schema $ quote $ Fn String (Option schema/EmptyOptions) (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ do
              assert= "|<div class=\"style-empty__respo-ui_comp\" data-comp=\"comp-empty\"><div class=\"style-empty-icon__respo-ui_comp\"><span>◇</span></div><div class=\"style-empty-title__respo-ui_comp\"><span>Empty</span></div></div>" $ respo.render.html/make-string $ comp-empty |Empty None
              assert= "|<div class=\"style-empty__respo-ui_comp\" data-comp=\"comp-empty\"><div class=\"style-empty-icon__respo-ui_comp\"><span>◇</span></div><div class=\"style-empty-title__respo-ui_comp\"><span>Empty</span></div><div class=\"style-empty-description__respo-ui_comp\"><span>Description</span></div><div><span>Control</span></div></div>" $ respo.render.html/make-string $ comp-empty |Empty
                Some $ respo-ui.schema/EmptyOptions :description (Some |Description) :action $ Some (<> |Control)
            :tags $ #{} :js-only
        'comp-field $ %{} 'CodeEntry
          :doc "|Wrap a form control with a label, optional description, and error message. Options: :for (id of the labelled control), :description, :error (rendered with role=alert), :required?, :class-name, and :style."
          :code $ quote $ defcomp comp-field (label control options)
            create-list-element :div
              {}
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-field) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              concat
                [] $ [] 0 $ create-list-element :label
                  {} (:class-name style-field-label)
                    :for $ respo-ui.schema/option-field options :for
                  concat
                    [] $ [] 0 $ <> label
                    if (respo-ui.schema/field-or options :required? false)
                      [] $ [] 1 $ span
                        {} (:class-name style-field-required) (:aria-hidden |true) (:inner-text |*)
                      []
                [] $ [] 1 control
                if
                  .some? $ respo-ui.schema/option-field options :description
                  [] $ [] 2 $ div
                    {} $ :class-name style-field-description
                    <> $ respo-ui.schema/field-or options :description |
                  []
                if
                  .some? $ respo-ui.schema/option-field options :error
                  [] $ [] 3 $ div
                    {} (:class-name style-field-error) (:role |alert)
                    <> $ respo-ui.schema/field-or options :error |
                  []
          :examples $ [] $ quote
            comp-field |Email
              comp-input | $ respo-ui.schema/opts respo-ui.schema/InputOptions :placeholder |you@example.com
              Some $ respo-ui.schema/FieldOptions :description (Some "|Used for notifications.") :required? $ Some true
          :schema $ quote $ Fn String respo.schema/ChildPresent (Option schema/FieldOptions) (-> respo.schema/Component)
          :tests $ []
            %{} 'TestEntry (:name |render-options)
              :code $ quote $ let
                  control $ comp-input | None
                  html $ respo.render.html/make-string $ comp-field |Email control
                    Some $ respo-ui.schema/FieldOptions :for (Some |email) :description (Some |Hint) :error (Some |Invalid) :required? $ Some true
                  plain $ respo.render.html/make-string $ comp-field |Name control None
                assert= true $ .includes? html "|for=\"email\""
                assert= true $ .includes? html |>Hint<
                assert= true $ .includes? html "|role=\"alert\""
                assert= true $ .includes? html |>Invalid<
                assert= true $ .includes? html |style-field-required
                assert= true $ .includes? plain |>Name<
                assert= false $ .includes? plain "|role=\"alert\""
                assert= false $ .includes? plain |style-field-required
              :tags $ #{} :js-only
            %{} 'TestEntry (:name |conditional-absence)
              :code $ quote $ do
                assert= "|<div class=\"style-field__respo-ui_comp\" data-comp=\"comp-field\"><label class=\"style-field-label__respo-ui_comp\"><span>Field</span></label><span>Control</span></div>" $ respo.render.html/make-string $ comp-field |Field (<> |Control) None
                assert= "|<div class=\"style-field__respo-ui_comp\" data-comp=\"comp-field\"><label class=\"style-field-label__respo-ui_comp\"><span>Field</span><span aria-hidden=\"true\" class=\"style-field-required__respo-ui_comp\">*</span></label><span>Control</span><div class=\"style-field-description__respo-ui_comp\"><span>Description</span></div><div class=\"style-field-error__respo-ui_comp\" role=\"alert\"><span>Error</span></div></div>" $ respo.render.html/make-string $ comp-field |Field (<> |Control)
                  Some $ respo-ui.schema/FieldOptions :required? (Some true) :description (Some |Description) :error $ Some |Error
              :tags $ #{} :js-only
        'comp-input $ %{} 'CodeEntry
          :doc "|Render a controlled text input. Pass the current value and optional :type, :placeholder, :disabled, :on-input, :class-name, and :style."
          :code $ quote $ defcomp comp-input (value options)
            input $ {}
              :id $ respo-ui.schema/option-field options :id
              :type $ respo-ui.schema/field-or options :type |text
              :value value
              :placeholder $ respo-ui.schema/option-field options :placeholder
              :disabled $ respo-ui.schema/field-or options :disabled false
              :class-name $ respo-ui.schema/with-class-name (str-spaced css/input) (respo-ui.schema/option-field options :class-name)
              :style $ respo-ui.schema/option-field options :style
              :on-input $ input-handler options
          :examples $ [] $ quote
            comp-input |query $ respo-ui.schema/opts respo-ui.schema/InputOptions :placeholder |Search
          :schema $ quote $ Fn String
            Option $ schema/InputOptions Op
            -> respo.schema/Component
            :generics Op
        'comp-kbd $ %{} 'CodeEntry
          :doc "|Render a keyboard shortcut from key names, joined with +. Options: :class-name and :style."
          :code $ quote $ defcomp comp-kbd (key-names options)
            create-list-element :span
              {}
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-kbd-group) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              -> key-names $ map-indexed $ fn (idx key)
                [] (str idx)
                  if (= idx 0)
                    create-element :kbd $ {} (:class-name style-kbd) (:inner-text key)
                    span ({})
                      span $ {} (:class-name style-kbd-plus) (:aria-hidden |true) (:inner-text |+)
                      create-element :kbd $ {} (:class-name style-kbd) (:inner-text key)
          :examples $ [] $ quote
            comp-kbd ([] |Ctrl |K) None
          :schema $ quote $ Fn (List String) (Option schema/PresentationOptions) (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |render-keys)
            :code $ quote $ let
                html $ respo.render.html/make-string $ comp-kbd ([] |Ctrl |Shift |P) None
              assert= true $ .includes? html |>Ctrl</kbd>
              assert= true $ .includes? html |>P</kbd>
              assert= 2 $ dec $ count (.split html |>+<)
            :tags $ #{} :js-only
        'comp-pagination $ %{} 'CodeEntry
          :doc "|Render page buttons for a 1-based page out of total pages, collapsing distant pages into gaps. Options: :siblings (pages beside the current one, default 1), :on-change (receives the next page and d!), :class-name, and :style."
          :code $ quote $ defcomp comp-pagination (page total options)
            let
                total $ &max 0 total
                page $ &max 1 $ &min page (&max 1 total)
                siblings $ &max 0 $ match options
                  (:some o) (.unwrap-or o.:siblings 1)
                  (:none) 1
              create-list-element :nav
                {} (:aria-label |Pagination)
                  :class-name $ respo-ui.schema/with-class-name (str-spaced style-pagination) (respo-ui.schema/option-field options :class-name)
                  :style $ respo-ui.schema/option-field options :style
                concat
                  [] $ [] |prev $ render-page-button page total (dec page) "|‹" "|Previous page" options
                  -> (pagination-pages page total siblings)
                    map-indexed $ fn (idx n)
                      if (= n 0)
                        [] (str |gap- idx)
                          span $ {} (:class-name style-pagination-gap) (:aria-hidden |true) (:inner-text "|…")
                        [] (str |page- n)
                          render-page-button page total n (str n) (str "|Page " n) options
                  [] $ [] |next $ render-page-button page total (inc page) "|›" "|Next page" options
          :examples $ [] $ quote
            comp-pagination 5 20 $ respo-ui.schema/opts respo-ui.schema/PaginationOptions :siblings 1
          :schema $ quote $ Fn Number Number
            Option $ schema/PaginationOptions Op
            -> respo.schema/Component
            :generics Op
          :tests $ []
            %{} 'TestEntry (:name |render-and-current)
              :code $ quote $ let
                  html $ respo.render.html/make-string $ comp-pagination 5 10 None
                  first-html $ respo.render.html/make-string $ comp-pagination 1 3 None
                assert= true $ .includes? html "|aria-label=\"Pagination\""
                assert= true $ .includes? html "|aria-current=\"page\""
                assert= true $ .includes? html |style-pagination-current
                assert= true $ .includes? html "|…"
                assert= true $ .includes? html "|aria-label=\"Page 10\""
                assert= false $ .includes? html "|disabled=\"true\""
                assert= true $ .includes? first-html "|disabled=\"true\""
              :tags $ #{} :js-only
            %{} 'TestEntry (:name |clamps-out-of-range)
              :code $ quote $ let
                  past-end $ respo.render.html/make-string $ comp-pagination 50 20 None
                  no-pages $ respo.render.html/make-string $ comp-pagination 1 -3 None
                  narrow $ respo.render.html/make-string $ comp-pagination 4 9
                    Some $ respo-ui.schema/PaginationOptions :siblings $ Some -1
                assert= true $ .includes? past-end "|aria-current=\"page\""
                assert= true $ .includes? no-pages "|aria-label=\"Pagination\""
                assert= true $ .includes? narrow "|aria-current=\"page\""
              :tags $ #{} :js-only
        'comp-placeholder $ %{} 'CodeEntry
          :doc "|Render a muted placeholder text block for empty areas."
          :code $ quote $ defcomp comp-placeholder (text)
            div
              {} $ :class-name css-placeholder
              <> text
          :examples $ [] $ quote (comp-placeholder "|Nothing here yet")
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'comp-progress $ %{} 'CodeEntry
          :doc "|Render an accessible progress bar. Value is clamped visually to 0..100; options support :class-name and :style."
          :code $ quote $ defcomp comp-progress (value options)
            div
              {} (:role |progressbar)
                :class-name $ respo-ui.schema/with-class-name (str-spaced style-progress) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              div $ {} (:class-name style-progress-value)
                :style $ {} $ :width
                  str
                    &min 100 $ &max 0 value
                    , |%
          :examples $ [] $ quote (comp-progress 72)
          :schema $ quote $ Fn Number (Option schema/PresentationOptions) (-> respo.schema/Component)
        'comp-radio-group $ %{} 'CodeEntry
          :doc "|Render a controlled radio group from SelectOption items. Options: :name, :label (group aria-label), :vertical?, :disabled, :on-change (receives the picked value and d!), :class-name, and :style."
          :code $ quote $ defcomp comp-radio-group (value items options)
            create-list-element :div
              {} (:role |radiogroup)
                :aria-label $ respo-ui.schema/option-field options :label
                :class-name $ if (respo-ui.schema/field-or options :vertical? false)
                  respo-ui.schema/with-class-name (str-spaced style-radio-group style-radio-group-vertical) (respo-ui.schema/option-field options :class-name)
                  respo-ui.schema/with-class-name (str-spaced style-radio-group) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              -> items $ map $ fn (item)
                let
                    item-value item.:value
                    disabled? $ or (respo-ui.schema/field-or options :disabled false) (.unwrap-or item.:disabled false)
                  [] item-value $ create-element :label
                    {} $ :class-name $ if disabled? (str-spaced style-radio-item style-control-disabled) (str-spaced style-radio-item)
                    input $ {} (:type |radio) (:value item-value)
                      :name $ respo-ui.schema/option-field options :name
                      :checked $ = value item-value
                      :disabled disabled?
                      :class-name style-radio-input
                      :on-change $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op $ -> Unit
                          -> Unit
                        if-let
                          on-change $ respo-ui.schema/option-field options :on-change
                          on-change item-value d!
                          , &unit
                        , &unit
                    span ({}) (<> item.:label)
          :examples $ [] $ quote
            comp-radio-group |calcit
              [] (respo-ui.schema/SelectOption :value |calcit :label |Calcit) (respo-ui.schema/SelectOption :value |clojure :label |Clojure)
              Some $ respo-ui.schema/RadioGroupOptions :name (Some |language) :label $ Some |Language
          :schema $ quote $ Fn String (List schema/SelectOption)
            Option $ schema/RadioGroupOptions Op
            -> respo.schema/Component
            :generics Op
          :tests $ []
            %{} 'TestEntry (:name |render-options)
              :code $ quote $ let
                  items $ [] (respo-ui.schema/SelectOption :value |a :label |Alpha)
                    respo-ui.schema/SelectOption :value |b :label |Beta :disabled $ Some true
                  html $ respo.render.html/make-string $ comp-radio-group |a items
                    Some $ respo-ui.schema/RadioGroupOptions :name (Some |pick) :label (Some "|Pick one") :vertical? $ Some true
                  plain $ respo.render.html/make-string $ comp-radio-group |b items None
                assert= true $ .includes? html "|role=\"radiogroup\""
                assert= true $ .includes? html "|aria-label=\"Pick one\""
                assert= true $ .includes? html "|name=\"pick\""
                assert= true $ .includes? html |style-radio-group-vertical
                assert= true $ .includes? html |>Alpha<
                assert= true $ .includes? html |style-control-disabled
                assert= false $ .includes? plain |style-radio-group-vertical
                assert= false $ .includes? plain |name=
              :tags $ #{} :js-only
            %{} 'TestEntry (:name |conditional-absence)
              :code $ quote $ do
                assert= "|<div class=\"style-radio-group__respo-ui_comp\" data-comp=\"comp-radio-group\" role=\"radiogroup\"><label class=\"style-radio-item__respo-ui_comp\"><input checked=\"true\" class=\"style-radio-input__respo-ui_comp\" type=\"radio\" value=\"a\" ><span><span>Alpha</span></span></label></div>" $ respo.render.html/make-string $ comp-radio-group |a
                  [] $ respo-ui.schema/SelectOption :value |a :label |Alpha
                  , None
                assert= "|<div class=\"style-radio-group__respo-ui_comp style-radio-group-vertical__respo-ui_comp\" data-comp=\"comp-radio-group\" role=\"radiogroup\"><label class=\"style-radio-item__respo-ui_comp style-control-disabled__respo-ui_comp\"><input checked=\"true\" class=\"style-radio-input__respo-ui_comp\" disabled=\"true\" type=\"radio\" value=\"a\" ><span><span>Alpha</span></span></label></div>" $ respo.render.html/make-string $ comp-radio-group |a
                  [] $ respo-ui.schema/SelectOption :value |a :label |Alpha
                  Some $ respo-ui.schema/RadioGroupOptions :vertical? (Some true) :disabled $ Some true
              :tags $ #{} :js-only
        'comp-select $ %{} 'CodeEntry
          :doc "|Render a controlled native select from SelectOption items, each with :value, :label, and optional :disabled. Options: :disabled, :on-change (receives the next value and d!), :class-name, and :style."
          :code $ quote $ defcomp comp-select (value items options)
            create-list-element :select
              {} (:value value)
                :id $ respo-ui.schema/option-field options :id
                :disabled $ respo-ui.schema/field-or options :disabled false
                :class-name $ respo-ui.schema/with-class-name (str-spaced css/select) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
                :on-change $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn Op $ -> Unit
                    -> Unit
                  if-let
                    on-change $ respo-ui.schema/option-field options :on-change
                    on-change
                      match
                        js-nullish->option $ :value e
                        (:some event-value)
                          match event-value
                            (String s) s
                            (Number n) (to-string n)
                            (Bool b) (to-string b)
                            (Tag t) (to-string t)
                            _ |
                        (:none) |
                      fn (op)
                        fn-type $ Fn Op $ -> Unit
                        d! op
                    , &unit
                  , &unit
              -> items $ map $ fn (item)
                let
                    option-value item.:value
                  [] option-value $ option $ {} (:value option-value)
                    :selected $ = value option-value
                    :disabled $ .unwrap-or item.:disabled false
                    :inner-text item.:label
          :examples $ [] $ quote
            comp-select |calcit
              [] $ respo-ui.schema/SelectOption :value |calcit :label |Calcit
              respo-ui.schema/opts respo-ui.schema/SelectOptions
          :schema $ quote $ Fn String (List schema/SelectOption)
            Option $ schema/SelectOptions Op
            -> respo.schema/Component
            :generics Op
            :features :js-ffi
        'comp-skeleton $ %{} 'CodeEntry
          :doc "|Render an animated loading placeholder. Unlabeled skeletons are decorative; pass :label to expose role=status. Options: :kind (:text or :circle), :width, :height, :class-name, and :style."
          :code $ quote $ defcomp comp-skeleton (options)
            div $ {}
              :role $ if
                .some? $ respo-ui.schema/option-field options :label
                , |status |
              :aria-label $ respo-ui.schema/option-field options :label
              :aria-hidden $ .none? $ respo-ui.schema/option-field options :label
              :class-name $ respo-ui.schema/with-class-name
                str-spaced style-skeleton $ if
                  = :circle $ respo-ui.schema/field-or options :kind :text
                  , style-skeleton-circle style-skeleton-text
                respo-ui.schema/option-field options :class-name
              :style $ ui/merge-styles
                assert-type
                  {}
                    :width $ respo-ui.schema/option-field options :width
                    :height $ respo-ui.schema/option-field options :height
                  Map Tag schema/InlineStyleValue
                respo-ui.schema/field-or options :style $ {}
          :examples $ [] $ quote
            comp-skeleton $ respo-ui.schema/opts respo-ui.schema/SkeletonOptions :label "|Loading title" :width |60%
          :schema $ quote $ Fn (Option schema/SkeletonOptions) (-> respo.schema/Component)
        'comp-snippet $ %{} 'CodeEntry
          :doc "|Render plain preformatted code. Options: :class-name and :style."
          :code $ quote $ defcomp comp-snippet (code options)
            div
              {} $ :class-name $ respo-ui.schema/with-class-name (str-spaced css/row css-snippet) (respo-ui.schema/option-field options :class-name)
              pre $ {} (:class-name css/expand)
                :style $ respo-ui.schema/option-field options :style
                :inner-text code
              span
                {} $ :class-name style-copy-wrapper
                comp-copy code
          :examples $ [] $ quote (comp-snippet "|yarn install" None)
          :schema $ quote $ Fn String (Option schema/PresentationOptions) (-> respo.schema/Component)
        'comp-spinner $ %{} 'CodeEntry
          :doc "|Render an accessible loading spinner. Options support :label, :class-name, and :style."
          :code $ quote $ defcomp comp-spinner (options)
            span $ {} (:role |status)
              :aria-label $ respo-ui.schema/field-or options :label |Loading
              :class-name $ respo-ui.schema/with-class-name (str-spaced style-spinner) (respo-ui.schema/option-field options :class-name)
              :style $ respo-ui.schema/option-field options :style
          :examples $ [] $ quote
            comp-spinner $ respo-ui.schema/opts respo-ui.schema/SpinnerOptions :label "|Loading results"
          :schema $ quote $ Fn (Option schema/SpinnerOptions) (-> respo.schema/Component)
        'comp-steps $ %{} 'CodeEntry
          :doc "|Render a step indicator. current is the 0-based active step; earlier steps show as done. Items carry :title and optional :description. Options: :vertical?, :class-name, and :style."
          :code $ quote $ defcomp comp-steps (current items options)
            create-list-element :ol
              {}
                :class-name $ if (respo-ui.schema/field-or options :vertical? false)
                  respo-ui.schema/with-class-name (str-spaced style-steps style-steps-vertical) (respo-ui.schema/option-field options :class-name)
                  respo-ui.schema/with-class-name (str-spaced style-steps) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              -> items $ map-indexed $ fn (idx item)
                [] (str idx)
                  create-element :li
                    .merge
                      {} $ :class-name $ if (= idx current) (str-spaced style-step style-step-current) (str-spaced style-step)
                      if (= idx current)
                        {} $ :aria-current |step
                        {}
                    span $ {}
                      :class-name $ str-spaced style-step-marker $ cond
                          < idx current
                          , style-step-marker-done
                        (= idx current) style-step-marker-current
                        true |
                      :inner-text $ if (< idx current) "|✓" $ str (inc idx)
                    div ({})
                      div $ {} (:class-name style-step-title) (:inner-text item.:title)
                      .map item.:description $ fn (description)
                        div $ {} (:class-name style-step-description) (:inner-text description)
          :examples $ [] $ quote
            comp-steps 1
              [] (respo-ui.schema/StepItem :title |Account) (respo-ui.schema/StepItem :title |Profile) (respo-ui.schema/StepItem :title |Done)
              , None
          :schema $ quote $ Fn Number (List schema/StepItem) (Option schema/StepsOptions) (-> respo.schema/Component)
          :tests $ []
            %{} 'TestEntry (:name |render-status)
              :code $ quote $ let
                  html $ respo.render.html/make-string $ comp-steps 1
                    [] (respo-ui.schema/StepItem :title |Account)
                      respo-ui.schema/StepItem :title |Profile :description $ Some |About
                      respo-ui.schema/StepItem :title |Done
                    Some $ respo-ui.schema/StepsOptions :vertical? $ Some true
                assert= true $ .includes? html |style-step-marker-done
                assert= true $ .includes? html "|>✓<"
                assert= true $ .includes? html "|aria-current=\"step\""
                assert= true $ .includes? html |>About<
                assert= true $ .includes? html |>3<
                assert= true $ .includes? html |style-steps-vertical
              :tags $ #{} :js-only
            %{} 'TestEntry (:name |conditional-absence)
              :code $ quote $ do
                assert= "|<ol class=\"style-steps__respo-ui_comp\" data-comp=\"comp-steps\"><li aria-current=\"step\" class=\"style-step__respo-ui_comp style-step-current__respo-ui_comp\"><span class=\"style-step-marker__respo-ui_comp style-step-marker-current__respo-ui_comp\">1</span><div><div class=\"style-step-title__respo-ui_comp\">A</div></div></li><li class=\"style-step__respo-ui_comp\"><span class=\"style-step-marker__respo-ui_comp \">2</span><div><div class=\"style-step-title__respo-ui_comp\">B</div></div></li></ol>" $ respo.render.html/make-string $ comp-steps 0
                  [] (respo-ui.schema/StepItem :title |A) (respo-ui.schema/StepItem :title |B)
                  , None
                assert= "|<ol class=\"style-steps__respo-ui_comp style-steps-vertical__respo-ui_comp\" data-comp=\"comp-steps\"><li aria-current=\"step\" class=\"style-step__respo-ui_comp style-step-current__respo-ui_comp\"><span class=\"style-step-marker__respo-ui_comp style-step-marker-current__respo-ui_comp\">1</span><div><div class=\"style-step-title__respo-ui_comp\">A</div></div></li><li class=\"style-step__respo-ui_comp\"><span class=\"style-step-marker__respo-ui_comp \">2</span><div><div class=\"style-step-title__respo-ui_comp\">B</div></div></li></ol>" $ respo.render.html/make-string $ comp-steps 0
                  [] (respo-ui.schema/StepItem :title |A) (respo-ui.schema/StepItem :title |B)
                  Some $ respo-ui.schema/StepsOptions :vertical? $ Some true
              :tags $ #{} :js-only
        'comp-switch $ %{} 'CodeEntry
          :doc "|Render a controlled accessible switch backed by a native checkbox. Options: :label, :disabled, :on-change, :class-name, and :style."
          :code $ quote $ defcomp comp-switch (checked options)
            create-list-element :label
              {}
                :class-name $ if (respo-ui.schema/field-or options :disabled false)
                  respo-ui.schema/with-class-name (str-spaced style-switch-label style-control-disabled) (respo-ui.schema/option-field options :class-name)
                  respo-ui.schema/with-class-name (str-spaced style-switch-label) (respo-ui.schema/option-field options :class-name)
                :style $ respo-ui.schema/option-field options :style
              concat
                [] $ [] 0 $ input
                  {} (:type |checkbox) (:checked checked)
                    :disabled $ respo-ui.schema/field-or options :disabled false
                    :aria-label $ respo-ui.schema/option-field options :label
                    :class-name style-switch-input
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn Op $ -> Unit
                        -> Unit
                      if-let
                        on-change $ respo-ui.schema/option-field options :on-change
                        on-change
                          match
                            try-decode-map-as
                              match
                                js-nullish->option $ :checked e
                                (:some checked-value) (or checked-value false)
                                (:none) false
                              , 'Bool
                            (:ok checked-value) checked-value
                            (:err message) (raise message)
                          fn (op)
                            fn-type $ Fn Op $ -> Unit
                            d! op
                        , &unit
                      , &unit
                [] $ [] 1 $ span
                  {} $ :class-name $ if checked (str-spaced style-switch-track style-switch-track-checked) (str-spaced style-switch-track)
                if
                  .some? $ respo-ui.schema/option-field options :label
                  [] $ [] 2 $ span ({})
                    <> $ respo-ui.schema/field-or options :label |
                  []
          :examples $ [] $ quote
            comp-switch false $ respo-ui.schema/opts respo-ui.schema/SwitchOptions :label "|Compact mode"
          :schema $ quote $ Fn Bool
            Option $ schema/SwitchOptions Op
            -> respo.schema/Component
            :generics Op
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ do
              assert= "|<label class=\"style-switch-label__respo-ui_comp\" data-comp=\"comp-switch\"><input class=\"style-switch-input__respo-ui_comp\" type=\"checkbox\" ><span class=\"style-switch-track__respo-ui_comp\"></span></label>" $ respo.render.html/make-string $ comp-switch false None
              assert= "|<label class=\"style-switch-label__respo-ui_comp style-control-disabled__respo-ui_comp\" data-comp=\"comp-switch\"><input aria-label=\"Label\" checked=\"true\" class=\"style-switch-input__respo-ui_comp\" disabled=\"true\" type=\"checkbox\" ><span class=\"style-switch-track__respo-ui_comp style-switch-track-checked__respo-ui_comp\"></span><span><span>Label</span></span></label>" $ respo.render.html/make-string $ comp-switch true
                Some $ respo-ui.schema/SwitchOptions :label (Some |Label) :disabled $ Some true
            :tags $ #{} :js-only
        'comp-tabs $ %{} 'CodeEntry
          :doc "|Render horizontal or vertical tabs from TabRoute items. TabsOptions sets :selected, :vertical?, :width, and styles; on-route receives the clicked TabRoute."
          :code $ quote $ defcomp comp-tabs (options tabs on-route)
            let
                selected options.:selected
                vertical? $ .unwrap-or options.:vertical? false
              [] (effect-tab-highlight selected vertical?)
                div
                  {}
                    :class-name $ str-spaced style-tabs (if vertical? css/column css/row) (.unwrap-or options.:class-name |)
                    :style $ ui/merge-styles
                      assert-type
                        if (.some? options.:width)
                          {} $ :width $ .unwrap-or options.:width 0
                          {}
                        Map Tag schema/InlineStyleValue
                      if (.some? options.:style) (.unwrap options.:style) ({})
                  div $ {} $ :class-name
                    if vertical? (str-spaced style-tab-highlight style-tab-vertical-highlight) (str-spaced style-tab-highlight)
                  , & $ -> tabs $ map
                    fn (item)
                      fn-type $ Fn (schema/TabRoute Value) (-> respo.schema/Element)
                      match item $
                        :tab value display
                        let
                            selected? $ and (.some? selected)
                              &= (.unwrap selected) value
                          div
                            {}
                              :class-name $ if selected?
                                str-spaced css-tab (.unwrap-or options.:tab-class-name |) style-selected-tab
                                str-spaced css-tab $ .unwrap-or options.:tab-class-name |
                              :style $ ui/merge-styles
                                if (.some? options.:tab-style) (.unwrap options.:tab-style) ({})
                                if selected?
                                  if (.some? options.:selected-tab-style) (.unwrap options.:selected-tab-style) ({})
                                  {}
                              :on-click $ fn (e d!)
                                fn-type $ Fn respo.schema/RespoEvent
                                  Fn Op $ -> Unit
                                  -> Unit
                                on-route item $ fn (op)
                                  fn-type $ Fn Op $ -> Unit
                                  d! op
                            <> display
          :examples $ [] $ quote
            comp-tabs
              respo-ui.schema/TabsOptions :selected $ Some :book
              [] (respo-ui.schema/TabRoute :tab :book |Book) (respo-ui.schema/TabRoute :tab :card |Card)
              fn (route d!)
                fn-type $ Fn (schema/TabRoute Tag)
                  Fn (schema/TabRoute Tag) (-> Unit)
                  -> Unit
                d! route
          :schema $ quote $ Fn (schema/TabsOptions Value)
            List $ schema/TabRoute Value
            Fn (schema/TabRoute Value)
              Fn Op $ -> Unit
              -> Unit
            -> respo.schema/Component
            :generics Value Op
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ let
                callback $ fn (route d!)
                  fn-type $ Fn (schema/TabRoute Tag)
                    Fn Tag $ -> Unit
                    -> Unit
                  , &unit
              assert= "|<div class=\"style-tabs__respo-ui_comp row__respo-ui_css \" data-comp=\"comp-tabs\"><div class=\"style-tab-highlight__respo-ui_comp\"></div><div class=\"css-tab__respo-ui_comp \"><span>Alpha</span></div></div>" $ respo.render.html/make-string $ comp-tabs
                assert-type (respo-ui.schema/TabsOptions) (schema/TabsOptions Tag)
                [] $ respo-ui.schema/TabRoute :tab :a |Alpha
                , callback
              assert= "|<div class=\"style-tabs__respo-ui_comp column__respo-ui_css \" data-comp=\"comp-tabs\"><div class=\"style-tab-highlight__respo-ui_comp style-tab-vertical-highlight__respo-ui_comp\"></div><div class=\"css-tab__respo-ui_comp  style-selected-tab__respo-ui_comp\"><span>Alpha</span></div></div>" $ respo.render.html/make-string $ comp-tabs
                assert-type
                  respo-ui.schema/TabsOptions :vertical? (Some true) :selected $ Some :a
                  schema/TabsOptions Tag
                [] $ respo-ui.schema/TabRoute :tab :a |Alpha
                , callback
            :tags $ #{} :js-only
        'comp-tag $ %{} 'CodeEntry
          :doc "|Render a small semantic tag. Kinds are :info, :success, :warning, and :error; any other tag uses the neutral style. ButtonOptions :on-click, :class-name, and :style apply."
          :code $ quote $ defcomp comp-tag (kind content options)
            div
              {}
                :class-name $ respo-ui.schema/with-class-name
                  str-spaced style-tag $ match kind (:info style-tag-info) (:success style-tag-success) (:warning style-tag-warning) (:error style-tag-error) (_ |)
                  respo-ui.schema/option-field options :class-name
                :style $ respo-ui.schema/option-field options :style
                :on-click $ respo-ui.schema/option-field options :on-click
              render-content content
          :examples $ [] $ quote (comp-tag :success |Stable None)
          :schema $ quote $ Fn Tag schema/Content (Option schema/ButtonOptions) (-> respo.schema/Component)
        'comp-textarea $ %{} 'CodeEntry
          :doc "|Render a controlled textarea. Pass the current value and optional :placeholder, :disabled, :on-input, :class-name, and :style."
          :code $ quote $ defcomp comp-textarea (value options)
            textarea $ {} (:value value)
              :id $ respo-ui.schema/option-field options :id
              :placeholder $ respo-ui.schema/option-field options :placeholder
              :disabled $ respo-ui.schema/field-or options :disabled false
              :class-name $ respo-ui.schema/with-class-name (str-spaced css/textarea) (respo-ui.schema/option-field options :class-name)
              :style $ respo-ui.schema/option-field options :style
              :on-input $ input-handler options
          :examples $ [] $ quote
            comp-textarea |notes $ respo-ui.schema/opts respo-ui.schema/InputOptions :placeholder |Notes
          :schema $ quote $ Fn String
            Option $ schema/InputOptions Op
            -> respo.schema/Component
            :generics Op
        'comp-time $ %{} 'CodeEntry
          :doc "|Render a time string, parsed with dayjs. Today's times show only the clock time; other days show the date and weekday."
          :code $ quote $ defcomp comp-time (time)
            let
                mark $ format-time-mark time
              span $ {} (:class-name css/font-fancy) (:title time) (:inner-text mark)
                :on-click $ fn (e d!) (js/console.log :time time) &unit
          :examples $ [] $ quote (comp-time |2026-10-20T08:00:00Z)
          :schema $ quote $ Fn String (-> respo.schema/Component) (:features :js-ffi)
        'comp-tooltip $ %{} 'CodeEntry
          :doc "|Show a CSS-only tooltip when the content is hovered or focused. Options: :placement (:top by default, or :bottom), :class-name, and :style."
          :code $ quote $ defcomp comp-tooltip (content tip options)
            span
              {}
                :class-name $ respo-ui.schema/with-class-name
                  str-spaced style-tooltip $ match (respo-ui.schema/field-or options :placement :top) (:bottom style-tooltip-bottom) (_ |)
                  respo-ui.schema/option-field options :class-name
                :style $ respo-ui.schema/option-field options :style
              render-content content
              span $ {} (:role |tooltip) (:class-name style-tooltip-tip) (:inner-text tip)
          :examples $ [] $ quote
            comp-tooltip |Save "|Saves the draft" $ respo-ui.schema/opts respo-ui.schema/TooltipOptions :placement :bottom
          :schema $ quote $ Fn schema/Content String (Option schema/TooltipOptions) (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |render-tip)
            :code $ quote $ let
                html $ respo.render.html/make-string $ comp-tooltip |Save |Hint
                  Some $ respo-ui.schema/TooltipOptions :placement $ Some :bottom
                top $ respo.render.html/make-string $ comp-tooltip |Save |Hint None
              assert= true $ .includes? html "|role=\"tooltip\""
              assert= true $ .includes? html |>Hint<
              assert= true $ .includes? html |style-tooltip-bottom
              assert= false $ .includes? top |style-tooltip-bottom
            :tags $ #{} :js-only
        'copy-handler $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn copy-handler (code)
            let
                copy-fn $ js-cast copy! $ Fn String (-> Unit) (:features :js-ffi)
              fn (e d!) (copy-fn code) &unit
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/EventHandler) (:features :js-ffi)
        'css-item-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-item-label
            {} $ |$0 $ {} (:font-size tokens/text-xs) (:font-weight tokens/weight-medium) (:line-height tokens/leading-normal) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'css-placeholder $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-placeholder
            {} $ |$0 $ ui/merge-styles ui/center
              {} (:padding tokens/space-4) (:font-size tokens/text-sm) (:font-style |italic) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'css-snippet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-snippet
            {}
              |& $ {} (:position :relative) (:margin 0) (:padding "|8px 36px 8px 12px") (:border-radius tokens/radius-md) (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:white-space :pre) (:overflow-x :auto) (:color tokens/color-text) (:background-color tokens/color-surface-subtle)
                :border $ str "|1px solid " tokens/color-border
              "|& > pre" $ {} $ :margin 0
          :examples $ []
          :schema $ quote String
        'css-tab $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-tab
            {}
              |$0 $ {} (:padding "|0 12px") (:border-radius tokens/radius-sm) (:font-family tokens/font-sans) (:font-size tokens/text-md) (:line-height tokens/control-md) (:color tokens/color-text-secondary) (:cursor :pointer) (:user-select :none) (:transition tokens/transition-colors)
              |$0:hover $ {} (:color tokens/color-text) (:background-color tokens/color-surface-subtle)
          :examples $ []
          :schema $ quote String
        'effect-dataset-text $ %{} 'CodeEntry
          :doc "|Respo does not support dataset from attribute, write with effect"
          :code $ quote $ defeffect effect-dataset-text (text) (action el at?)
            when
              or (= action :update) (= action :mount)
              browser/element-data-set! (respo-browser/host-element el) |text text
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :js-ffi)
        'effect-tab-highlight $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-tab-highlight (selected vertical?) (action el at?)
            when
              or (= action :mount) (= action :update)
              let
                  root $ respo-browser/host-element el
                  target $ browser/element-query-selector root $ str |. style-selected-tab
                  cursor $ browser/element-query-selector root $ str |. style-tab-highlight
                if
                  and (.some? target) (.some? cursor)
                  let
                      target $ .unwrap target
                      cursor $ .unwrap cursor
                    if vertical?
                      do
                        browser/element-set-style! cursor |top $ str (target :offset-top) |px
                        browser/element-set-style! cursor |bottom |0px
                        browser/element-set-style! cursor |height $ str (target :client-height) |px
                      do
                        browser/element-set-style! cursor |left $ str (target :offset-left) |px
                        browser/element-set-style! cursor |width $ str (target :client-width) |px
                  when (not vertical?)
                    if (.some? cursor)
                      browser/element-set-style! (.unwrap cursor) |width |0px
          :examples $ []
          :schema $ quote $ Fn Value Bool (-> respo.schema/Effect) (:generics Value) (:features :js-ffi)
        'format-time-mark $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-time-mark (time)
            let
                factory $ js-cast dayjs 'DayjsFactoryHost
                dayjs-fn $ js-cast dayjs $ Fn String (-> JsObject) (:features :js-ffi)
                plugin is-today
                _ $ factory.extend! plugin
                now $ js-cast (dayjs-fn time) 'DayjsHost
              if (now.is-today?)
                str "|Today " $ now.format |HH:mm
                now.format "|MM-DD ddd"
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'input-handler $ %{} 'CodeEntry
          :doc "|Optional event handler for comp-input and comp-textarea: :on-change gets the text value, otherwise the raw :on-input handler is used; none when neither is set."
          :code $ quote $ defn input-handler (options)
            match options
              (:some o)
                match o.:on-change
                  (:some on-change)
                    Some $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn Op $ -> Unit
                        -> Unit
                      on-change
                        match
                          js-nullish->option $ :value e
                          (:some event-value)
                            match event-value
                              (String s) s
                              (Number n) (to-string n)
                              (Bool b) (to-string b)
                              (Tag t) (to-string t)
                              _ |
                          (:none) |
                        , d!
                  (:none) o.:on-input
              (:none) None
          :examples $ []
          :schema $ quote $ Fn
            Option $ schema/InputOptions Op
            -> $ Option $ Fn respo.schema/RespoEvent
              Fn Op $ -> Unit
              -> Unit
            :generics Op
            :features :js-ffi
        'literal? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn literal? (v)
            match v
              (String _) true
              (Tag _) true
              (Number _) true
              (Bool _) true
              _ false
          :examples $ []
          :schema $ quote $ Fn schema/Content (-> Bool)
        'pagination-pages $ %{} 'CodeEntry
          :doc "|Page numbers shown by comp-pagination for a 1-based page, the total page count, and how many siblings sit beside the current page. 0 marks a collapsed gap."
          :code $ quote $ defn pagination-pages (page total siblings)
            let
                window $ inc $ * 2 siblings
              if
                <= total $ + window 4
                range 1 $ inc total
                let
                    start $ &max 2 $ &min (- page siblings) (- total window)
                    end $ dec $ + start window
                  concat ([] 1)
                    cond
                        = start 2
                        []
                      (= start 3) ([] 2)
                      true $ [] 0
                    range start $ inc end
                    cond
                        = end $ dec total
                        []
                      (= end (- total 2))
                        [] $ dec total
                      true $ [] 0
                    [] total
          :examples $ [] $ quote (pagination-pages 5 20 1)
          :schema $ quote $ Fn Number Number Number
            -> $ List Number
          :tests $ [] $ %{} 'TestEntry (:name |window-and-gaps)
            :code $ quote $ do
              assert= ([] 1 2 3 4 5) (pagination-pages 3 5 1)
              assert= ([] 1 2 3 4 5 6 7) (pagination-pages 1 7 1)
              assert= ([] 1 2 3 4 0 10) (pagination-pages 1 10 1)
              assert= ([] 1 0 4 5 6 0 10) (pagination-pages 5 10 1)
              assert= ([] 1 2 3 4 5 0 10) (pagination-pages 4 10 1)
              assert= ([] 1 0 7 8 9 10) (pagination-pages 10 10 1)
              assert=
                [] 1 0 8 9 10 11 12 0 20
                pagination-pages 10 20 2
            :tags $ #{} :boundary
        'render-content $ %{} 'CodeEntry
          :doc "|Render component content: scalars become a text node, Element and Component are returned as they are."
          :code $ quote $ defn render-content (content)
            match content
              (String s) (<> s)
              (Number n)
                <> $ str n
              (Tag t)
                <> $ to-string t
              (Bool b)
                <> $ str b
              (Element e) e
              (Component c) c
          :examples $ []
          :schema $ quote $ Fn schema/Content (-> schema/ContentNode)
          :tests $ [] $ %{} 'TestEntry (:name |renders-scalars-and-keeps-nodes)
            :code $ quote $ let
                element $ respo.core/div $ {}
              match (render-content element)
                (Element actual)
                  assert |element-identity $ identical? element actual
                (Component actual) (assert |element-kind false)
              match (render-content |text)
                (Element node)
                  assert=
                    :attrs $ <> |text
                    :attrs node
                (Component node) (assert |scalar-must-render-as-element false)
              match (render-content 12)
                (Element node)
                  assert=
                    :attrs $ <> |12
                    :attrs node
                (Component node) (assert |scalar-must-render-as-element false)
              match (render-content :tag)
                (Element node)
                  assert=
                    :attrs $ <> |tag
                    :attrs node
                (Component node) (assert |scalar-must-render-as-element false)
              match (render-content true)
                (Element node)
                  assert=
                    :attrs $ <> |true
                    :attrs node
                (Component node) (assert |scalar-must-render-as-element false)
              match (render-content false)
                (Element node)
                  assert=
                    :attrs $ <> |false
                    :attrs node
                (Component node) (assert |scalar-must-render-as-element false)
              match (render-content |)
                (Element node)
                  assert=
                    :attrs $ <> |
                    :attrs node
                (Component node) (assert |scalar-must-render-as-element false)
            :tags $ #{} :unit
        'render-page-button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-page-button (page total target text label options)
            let
                current? $ and (= target page)
                  = text $ str target
                disabled? $ or (< target 1) (> target total)
              button $ .merge
                {} (:type |button) (:inner-text text) (:aria-label label) (:disabled disabled?)
                  :class-name $ if current? (str-spaced style-pagination-item style-pagination-current) (str-spaced style-pagination-item)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn Op $ -> Unit
                      -> Unit
                    if-let
                      on-change $ respo-ui.schema/option-field options :on-change
                      if
                        and (not current?) (not disabled?)
                        on-change target d!
                        , &unit
                      , &unit
                    , &unit
                if current?
                  {} $ :aria-current |page
                  {}
          :examples $ []
          :schema $ quote $ Fn Number Number Number String String
            Option $ schema/PaginationOptions Op
            -> respo.schema/Element
            :generics Op
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ do
              assert= "|<button aria-label=\"Two\" class=\"style-pagination-item__respo-ui_comp\" type=\"button\">2</button>" $ respo.render.html/make-string $ render-page-button 1 3 2 |2 |Two None
              assert= "|<button aria-current=\"page\" aria-label=\"Two\" class=\"style-pagination-item__respo-ui_comp style-pagination-current__respo-ui_comp\" type=\"button\">2</button>" $ respo.render.html/make-string $ render-page-button 2 3 2 |2 |Two None
            :tags $ #{} :js-only
        'style-alert $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-alert
            {} $ |& $ {} (:padding "|10px 12px") (:border "|1px solid transparent") (:border-radius tokens/radius-lg) (:font-size tokens/text-md) (:line-height tokens/leading-normal)
          :examples $ []
          :schema $ quote String
        'style-alert-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-alert-error
            {} $ |& $ {} (:color tokens/color-danger-text) (:background-color tokens/color-danger-soft) (:border-color tokens/color-danger-border)
          :examples $ []
          :schema $ quote String
        'style-alert-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-alert-info
            {} $ |& $ {} (:color tokens/color-info-text) (:background-color tokens/color-info-soft) (:border-color tokens/color-info-border)
          :examples $ []
          :schema $ quote String
        'style-alert-success $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-alert-success
            {} $ |& $ {} (:color tokens/color-success-text) (:background-color tokens/color-success-soft) (:border-color tokens/color-success-border)
          :examples $ []
          :schema $ quote String
        'style-alert-warning $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-alert-warning
            {} $ |& $ {} (:color tokens/color-warning-text) (:background-color tokens/color-warning-soft) (:border-color tokens/color-warning-border)
          :examples $ []
          :schema $ quote String
        'style-attributes-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-attributes-title
            {} $ |$0 $ {} (:margin-bottom tokens/space-2) (:font-size tokens/text-lg) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight)
          :examples $ []
          :schema $ quote String
        'style-avatar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-avatar
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:justify-content :center) (:flex-shrink |0) (:width tokens/control-md) (:height tokens/control-md) (:overflow :hidden) (:border-radius tokens/radius-full) (:font-family tokens/font-sans) (:font-size tokens/text-xs) (:font-weight tokens/weight-semibold) (:text-transform :uppercase) (:color tokens/color-primary-active) (:background-color tokens/color-primary-soft)
              :box-shadow $ str "|inset 0 0 0 1px " tokens/color-primary-border
          :examples $ []
          :schema $ quote String
        'style-avatar-image $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-avatar-image
            {} $ |& $ {} (:width |100%) (:height |100%) (:object-fit :cover)
          :examples $ []
          :schema $ quote String
        'style-avatar-large $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-avatar-large
            {} $ |& $ {} (:width tokens/control-lg) (:height tokens/control-lg) (:font-size tokens/text-md)
          :examples $ []
          :schema $ quote String
        'style-avatar-small $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-avatar-small
            {} $ |& $ {} (:width tokens/control-sm) (:height tokens/control-sm) (:font-size |10px)
          :examples $ []
          :schema $ quote String
        'style-badge $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-badge
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:justify-content :center) (:box-sizing :border-box) (:min-width tokens/space-5) (:height tokens/space-5) (:padding "|0 6px") (:border-radius tokens/radius-full) (:font-size tokens/text-xs) (:font-weight tokens/weight-medium) (:line-height |1) (:white-space :nowrap) (:color tokens/color-text-secondary) (:background-color tokens/color-surface-muted)
          :examples $ []
          :schema $ quote String
        'style-badge-dot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-badge-dot
            {} $ |& $ {} (:min-width tokens/space-2) (:width tokens/space-2) (:height tokens/space-2) (:padding 0) (:border-radius tokens/radius-full)
          :examples $ []
          :schema $ quote String
        'style-badge-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-badge-error
            {} $ |& $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-danger)
          :examples $ []
          :schema $ quote String
        'style-badge-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-badge-info
            {} $ |& $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-info)
          :examples $ []
          :schema $ quote String
        'style-badge-success $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-badge-success
            {} $ |& $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-success)
          :examples $ []
          :schema $ quote String
        'style-badge-warning $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-badge-warning
            {} $ |& $ {} (:color tokens/color-warning-text) (:background-color tokens/color-warning)
          :examples $ []
          :schema $ quote String
        'style-breadcrumb $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-breadcrumb
            {} $ |& $ {} (:font-size tokens/text-md) (:line-height tokens/leading-normal)
          :examples $ []
          :schema $ quote String
        'style-breadcrumb-current $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-breadcrumb-current
            {} $ |& $ {} (:font-weight tokens/weight-medium) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-breadcrumb-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-breadcrumb-item
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:gap tokens/space-1-5) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-breadcrumb-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-breadcrumb-link
            {}
              |& $ {} (:color :inherit) (:text-decoration :none) (:border-radius tokens/radius-sm) (:transition tokens/transition-colors)
              |&:hover $ {} (:color tokens/color-primary) (:text-decoration :underline)
              |&:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring)
          :examples $ []
          :schema $ quote String
        'style-breadcrumb-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-breadcrumb-list
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:gap tokens/space-1-5) (:margin 0) (:padding 0) (:list-style :none)
          :examples $ []
          :schema $ quote String
        'style-breadcrumb-separator $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-breadcrumb-separator
            {} $ |& $ {} (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card
            {} $ |& $ {} (:overflow :hidden) (:border-radius tokens/radius-lg) (:background-color tokens/color-surface) (:box-shadow tokens/shadow-xs)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-card-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-body
            {} $ |& $ {} (:padding tokens/space-4) (:font-size tokens/text-md) (:line-height tokens/leading-normal)
          :examples $ []
          :schema $ quote String
        'style-card-footer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-footer
            {} $ |& $ {} (:padding "|10px 16px") (:background-color tokens/color-surface-subtle)
              :border-top $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-card-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-title
            {} $ |& $ {} (:padding "|12px 16px") (:font-size tokens/text-lg) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight) (:color tokens/color-text)
              :border-bottom $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-catoptric $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-catoptric
            {} $ |&::before $ {} (:content "|attr(data-text)")
          :examples $ []
          :schema $ quote String
        'style-close $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-close
            {}
              |& $ {} (:display :inline-flex) (:align-items :center) (:justify-content :center) (:width tokens/control-sm) (:height tokens/control-sm) (:border-radius tokens/radius-sm) (:font-size tokens/text-md) (:line-height |1) (:color tokens/color-text-muted) (:cursor :pointer) (:user-select :none) (:transition tokens/transition-colors)
              |&:hover $ {} (:color tokens/color-text) (:background-color tokens/color-surface-muted)
              |&:active $ {} (:color tokens/color-danger-text) (:background-color tokens/color-danger-soft)
              |&:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring)
          :examples $ []
          :schema $ quote String
        'style-collapse $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-collapse
            {} $ |& $ {} (:overflow :hidden) (:border-radius tokens/radius-lg) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-collapse-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-collapse-body
            {} $ |& $ {} (:padding "|0 16px 12px") (:font-size tokens/text-md) (:line-height tokens/leading-normal) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-collapse-summary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-collapse-summary
            {}
              |& $ {} (:padding "|10px 16px") (:font-size tokens/text-md) (:font-weight tokens/weight-medium) (:line-height tokens/leading-normal) (:cursor :pointer) (:list-style-position :inside) (:transition tokens/transition-colors)
              |&:hover $ {} $ :background-color tokens/color-surface-subtle
              |&:focus-visible $ {} (:outline :none)
                :box-shadow $ str "|inset " tokens/focus-ring
          :examples $ []
          :schema $ quote String
        'style-control-disabled $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-control-disabled
            {} $ |& $ {} (:opacity |0.5) (:cursor :not-allowed)
          :examples $ []
          :schema $ quote String
        'style-copy-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-copy-container
            {}
              |& $ {} (:display :inline-flex) (:align-items :center) (:justify-content :center) (:width tokens/control-sm) (:height tokens/control-sm) (:border-radius tokens/radius-sm) (:cursor :pointer) (:transition tokens/transition-colors)
              |&:hover $ {} $ :background-color tokens/color-surface-muted
          :examples $ []
          :schema $ quote String
        'style-copy-outline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-copy-outline
            {}
              |& $ {} (:position :relative) (:width tokens/space-3) (:height tokens/space-3) (:border-radius |2px) (:cursor :pointer)
                :border $ str "|1.5px solid " tokens/color-text-muted
                :outline $ str "|1px solid " tokens/color-surface
              |&:active $ {} $ :border-color tokens/color-text
          :examples $ []
          :schema $ quote String
        'style-copy-wrapper $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-copy-wrapper
            {} $ |& $ {} (:position :absolute) (:top tokens/space-1) (:right tokens/space-1)
          :examples $ []
          :schema $ quote String
        'style-divider $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-divider
            {} $ |& $ {} (:width |100%) (:height |1px) (:margin "|12px 0") (:background-color tokens/color-border)
          :examples $ []
          :schema $ quote String
        'style-divider-vertical $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-divider-vertical
            {} $ |& $ {} (:display :inline-block) (:width |1px) (:height |1em) (:margin "|0 12px") (:vertical-align :middle) (:background-color tokens/color-border)
          :examples $ []
          :schema $ quote String
        'style-empty $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-empty
            {} $ |& $ {} (:display :flex) (:flex-direction :column) (:align-items :center) (:justify-content :center) (:min-height |160px) (:padding tokens/space-6) (:border-radius tokens/radius-lg) (:text-align :center) (:background-color tokens/color-surface-subtle)
              :border $ str "|1px dashed " tokens/color-border-strong
          :examples $ []
          :schema $ quote String
        'style-empty-description $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-empty-description
            {} $ |& $ {} (:margin-top tokens/space-1) (:margin-bottom tokens/space-3) (:font-size tokens/text-sm) (:line-height tokens/leading-normal) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-empty-icon $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-empty-icon
            {} $ |& $ {} (:margin-bottom tokens/space-3) (:font-size tokens/text-3xl) (:line-height |1) (:color tokens/color-text-disabled)
          :examples $ []
          :schema $ quote String
        'style-empty-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-empty-title
            {} $ |& $ {} (:font-size tokens/text-lg) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-field
            {} $ |& $ {} (:display :flex) (:flex-direction :column) (:gap tokens/space-1-5)
          :examples $ []
          :schema $ quote String
        'style-field-description $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-field-description
            {} $ |& $ {} (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-field-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-field-error
            {} $ |& $ {} (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:color tokens/color-danger-text)
          :examples $ []
          :schema $ quote String
        'style-field-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-field-label
            {} $ |& $ {} (:font-size tokens/text-sm) (:font-weight tokens/weight-medium) (:line-height tokens/leading-normal) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-field-required $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-field-required
            {} $ |& $ {} (:margin-left tokens/space-1) (:color tokens/color-danger-text)
          :examples $ []
          :schema $ quote String
        'style-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-item
            {}
              |$0 $ {} (:min-height |72px) (:padding tokens/space-2) (:border-radius tokens/radius-md) (:background-color tokens/color-surface-subtle) (:transition tokens/transition-colors)
              |$0:hover $ {} (:background-color tokens/color-surface) (:box-shadow tokens/shadow-sm)
          :examples $ []
          :schema $ quote String
        'style-kbd $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-kbd
            {} $ |& $ {} (:display :inline-block) (:min-width tokens/space-5) (:padding "|1px 6px") (:border-radius tokens/radius-sm) (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:text-align :center) (:color tokens/color-text) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border-strong
              :box-shadow $ str "|inset 0 -1px 0 " tokens/color-border-strong
          :examples $ []
          :schema $ quote String
        'style-kbd-group $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-kbd-group
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:gap tokens/space-1)
          :examples $ []
          :schema $ quote String
        'style-kbd-plus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-kbd-plus
            {} $ |& $ {} (:margin-right tokens/space-1) (:font-size tokens/text-xs) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-pagination $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pagination
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:gap tokens/space-1)
          :examples $ []
          :schema $ quote String
        'style-pagination-current $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pagination-current
            {}
              |&& $ {} (:cursor :default) (:color tokens/color-text-inverse) (:background-color tokens/color-primary) (:border-color tokens/color-primary)
              "|&&:hover:not(:disabled)" $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-primary-hover)
          :examples $ []
          :schema $ quote String
        'style-pagination-gap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pagination-gap
            {} $ |& $ {} (:min-width tokens/control-sm) (:text-align :center) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-pagination-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pagination-item
            {}
              |& $ {} (:box-sizing :border-box) (:min-width tokens/control-md) (:height tokens/control-md) (:padding "|0 8px") (:border-radius tokens/radius-md) (:font-family tokens/font-sans) (:font-size tokens/text-md) (:color tokens/color-text) (:background-color tokens/color-surface) (:cursor :pointer) (:transition tokens/transition-colors)
                :border $ str "|1px solid " tokens/color-border-strong
              "|&:hover:not(:disabled)" $ {} (:color tokens/color-primary) (:border-color tokens/color-primary)
              |&:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring)
              |&:disabled $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:background-color tokens/color-surface-muted) (:border-color tokens/color-border)
          :examples $ []
          :schema $ quote String
        'style-progress $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-progress
            {} $ |& $ {} (:width |100%) (:height tokens/space-2) (:overflow :hidden) (:border-radius tokens/radius-full) (:background-color tokens/color-surface-muted)
          :examples $ []
          :schema $ quote String
        'style-progress-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-progress-value
            {} $ |& $ {} (:height |100%) (:border-radius |inherit) (:background-color tokens/color-primary)
              :transition $ str "|width " tokens/duration-normal "| " tokens/ease
          :examples $ []
          :schema $ quote String
        'style-radio-group $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-radio-group
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:gap "|8px 16px")
          :examples $ []
          :schema $ quote String
        'style-radio-group-vertical $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-radio-group-vertical
            {} $ |& $ {} (:flex-direction :column) (:align-items :flex-start) (:gap tokens/space-2)
          :examples $ []
          :schema $ quote String
        'style-radio-input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-radio-input
            {}
              |& $ {} (:margin 0) (:width tokens/space-4) (:height tokens/space-4) (:cursor :inherit) (:accent-color tokens/color-primary)
              |&:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring) (:border-radius tokens/radius-full)
          :examples $ []
          :schema $ quote String
        'style-radio-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-radio-item
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:gap tokens/space-2) (:font-size tokens/text-md) (:line-height tokens/leading-normal) (:cursor :pointer)
          :examples $ []
          :schema $ quote String
        'style-selected-tab $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-selected-tab
            {} $ |&& $ {} (:color tokens/color-primary) (:font-weight tokens/weight-medium)
          :examples $ []
          :schema $ quote String
        'style-skeleton $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-skeleton
            {}
              |& $ {} (:display :block) (:background-color tokens/color-surface-muted)
                :animation "|respo-ui-skeleton 1.2s ease-in-out infinite alternate"
              "|@keyframes respo-ui-skeleton" $ {}
                |from $ {} $ :opacity 0.45
                |to $ {} $ :opacity 1
          :examples $ []
          :schema $ quote String
        'style-skeleton-circle $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-skeleton-circle
            {} $ |& $ {} (:width tokens/control-md) (:height tokens/control-md) (:border-radius tokens/radius-full)
          :examples $ []
          :schema $ quote String
        'style-skeleton-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-skeleton-text
            {} $ |& $ {} (:width |100%) (:height tokens/space-3) (:border-radius tokens/radius-sm)
          :examples $ []
          :schema $ quote String
        'style-spinner $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-spinner
            {}
              |& $ {} (:display :inline-block) (:box-sizing :border-box) (:width tokens/space-4) (:height tokens/space-4) (:border-radius tokens/radius-full) (:vertical-align :middle) (:border-width |2px) (:border-style :solid) (:animation "|respo-ui-spin 700ms linear infinite")
                :border-color $ str tokens/color-primary "| " tokens/color-primary-border "| " tokens/color-primary-border "| " tokens/color-primary-border
              "|@keyframes respo-ui-spin" $ {} $ |to
                {} $ :transform "|rotate(360deg)"
          :examples $ []
          :schema $ quote String
        'style-step $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step
            {} $ |& $ {} (:display :flex) (:align-items :flex-start) (:gap tokens/space-2) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-step-current $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step-current
            {} $ |& $ {} (:font-weight tokens/weight-medium) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-step-description $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step-description
            {} $ |& $ {} (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:font-weight tokens/weight-regular) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-step-marker $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step-marker
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:justify-content :center) (:flex-shrink |0) (:box-sizing :border-box) (:width tokens/control-sm) (:height tokens/control-sm) (:border-radius tokens/radius-full) (:font-size tokens/text-xs) (:color tokens/color-text-secondary) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border-strong
          :examples $ []
          :schema $ quote String
        'style-step-marker-current $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step-marker-current
            {} $ |& $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-primary) (:border-color tokens/color-primary)
          :examples $ []
          :schema $ quote String
        'style-step-marker-done $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step-marker-done
            {} $ |& $ {} (:color tokens/color-primary-active) (:background-color tokens/color-primary-soft) (:border-color tokens/color-primary)
          :examples $ []
          :schema $ quote String
        'style-step-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-step-title
            {} $ |& $ {} (:font-size tokens/text-md) (:line-height tokens/control-sm)
          :examples $ []
          :schema $ quote String
        'style-steps $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-steps
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:gap "|12px 24px") (:margin 0) (:padding 0) (:list-style :none)
          :examples $ []
          :schema $ quote String
        'style-steps-vertical $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-steps-vertical
            {} $ |& $ {} (:flex-direction :column) (:gap tokens/space-4)
          :examples $ []
          :schema $ quote String
        'style-switch-input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-switch-input
            {} $ |& $ {} (:position :absolute) (:top 0) (:left 0) (:width |1px) (:height |1px) (:margin 0) (:opacity 0) (:pointer-events :none)
          :examples $ []
          :schema $ quote String
        'style-switch-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-switch-label
            {}
              |& $ {} (:position :relative) (:display :inline-flex) (:align-items :center) (:gap tokens/space-2) (:font-size tokens/text-md) (:cursor :pointer) (:user-select :none)
              "|& > input:focus-visible + span" $ {} $ :box-shadow tokens/focus-ring
          :examples $ []
          :schema $ quote String
        'style-switch-track $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-switch-track
            {}
              |& $ {} (:position :relative) (:display :inline-block) (:flex-shrink 0) (:width |36px) (:height tokens/space-5) (:border-radius tokens/radius-full) (:background-color tokens/color-border-strong)
                :transition $ str "|background-color " tokens/duration-fast "| " tokens/ease
              |&::after $ {} (:content "|\"\"") (:position :absolute) (:top |2px) (:left |2px) (:width tokens/space-4) (:height tokens/space-4) (:border-radius tokens/radius-full) (:background-color tokens/color-surface) (:box-shadow tokens/shadow-sm)
                :transition $ str "|transform " tokens/duration-fast "| " tokens/ease
          :examples $ []
          :schema $ quote String
        'style-switch-track-checked $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-switch-track-checked
            {}
              |& $ {} $ :background-color tokens/color-primary
              |&::after $ {} $ :transform "|translateX(16px)"
          :examples $ []
          :schema $ quote String
        'style-tab-highlight $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tab-highlight
            {} $ |& $ {} (:position :absolute) (:bottom 0) (:left 0) (:min-width 0) (:height |2px) (:border-radius |2px) (:background-color tokens/color-primary)
              :transition $ str "|left " tokens/duration-normal "| " tokens/ease "|, width " tokens/duration-normal "| " tokens/ease "|, top " tokens/duration-normal "| " tokens/ease "|, height " tokens/duration-normal "| " tokens/ease
          :examples $ []
          :schema $ quote String
        'style-tab-vertical-highlight $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tab-vertical-highlight
            {} $ |div& $ {} (:width |2px) (:left 0)
          :examples $ []
          :schema $ quote String
        'style-tabs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tabs
            {} $ |& $ {} (:position :relative)
          :examples $ []
          :schema $ quote String
        'style-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tag
            {} $ |& $ {} (:display :inline-block) (:box-sizing :border-box) (:height tokens/space-5) (:padding "|0 8px") (:border-radius tokens/radius-sm) (:font-size tokens/text-xs) (:line-height |18px) (:color tokens/color-text-secondary) (:background-color tokens/color-surface-muted) (:cursor :default)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-tag-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tag-error
            {} $ |&& $ {} (:color tokens/color-danger-text) (:background-color tokens/color-danger-soft) (:border-color tokens/color-danger-border)
          :examples $ []
          :schema $ quote String
        'style-tag-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tag-info
            {} $ |&& $ {} (:color tokens/color-info-text) (:background-color tokens/color-info-soft) (:border-color tokens/color-info-border)
          :examples $ []
          :schema $ quote String
        'style-tag-success $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tag-success
            {} $ |&& $ {} (:color tokens/color-success-text) (:background-color tokens/color-success-soft) (:border-color tokens/color-success-border)
          :examples $ []
          :schema $ quote String
        'style-tag-warning $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tag-warning
            {} $ |&& $ {} (:color tokens/color-warning-text) (:background-color tokens/color-warning-soft) (:border-color tokens/color-warning-border)
          :examples $ []
          :schema $ quote String
        'style-tooltip $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tooltip
            {}
              |& $ {} (:position :relative) (:display :inline-flex)
              "|&:hover > [role=tooltip], &:focus-within > [role=tooltip]" $ {} (:opacity 1) (:visibility :visible)
          :examples $ []
          :schema $ quote String
        'style-tooltip-bottom $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tooltip-bottom
            {} $ "|& > [role=tooltip]" $ {} (:top "|calc(100% + 6px)") (:bottom :auto)
          :examples $ []
          :schema $ quote String
        'style-tooltip-tip $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-tooltip-tip
            {} $ |& $ {} (:position :absolute) (:bottom "|calc(100% + 6px)") (:left |50%) (:transform "|translateX(-50%)") (:z-index tokens/z-tooltip) (:padding "|4px 8px") (:border-radius tokens/radius-sm) (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:white-space :nowrap) (:color tokens/color-text-inverse) (:background-color tokens/color-text) (:box-shadow tokens/shadow-md) (:pointer-events :none) (:opacity 0) (:visibility :hidden)
              :transition $ str "|opacity " tokens/duration-fast "| " tokens/ease
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp
          :require
            respo.core :refer $ defcomp defeffect div list-> input textarea button span select option a <> pre create-element create-list-element
            respo.comp.space :refer $ =<
            respo-ui.core :as ui
            respo.util.format :refer $ hsl
            respo-ui.tokens :as tokens
            |cirru-color :refer $ generateHtml
            respo.css :refer $ defstyle
            respo-ui.css :as css
            |copy-text-to-clipboard :default copy!
            |dayjs :default dayjs
            respo.schema :refer $ *dispatch-op
            respo-ui.schema :as schema
            |dayjs/plugin/isToday.js :default is-today
            js-ffi.browser :as browser
            respo.ffi.browser :as respo-browser
    'respo-ui.comp.component-docs $ %{} 'FileEntry
      :defs $ {}
        'ArgDoc $ %{} 'CodeEntry (:doc "|One positional argument of a component.")
          :code $ quote $ defstruct ArgDoc (:name String) (:note String)
          :examples $ []
          :schema $ quote StructDef
        'ComponentDoc $ %{} 'CodeEntry
          :doc "|Page data for one component: title, group, summary, positional arguments and the structs shown in its API tables."
          :code $ quote $ defstruct ComponentDoc (:id String) (:title String) (:group String) (:signature String) (:summary String)
            :args $ List respo-ui.comp.component-docs/ArgDoc
            :structs $ List String
            :direct-options? $ Option Bool
          :examples $ []
          :schema $ quote StructDef
        'FieldDoc $ %{} 'CodeEntry (:doc "|One field of an options struct.")
          :code $ quote $ defstruct FieldDoc (:name String) (:type String) (:optional? Bool) (:note String)
          :examples $ []
          :schema $ quote StructDef
        'StructDoc $ %{} 'CodeEntry (:doc "|An options or item struct and its fields.")
          :code $ quote $ defstruct StructDoc (:name String) (:note String)
            :fields $ List respo-ui.comp.component-docs/FieldDoc
          :examples $ []
          :schema $ quote StructDef
        'component-docs $ %{} 'CodeEntry (:doc "|Every component page, in sidebar order.")
          :code $ quote $ def component-docs
            []
              ComponentDoc :id |button :title |Button :group |form :signature "|comp-button content options" :summary "|Native button with kinds, a disabled state and :on-click." :args
                [] $ ArgDoc :name |content :note "|Button text."
                , :structs $ [] |ButtonOptions
              ComponentDoc :id |input :title |Input :group |form :signature "|comp-input value options" :summary "|Controlled text input. The first argument is the displayed value; edits arrive through :on-change." :args
                [] $ ArgDoc :name |value :note "|The displayed value. Keep it in your state and update it from :on-change."
                , :structs $ [] |InputOptions
              ComponentDoc :id |textarea :title |Textarea :group |form :signature "|comp-textarea value options" :summary "|Multi-line text input sharing InputOptions with comp-input." :args
                [] $ ArgDoc :name |value :note "|The displayed value, controlled like comp-input."
                , :structs $ [] |InputOptions
              ComponentDoc :id |select :title |Select :group |form :signature "|comp-select value items options" :summary "|Native select built from SelectOption items. The same items also feed comp-radio-group." :args
                [] (ArgDoc :name |value :note "|The selected item's :value.") (ArgDoc :name |items :note "|A list of SelectOption.")
                , :structs $ [] |SelectOptions |SelectOption
              ComponentDoc :id |checkbox :title |Checkbox :group |form :signature "|comp-checkbox checked options" :summary "|Controlled native checkbox with an optional label." :args
                [] $ ArgDoc :name |checked :note "|Whether the box is checked."
                , :structs $ [] |SwitchOptions
              ComponentDoc :id |switch :title |Switch :group |form :signature "|comp-switch checked options" :summary "|Switch-styled native checkbox with an optional label." :args
                [] $ ArgDoc :name |checked :note "|Whether the switch is on."
                , :structs $ [] |SwitchOptions
              ComponentDoc :id |radio-group :title "|Radio group" :group |form :signature "|comp-radio-group value items options" :summary "|Visible choices that share a :name. Supports vertical layout and disabled items." :args
                [] (ArgDoc :name |value :note "|The picked item's :value.") (ArgDoc :name |items :note "|A list of SelectOption.")
                , :structs $ [] |RadioGroupOptions |SelectOption
              ComponentDoc :id |field :title |Field :group |form :signature "|comp-field label control options" :summary "|Wraps any control with a label, description, error text and required marker." :args
                [] (ArgDoc :name |label :note "|Label text.") (ArgDoc :name |control :note "|The control element to wrap.")
                , :structs $ [] |FieldOptions
              ComponentDoc :id |tabs :title |Tabs :group |navigation :signature "|comp-tabs options tabs on-route" :summary "|Horizontal or vertical tabs. The selected tab is controlled; clicks call the route callback." :args
                [] (ArgDoc :name |options :note "|TabsOptions, passed first.") (ArgDoc :name |tabs :note "|A list of TabRoute values.") (ArgDoc :name |on-route :note "|Called with the clicked TabRoute and d!.")
                , :structs ([] |TabsOptions) :direct-options? $ Some true
              ComponentDoc :id |breadcrumb :title |Breadcrumb :group |navigation :signature "|comp-breadcrumb items options" :summary "|A trail of links ending with the current page." :args
                [] $ ArgDoc :name |items :note "|A list of BreadcrumbItem. The last one is the current page."
                , :structs $ [] |BreadcrumbOptions |BreadcrumbItem
              ComponentDoc :id |pagination :title |Pagination :group |navigation :signature "|comp-pagination page total options" :summary "|Page buttons for a 1-based page. Long ranges collapse into ellipses around the current page." :args
                [] (ArgDoc :name |page :note "|The current page, starting at 1.") (ArgDoc :name |total :note "|Total number of pages.")
                , :structs $ [] |PaginationOptions
              ComponentDoc :id |steps :title |Steps :group |navigation :signature "|comp-steps current items options" :summary "|Progress through a sequence. The current step is 0-based; vertical layout shows descriptions." :args
                [] (ArgDoc :name |current :note "|Index of the active step, starting at 0.") (ArgDoc :name |items :note "|A list of StepItem.")
                , :structs $ [] |StepsOptions |StepItem
              ComponentDoc :id |collapse :title |Collapse :group |disclosure :signature "|comp-collapse title content options" :summary "|Native details/summary disclosure. A shared :name makes the group exclusive." :args
                [] (ArgDoc :name |title :note "|Summary text that toggles the content.") (ArgDoc :name |content :note "|Text or a Respo node.")
                , :structs $ [] |CollapseOptions
              ComponentDoc :id |tooltip :title |Tooltip :group |disclosure :signature "|comp-tooltip content tip options" :summary "|CSS-only hint shown on hover or keyboard focus. Placement defaults to top." :args
                [] (ArgDoc :name |content :note "|The element that shows the tip.") (ArgDoc :name |tip :note "|Tooltip text.")
                , :structs $ [] |TooltipOptions
              ComponentDoc :id |kbd :title |Kbd :group |disclosure :signature "|comp-kbd key-names options" :summary "|Keyboard shortcuts rendered from key names." :args
                [] $ ArgDoc :name |key-names :note "|A list of key names, joined with +."
                , :structs $ [] |PresentationOptions
              ComponentDoc :id |alert :title |Alert :group |feedback :signature "|comp-alert kind content options" :summary "|Inline message with a kind and role=alert for urgent feedback." :args
                [] (ArgDoc :name |kind :note "|:info, :success, :warning or :error.") (ArgDoc :name |content :note "|Text or a Respo node.")
                , :structs $ [] |PresentationOptions
              ComponentDoc :id |progress :title |Progress :group |feedback :signature "|comp-progress value options" :summary "|Accessible progress bar. The value is clamped between 0 and 100." :args
                [] $ ArgDoc :name |value :note "|Percentage, clamped to 0..100."
                , :structs $ [] |PresentationOptions
              ComponentDoc :id |spinner :title |Spinner :group |feedback :signature "|comp-spinner options" :summary "|Indeterminate loading indicator with an accessible label." :args ([]) :structs $ [] |SpinnerOptions
              ComponentDoc :id |skeleton :title |Skeleton :group |feedback :signature "|comp-skeleton options" :summary "|Animated placeholder shapes that hold the layout while data loads." :args ([]) :structs $ [] |SkeletonOptions
              ComponentDoc :id |empty :title |Empty :group |feedback :signature "|comp-empty title options" :summary "|Empty state with an optional icon, description and action." :args
                [] $ ArgDoc :name |title :note "|Main message."
                , :structs $ [] |EmptyOptions
              ComponentDoc :id |badge :title |Badge :group |feedback :signature "|comp-badge content options" :summary "|Small count or status marker. A dot badge keeps its text for screen readers." :args
                [] $ ArgDoc :name |content :note "|Count or label text."
                , :structs $ [] |BadgeOptions
              ComponentDoc :id |card :title |Card :group |data :signature "|comp-card content options" :summary "|Composable container with an optional title and footer." :args
                [] $ ArgDoc :name |content :note "|Text or a Respo node."
                , :structs $ [] |CardOptions
              ComponentDoc :id |avatar :title |Avatar :group |data :signature "|comp-avatar text options" :summary "|Initials or an image in three sizes." :args
                [] $ ArgDoc :name |text :note "|Initials, shown when there is no :src."
                , :structs $ [] |AvatarOptions
              ComponentDoc :id |tag :title |Tag :group |data :signature "|comp-tag kind content options" :summary "|Small semantic label in five kinds." :args
                []
                  ArgDoc :name |kind :note "|:info, :success, :warning, :error, or any other tag for neutral."
                  ArgDoc :name |content :note "|Tag text."
                , :structs $ [] |ButtonOptions
              ComponentDoc :id |attributes :title |Attributes :group |data :signature "|comp-attributes options" :summary "|Responsive grid of label/value pairs; an item may span several columns." :args ([]) :structs ([] |AttributesOptions) :direct-options? $ Some true
              ComponentDoc :id |divider :title |Divider :group |data :signature "|comp-divider options" :summary "|Horizontal rule, or a vertical one between inline items." :args ([]) :structs $ [] |DividerOptions
              ComponentDoc :id |time :title |Time :group |data :signature "|comp-time time" :summary "|Parsed with dayjs. Today's times show clock time, other days show the date." :args
                [] $ ArgDoc :name |time :note "|A time string that dayjs can parse."
                , :structs $ []
              ComponentDoc :id |cirru-snippet :title "|Cirru snippet" :group |utilities :signature "|comp-cirru-snippet text options" :summary "|Syntax-highlighted Cirru code. Every snippet on this page is rendered with it." :args
                [] $ ArgDoc :name |text :note "|Cirru source code."
                , :structs $ [] |PresentationOptions
              ComponentDoc :id |snippet :title |Snippet :group |utilities :signature "|comp-snippet code options" :summary "|Plain preformatted text for code or logs." :args
                [] $ ArgDoc :name |code :note "|Text to show as preformatted code."
                , :structs $ [] |PresentationOptions
              ComponentDoc :id |copy :title |Copy :group |utilities :signature "|comp-copy code f" :summary "|Copy icon that writes text to the clipboard." :args
                [] (ArgDoc :name |code :note "|Text written to the clipboard.")
                  ArgDoc :name |f :note "|Optional click handler that replaces the default copy."
                , :structs $ []
              ComponentDoc :id |close :title |Close :group |utilities :signature "|comp-close options" :summary "|Clickable close mark; takes ButtonOptions for :on-click." :args ([]) :structs $ [] |ButtonOptions
              ComponentDoc :id |placeholder :title |Placeholder :group |utilities :signature "|comp-placeholder text" :summary "|Muted text for areas that have no content yet." :args
                [] $ ArgDoc :name |text :note "|Placeholder text."
                , :structs $ []
              ComponentDoc :id |catoptric-text :title "|Catoptric text" :group |utilities :signature "|comp-catoptric-text text options" :summary "|Text with a CSS-generated reflection." :args
                [] $ ArgDoc :name |text :note "|Text rendered through CSS content."
                , :structs $ [] |PresentationOptions
          :examples $ []
          :schema $ quote $ List ComponentDoc
        'struct-docs $ %{} 'CodeEntry
          :doc "|Field tables for every struct a component page shows. scripts/test-ui-js.mjs checks the field names against respo-ui.schema."
          :code $ quote $ def struct-docs
            []
              StructDoc :name |ButtonOptions :note "|Options for comp-button, comp-close and comp-tag." :fields $ []
                FieldDoc :name |:kind :type |Tag :optional? true :note "|:primary, :danger or :danger-outline. Default is neutral."
                FieldDoc :name |:type :type |String :optional? true :note "|Native button type, such as |submit."
                FieldDoc :name |:disabled :type |Bool :optional? true :note "|Disables the button."
                FieldDoc :name |:on-click :type |EventHandler :optional? true :note "|Click handler (e d!)."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |InputOptions :note "|Options for comp-input and comp-textarea." :fields $ []
                FieldDoc :name |:id :type |String :optional? true :note "|Element id, for comp-field :for."
                FieldDoc :name |:type :type |String :optional? true :note "|Native input type, such as |password."
                FieldDoc :name |:placeholder :type |String :optional? true :note "|Hint shown while empty."
                FieldDoc :name |:disabled :type |Bool :optional? true :note "|Disables the input."
                FieldDoc :name |:on-input :type |EventHandler :optional? true :note "|Raw input event handler (e d!)."
                FieldDoc :name |:on-change :type "|Fn (String, d!)" :optional? true :note "|Receives the next value and d!."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |SelectOptions :note "|Options for comp-select." :fields $ []
                FieldDoc :name |:id :type |String :optional? true :note "|Element id, for comp-field :for."
                FieldDoc :name |:disabled :type |Bool :optional? true :note "|Disables the select."
                FieldDoc :name |:on-change :type "|Fn (String, d!)" :optional? true :note "|Receives the next value and d!."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |SelectOption :note "|One item of comp-select or comp-radio-group." :fields $ []
                FieldDoc :name |:value :type |String :optional? false :note "|Value sent to :on-change."
                FieldDoc :name |:label :type |String :optional? false :note "|Visible text."
                FieldDoc :name |:disabled :type |Bool :optional? true :note "|Disables this item."
              StructDoc :name |SwitchOptions :note "|Options for comp-switch and comp-checkbox." :fields $ []
                FieldDoc :name |:label :type |String :optional? true :note "|Visible label, also used as aria-label."
                FieldDoc :name |:disabled :type |Bool :optional? true :note "|Disables the control."
                FieldDoc :name |:on-change :type "|Fn (Bool, d!)" :optional? true :note "|Receives the next Bool and d!."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |RadioGroupOptions :note "|Options for comp-radio-group." :fields $ []
                FieldDoc :name |:name :type |String :optional? true :note "|Shared name of the radio inputs."
                FieldDoc :name |:label :type |String :optional? true :note "|Group aria-label."
                FieldDoc :name |:vertical? :type |Bool :optional? true :note "|Stack the choices vertically."
                FieldDoc :name |:disabled :type |Bool :optional? true :note "|Disables every choice."
                FieldDoc :name |:on-change :type "|Fn (String, d!)" :optional? true :note "|Receives the picked value and d!."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |FieldOptions :note "|Options for comp-field." :fields $ []
                FieldDoc :name |:for :type |String :optional? true :note "|Id of the labelled control."
                FieldDoc :name |:description :type |String :optional? true :note "|Help text under the label."
                FieldDoc :name |:error :type |String :optional? true :note "|Error text, rendered with role=alert."
                FieldDoc :name |:required? :type |Bool :optional? true :note "|Shows the required marker."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |TabsOptions :note "|Options for comp-tabs." :fields $ []
                FieldDoc :name |:selected :type |Value :optional? true :note "|The selected tab value."
                FieldDoc :name |:vertical? :type |Bool :optional? true :note "|Vertical layout."
                FieldDoc :name |:width :type |Number :optional? true :note "|Width of a vertical tab list, in px."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
                FieldDoc :name |:tab-class-name :type |String :optional? true :note "|Extra class names for each tab."
                FieldDoc :name |:tab-style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles for each tab. Values are String, Number, Tag or Option StyleValue; none omits a property."
                FieldDoc :name |:selected-tab-style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles for the selected tab. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |BreadcrumbOptions :note "|Options for comp-breadcrumb." :fields $ []
                FieldDoc :name |:separator :type |String :optional? true :note "|Text between items. Default is /."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |BreadcrumbItem :note "|One link of the trail." :fields $ []
                FieldDoc :name |:label :type |String :optional? false :note "|Visible text."
                FieldDoc :name |:href :type |String :optional? true :note "|Link target. Items without it render as text."
              StructDoc :name |PaginationOptions :note "|Options for comp-pagination." :fields $ []
                FieldDoc :name |:siblings :type |Number :optional? true :note "|Pages shown beside the current one. Default is 1."
                FieldDoc :name |:on-change :type "|Fn (Number, d!)" :optional? true :note "|Receives the next page and d!."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |StepsOptions :note "|Options for comp-steps." :fields $ []
                FieldDoc :name |:vertical? :type |Bool :optional? true :note "|Vertical layout with descriptions."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |StepItem :note "|One step of the sequence." :fields $ []
                FieldDoc :name |:title :type |String :optional? false :note "|Step title."
                FieldDoc :name |:description :type |String :optional? true :note "|Text under the title."
              StructDoc :name |CollapseOptions :note "|Options for comp-collapse." :fields $ []
                FieldDoc :name |:open? :type |Bool :optional? true :note "|Initially open."
                FieldDoc :name |:name :type |String :optional? true :note "|Disclosures sharing a name open one at a time."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |TooltipOptions :note "|Options for comp-tooltip." :fields $ []
                FieldDoc :name |:placement :type |Tag :optional? true :note "|:top (default) or :bottom."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |PresentationOptions :note "|Shared presentation options." :fields $ []
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |SpinnerOptions :note "|Options for comp-spinner." :fields $ []
                FieldDoc :name |:label :type |String :optional? true :note "|Accessible label. Default is Loading."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |SkeletonOptions :note "|Options for comp-skeleton." :fields $ []
                FieldDoc :name |:label :type |String :optional? true :note "|Exposes role=status with this label. Unlabeled skeletons are decorative."
                FieldDoc :name |:kind :type |Tag :optional? true :note "|:text (default) or :circle."
                FieldDoc :name |:width :type |String :optional? true :note "|CSS width."
                FieldDoc :name |:height :type |String :optional? true :note "|CSS height."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |EmptyOptions :note "|Options for comp-empty." :fields $ []
                FieldDoc :name |:icon :type |ContentNode :optional? true :note "|Element or Component rendered in this slot; use Option :none for absence."
                FieldDoc :name |:description :type |String :optional? true :note "|Text under the title."
                FieldDoc :name |:action :type |ContentNode :optional? true :note "|Element or Component rendered in this slot; use Option :none for absence."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |BadgeOptions :note "|Options for comp-badge." :fields $ []
                FieldDoc :name |:kind :type |Tag :optional? true :note "|:info, :success, :warning or :error."
                FieldDoc :name |:dot? :type |Bool :optional? true :note "|Render a dot and keep the content as aria-label."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |CardOptions :note "|Options for comp-card." :fields $ []
                FieldDoc :name |:title :type |String :optional? true :note "|Header text."
                FieldDoc :name |:footer :type |ContentNode :optional? true :note "|Element or Component rendered in this slot; use Option :none for absence."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |AvatarOptions :note "|Options for comp-avatar." :fields $ []
                FieldDoc :name |:src :type |String :optional? true :note "|Image URL. Initials show when absent."
                FieldDoc :name |:alt :type |String :optional? true :note "|Image alt text."
                FieldDoc :name |:title :type |String :optional? true :note "|Hover title."
                FieldDoc :name |:size :type |Tag :optional? true :note "|:small or :large. Default is medium."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
              StructDoc :name |AttributesOptions :note "|Options for comp-attributes, including its items." :fields $ []
                FieldDoc :name |:items :type |List :optional? false :note "|Label/value items, each with :label, :value and optional :span."
                FieldDoc :name |:title :type |String :optional? true :note "|Heading above the grid."
                FieldDoc :name |:item-width :type |Number :optional? true :note "|Minimum column width in px."
                FieldDoc :name |:item-height :type |Number :optional? true :note "|Reserved. Currently has no effect."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
                FieldDoc :name |:css-item :type |String :optional? true :note "|Class names for each item."
                FieldDoc :name |:css-label :type |String :optional? true :note "|Class names for labels."
                FieldDoc :name |:css-value :type |String :optional? true :note "|Class names for values."
                FieldDoc :name |:css-title :type |String :optional? true :note "|Class names for the title."
              StructDoc :name |DividerOptions :note "|Options for comp-divider." :fields $ []
                FieldDoc :name |:vertical? :type |Bool :optional? true :note "|Vertical divider between inline items."
                FieldDoc :name |:class-name :type |String :optional? true :note "|Extra class names for the root element."
                FieldDoc :name |:style :type "|Map Tag InlineStyleValue" :optional? true :note "|Inline styles merged onto the root element. Values are String, Number, Tag or Option StyleValue; none omits a property."
          :examples $ []
          :schema $ quote $ List StructDoc
      :ns $ %{} 'NsEntry
        :doc "|Data for the per-component pages: titles, summaries, arguments and option fields."
        :code $ quote $ ns respo-ui.comp.component-docs
    'respo-ui.comp.component-page $ %{} 'FileEntry
      :defs $ {}
        'comp-component-page $ %{} 'CodeEntry
          :doc "|Page for one component: breadcrumb, title and summary, live examples, the API tables and links to the previous and next component."
          :code $ quote $ defcomp comp-component-page (id)
            match
              find component-docs $ fn (doc) (= doc.:id id)
              (:some doc)
                div
                  {} $ :class-name style-component-page
                  div
                    {} $ :class-name style-crumbs
                    button
                      {} (:type |button) (:class-name style-crumb-link)
                        :on-click $ on-route |components.html
                      <> |Components
                    span
                      {} $ :class-name style-crumb-sep
                      <> |/
                    button
                      {} (:type |button) (:class-name style-crumb-link)
                        :on-click $ on-open-category doc.:group
                      <> $ group-title doc.:group
                  div
                    {} $ :class-name style-title-row
                    div
                      {} $ :class-name style-page-title
                      <> doc.:title
                    div
                      {} $ :class-name style-page-name
                      <> $ str |comp- doc.:id
                  div
                    {} $ :class-name style-page-lead
                    <> doc.:summary
                  div
                    {} $ :class-name style-section-title
                    <> |Examples
                  component-demo doc.:id
                  render-api doc
                  render-pager doc.:id
              (:none)
                div
                  {} $ :class-name style-component-page
                  div
                    {} $ :class-name style-page-title
                    <> "|Component not found"
                  div
                    {} $ :class-name style-page-lead
                    <> $ str "|No component is named " id "|. Pick one from the sidebar."
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component) (:features :io :state)
        'group-title $ %{} 'CodeEntry
          :doc "|Title of the sidebar group with this id, or the id itself."
          :code $ quote $ defn group-title (group-id)
            match
              find component-groups $ fn (group) (= group.:id group-id)
              (:some group) group.:title
              (:none) group-id
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'neighbor $ %{} 'CodeEntry
          :doc "|The component doc offset steps away from id in sidebar order, if any."
          :code $ quote $ defn neighbor (id offset)
            match
              find-index component-docs $ fn (doc) (= doc.:id id)
              (:some idx)
                nth component-docs $ + idx offset
              (:none) None
          :examples $ []
          :schema $ quote $ Fn String Number
            -> $ Option respo-ui.comp.component-docs/ComponentDoc
        'on-open-category $ %{} 'CodeEntry
          :doc "|Group crumb handler: clear the overview search so every category is rendered, then open the overview scrolled to this group."
          :code $ quote $ defn on-open-category (group-id)
            fn (e dispatch!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
              dispatch! $ respo-ui.schema/Op :states ([] :components) |
              dispatch! $ respo-ui.schema/Op :router/nav |components.html
              match
                query-selector $ str |#category- group-id
                (:some el) (element-scroll-into-view! el)
                (:none) &unit
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/EventHandler) (:features :io :js-ffi :state)
        'options-note $ %{} 'CodeEntry
          :doc "|API note describing how to pass options for a component page."
          :code $ quote $ defn options-note (doc)
            let
                struct-name $ match (first doc.:structs)
                  (:some s) s
                  (:none) |Struct
                direct? $ match doc.:direct-options?
                  (:some v) v
                  (:none) false
              if direct?
                str "|Pass " struct-name "| directly (not wrapped in Option). Fields marked required must be passed; omitted Option fields default to None."
                str "|Pass options as None or (Some (" struct-name "| ...)). Omitted Option fields default to None; fields marked required must be passed."
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.component-docs/ComponentDoc (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |direct-and-option-wrapped-notes)
            :code $ quote $ do
              let
                  tabs-doc $ respo-ui.comp.component-docs/ComponentDoc :id |tabs :title |Tabs :group |navigation :signature "|comp-tabs options tabs on-route" :summary |Tabs :args ([]) :structs ([] |TabsOptions) :direct-options? $ Some true
                  attrs-doc $ respo-ui.comp.component-docs/ComponentDoc :id |attributes :title |Attributes :group |data :signature "|comp-attributes options" :summary |Attributes :args ([]) :structs ([] |AttributesOptions) :direct-options? $ Some true
                  btn-doc $ respo-ui.comp.component-docs/ComponentDoc :id |button :title |Button :group |form :signature "|comp-button content options" :summary |Button :args ([]) :structs $ [] |ButtonOptions
                assert= (options-note tabs-doc) "|Pass TabsOptions directly (not wrapped in Option). Fields marked required must be passed; omitted Option fields default to None."
                assert= (options-note attrs-doc) "|Pass AttributesOptions directly (not wrapped in Option). Fields marked required must be passed; omitted Option fields default to None."
                assert= (options-note btn-doc) "|Pass options as None or (Some (ButtonOptions ...)). Omitted Option fields default to None; fields marked required must be passed."
            :tags $ #{} :unit
        'render-api $ %{} 'CodeEntry
          :doc "|Signature, positional arguments and one table per options or item struct."
          :code $ quote $ defn render-api (doc)
            div ({})
              div
                {} $ :class-name style-section-title
                <> |API
              div
                {} $ :class-name style-signature
                comp-cirru-snippet doc.:signature None
              if
                not $ empty? doc.:args
                div
                  {} $ :class-name style-table-wrap
                  create-element :table
                    {} $ :class-name style-table
                    create-element :thead ({})
                      create-element :tr ({})
                        create-element :th ({}) (<> |Argument)
                        create-element :th ({}) (<> |Description)
                    create-list-element :tbody ({})
                      map doc.:args $ fn (arg)
                        [] arg.:name $ create-element :tr ({})
                          create-element :td
                            {} $ :class-name style-cell-name
                            <> arg.:name
                          create-element :td ({}) (<> arg.:note)
                span $ {}
              if
                not $ empty? doc.:structs
                div
                  {} $ :class-name style-options-note
                  <> $ options-note doc
                span $ {}
              list-> ({})
                map doc.:structs $ fn (name)
                  [] name $ render-struct-table name
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.component-docs/ComponentDoc (-> respo.schema/Element)
        'render-pager $ %{} 'CodeEntry (:doc "|Links to the previous and next component.")
          :code $ quote $ defn render-pager (id)
            div
              {} $ :class-name style-pager
              match (neighbor id -1)
                (:some doc) (render-pager-link doc |Previous style-pager-prev)
                (:none)
                  span $ {}
              match (neighbor id 1)
                (:some doc) (render-pager-link doc |Next style-pager-next)
                (:none)
                  span $ {}
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Element) (:features :io :state)
        'render-pager-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-pager-link (doc label class-name)
            button
              {} (:type |button)
                :class-name $ str-spaced style-pager-link class-name
                :on-click $ on-route $ component-path doc.:id
              div
                {} $ :class-name style-pager-label
                <> label
              div
                {} $ :class-name style-pager-title
                <> doc.:title
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.component-docs/ComponentDoc String String (-> respo.schema/Element) (:features :io :state)
        'render-struct-table $ %{} 'CodeEntry (:doc "|Field table for one struct from struct-docs.")
          :code $ quote $ defn render-struct-table (name)
            match
              find struct-docs $ fn (s) (= s.:name name)
              (:some s)
                div
                  {} $ :class-name style-struct
                  div
                    {} $ :class-name style-struct-head
                    span
                      {} $ :class-name style-struct-name
                      <> s.:name
                    span
                      {} $ :class-name style-struct-note
                      <> s.:note
                  div
                    {} $ :class-name style-table-wrap
                    create-element :table
                      {} $ :class-name style-table
                      create-element :thead ({})
                        create-element :tr ({})
                          create-element :th ({}) (<> |Field)
                          create-element :th ({}) (<> |Type)
                          create-element :th ({}) (<> |Description)
                      create-list-element :tbody ({})
                        map s.:fields $ fn (field)
                          [] field.:name $ create-element :tr ({})
                            create-element :td
                              {} $ :class-name style-cell-name
                              <> field.:name
                              if field.:optional?
                                span $ {}
                                span
                                  {} $ :class-name style-required
                                  <> |required
                            create-element :td
                              {} $ :class-name style-cell-type
                              <> field.:type
                            create-element :td ({}) (<> field.:note)
              (:none)
                span $ {}
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Element)
        'style-cell-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cell-name
            {} $ |& $ {} (:font-family tokens/font-mono) (:white-space :nowrap) (:color tokens/color-primary-active)
          :examples $ []
          :schema $ quote String
        'style-cell-type $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cell-type
            {} $ |& $ {} (:font-family tokens/font-mono) (:white-space :nowrap) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-component-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-component-page
            {} $ |& $ {} (:max-width |880px) (:padding-bottom tokens/space-16)
          :examples $ []
          :schema $ quote String
        'style-crumb-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-crumb-link
            {}
              |& $ {} (:padding 0) (:border :none) (:border-radius tokens/radius-sm) (:font :inherit) (:cursor :pointer) (:color tokens/color-text-secondary) (:background :none)
              |&:hover $ {} $ :color tokens/color-primary
              |&:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring)
          :examples $ []
          :schema $ quote String
        'style-crumb-sep $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-crumb-sep
            {} $ |& $ {} (:color tokens/color-text-disabled)
          :examples $ []
          :schema $ quote String
        'style-crumbs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-crumbs
            {} $ |& $ {} (:display :flex) (:align-items :center) (:gap tokens/space-2) (:font-size tokens/text-sm) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-options-note $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-options-note
            {} $ |& $ {} (:margin-top tokens/space-6) (:font-size tokens/text-sm) (:line-height tokens/leading-normal) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-page-lead $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-page-lead
            {} $ |& $ {} (:max-width |680px) (:margin-top tokens/space-2) (:font-size tokens/text-lg) (:line-height tokens/leading-relaxed) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-page-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-page-name
            {} $ |& $ {} (:padding "|2px 8px") (:border-radius tokens/radius-sm) (:font-family tokens/font-mono) (:font-size tokens/text-sm) (:color tokens/color-primary-active) (:background-color tokens/color-primary-soft)
          :examples $ []
          :schema $ quote String
        'style-page-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-page-title
            {} $ |& $ {} (:font-size tokens/text-3xl) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-pager $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|1fr 1fr") (:gap tokens/space-3) (:margin-top tokens/space-12)
          :examples $ []
          :schema $ quote String
        'style-pager-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager-label
            {} $ |& $ {} (:font-size tokens/text-xs) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-pager-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager-link
            {}
              |& $ {} (:display :flex) (:flex-direction :column) (:gap tokens/space-0-5) (:padding "|12px 16px") (:border-radius tokens/radius-lg) (:font-family tokens/font-sans) (:cursor :pointer) (:background-color tokens/color-surface) (:transition tokens/transition-colors)
                :border $ str "|1px solid " tokens/color-border
              |&:hover $ {} $ :border-color tokens/color-primary-border
              |&:focus-visible $ {} (:outline :none) (:border-color tokens/color-primary) (:box-shadow tokens/focus-ring)
          :examples $ []
          :schema $ quote String
        'style-pager-next $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager-next
            {} $ |& $ {} (:grid-column |2) (:align-items :flex-end) (:text-align :right)
          :examples $ []
          :schema $ quote String
        'style-pager-prev $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager-prev
            {} $ |& $ {} (:grid-column |1) (:align-items :flex-start) (:text-align :left)
          :examples $ []
          :schema $ quote String
        'style-pager-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager-title
            {} $ |& $ {} (:font-size tokens/text-md) (:font-weight tokens/weight-medium) (:color tokens/color-primary)
          :examples $ []
          :schema $ quote String
        'style-required $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-required
            {} $ |& $ {} (:margin-left tokens/space-2) (:padding "|0 6px") (:border-radius tokens/radius-sm) (:font-family tokens/font-sans) (:font-size tokens/text-xs) (:color tokens/color-danger-text) (:background-color tokens/color-danger-soft)
          :examples $ []
          :schema $ quote String
        'style-section-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-section-title
            {} $ |& $ {} (:margin "|32px 0 12px") (:font-size tokens/text-xl) (:font-weight tokens/weight-semibold) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-signature $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-signature
            {} $ |& $ {} (:padding "|4px 16px") (:border-radius tokens/radius-md) (:background-color tokens/color-surface-subtle)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-struct $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-struct
            {} $ |& $ {} (:margin-top tokens/space-6)
          :examples $ []
          :schema $ quote String
        'style-struct-head $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-struct-head
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :baseline) (:gap tokens/space-2)
          :examples $ []
          :schema $ quote String
        'style-struct-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-struct-name
            {} $ |& $ {} (:font-family tokens/font-mono) (:font-size tokens/text-md) (:font-weight tokens/weight-semibold) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-struct-note $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-struct-note
            {} $ |& $ {} (:font-size tokens/text-sm) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-table $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-table
            {}
              |& $ {} (:width |100%) (:border-collapse :collapse) (:font-size tokens/text-sm) (:line-height tokens/leading-normal)
              "|& th" $ {} (:padding "|8px 12px") (:text-align :left) (:font-weight tokens/weight-medium) (:color tokens/color-text-secondary) (:background-color tokens/color-surface-subtle)
                :border-bottom $ str "|1px solid " tokens/color-border
              "|& td" $ {} (:padding "|8px 12px") (:vertical-align :top) (:color tokens/color-text)
                :border-bottom $ str "|1px solid " tokens/color-border
              "|& tr:last-child td" $ {} $ :border-bottom :none
          :examples $ []
          :schema $ quote String
        'style-table-wrap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-table-wrap
            {} $ |& $ {} (:margin-top tokens/space-3) (:overflow-x :auto) (:border-radius tokens/radius-lg)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-title-row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-title-row
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :baseline) (:gap tokens/space-3) (:margin-top tokens/space-3)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry
        :doc "|The page of one component, routed as component/<id>."
        :code $ quote $ ns respo-ui.comp.component-page
          :require
            respo.core :refer $ defcomp div span button create-element create-list-element <> list->
            respo.css :refer $ defstyle
            respo-ui.tokens :as tokens
            respo-ui.comp :refer $ comp-cirru-snippet
            respo-ui.comp.components :refer $ component-demo
            respo-ui.comp.sidebar :refer $ on-route component-path component-groups
            respo-ui.comp.component-docs :refer $ component-docs struct-docs
            js-ffi.browser :refer $ query-selector element-scroll-into-view!
    'respo-ui.comp.components $ %{} 'FileEntry
      :defs $ {}
        'comp-components-page $ %{} 'CodeEntry
          :doc "|Component overview: a hero, a search box that filters by name, group or summary, then the matching components as cards grouped by category. A card opens the component's own page."
          :code $ quote $ defcomp comp-components-page (cursor query)
            let
                matched $ filter component-docs $ fn (doc) (doc-matches? doc query)
              div
                {} $ :class-name style-components-page
                div
                  {} $ :class-name style-page-hero
                  div
                    {} $ :class-name style-page-title
                    <> |Components
                  div
                    {} $ :class-name style-hero-lead
                    <> $ str (count component-docs) "| typed components with controlled state and static CSS classes. Each one has its own page with live examples, the code that produced them and an API table."
                  div
                    {} $ :class-name $ str-spaced css/row css/gap8 style-resource-links
                    render-entry |https://github.com/Respo/respo-ui.calcit |respo-ui
                    render-entry |https://github.com/Respo/alerts.calcit |respo-alerts
                    render-entry |https://github.com/Respo/respo-feather.calcit |respo-feather
                    render-entry |https://github.com/Respo/respo-message.calcit |respo-message
                    render-entry |https://github.com/Respo/respo-markdown.calcit |respo-markdown
                div
                  {} $ :class-name style-search-bar
                  comp-input query $ Some $ InputOptions :id (Some |component-search) :type (Some |search) :placeholder (Some "|Search components by name or purpose") :class-name (Some style-search-input) :on-change
                    Some $ fn (text d!)
                      fn-type $ Fn String
                        Fn respo-ui.schema/Op $ -> Unit
                        -> Unit
                      d! $ respo-ui.schema/Op :states cursor text
                  div
                    {} $ :class-name style-search-count
                    <> $ if (blank? query)
                      str (count component-docs) "| components"
                      str (count matched) "| of " (count component-docs) "| components"
                if (empty? matched)
                  div
                    {} $ :class-name style-card-group
                    comp-empty "|No matching components" $ Some $ EmptyOptions :description
                      Some $ str "|Nothing matches \"" (trim query) "|\". Try a shorter word such as input or tag."
                  list-> ({})
                    map
                      filter component-groups $ fn (group)
                        any? matched $ fn (doc) (= doc.:group group.:id)
                      fn (group)
                        [] group.:id $ render-card-group group $ filter matched
                          fn (doc) (= doc.:group group.:id)
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) String (-> respo.schema/Component) (:features :io :state)
        'component-demo $ %{} 'CodeEntry
          :doc "|Live examples for one component page, keyed by component id. Each branch renders the component and the Cirru code that produced it."
          :code $ quote $ defn component-demo (id)
            match id
              |cirru-snippet $ demo-example $ comp-cirru-snippet "|defn f (a b)\n  + a b" None
              |snippet $ demo-example $ comp-snippet "|@import url(cirru-color/assets/cirru.css);" None
              |copy $ demo-example (<> "|demo text") (comp-copy "|DEMO TO COPY")
              |close $ demo-example $ comp-close None
              |placeholder $ demo-example $ comp-placeholder "|This is a demo"
              |catoptric-text $ demo-example $ comp-catoptric-text "|Demo Text" None
              |card $ demo-example $ div
                {} $ :style $ {} (:width |320px) (:max-width |100%)
                comp-card "|Cards hold any content: text or nodes." $ Some $ CardOptions :title (Some |Summary) :footer
                  Some $ comp-button |Open
              |avatar $ demo-example
                comp-avatar |CY $ respo-ui.schema/opts AvatarOptions :title "|Small avatar" :size :small
                comp-avatar |RS $ respo-ui.schema/opts AvatarOptions :title "|Default avatar"
                comp-avatar |UI $ respo-ui.schema/opts AvatarOptions :title "|Large avatar" :size :large
              |tag $ demo-example (comp-tag :default |default) (comp-tag :info |info) (comp-tag :success |success) (comp-tag :warning |warning) (comp-tag :error |error)
              |attributes $ demo-example $ div
                {} $ :style $ {} (:width |560px) (:max-width |100%)
                comp-attributes $ AttributesOptions :items
                  []
                    respo-ui.schema/AttributeItem :label (Some |Name) :value (Some |Respo) :span None
                    respo-ui.schema/AttributeItem :label (Some |Language) :value (Some |Calcit) :span None
                    respo-ui.schema/AttributeItem :label (Some |Homepage) :value (Some |respo-mvc.org) :span $ Some 2
                  , :title $ Some |Project
              |divider $ demo-example $ div
                {} $ :class-name $ str-spaced css/row-middle css/gap8
                comp-button |Previous
                comp-divider $ respo-ui.schema/opts DividerOptions :vertical? true
                comp-button |Next
              |time $ demo-example
                comp-time $ current-iso-string
                comp-time |2023-11-07T06:23:49.688Z
              |collapse $ demo-example $ div
                {}
                  :class-name $ str-spaced css/column css/gap8
                  :style $ {} (:width |420px) (:max-width |100%)
                comp-collapse "|What does Respo UI include?" "|Form controls, navigation, feedback and display components with typed options." $ respo-ui.schema/opts CollapseOptions :open? true :name |demo-faq
                comp-collapse "|Does it need JavaScript to toggle?" "|No. The browser handles toggling and keyboard access." $ respo-ui.schema/opts CollapseOptions :name |demo-faq
              |tooltip $ demo-example
                comp-tooltip (comp-button |Save None) "|Saves the current draft" None
                comp-tooltip (comp-button |Publish None) "|Shown below the trigger" $ respo-ui.schema/opts TooltipOptions :placement :bottom
              |kbd $ demo-example (<> "|Search with")
                comp-kbd ([] |Ctrl |K) None
                <> |or
                comp-kbd ([] |Cmd |Shift |P) None
              |alert $ demo-example $ div
                {}
                  :class-name $ str-spaced css/column css/gap8
                  :style $ {} (:width |420px) (:max-width |100%)
                comp-alert :info "|A neutral product update"
                comp-alert :success "|All checks passed"
                comp-alert :warning "|Usage is approaching the limit"
                comp-alert :error "|The last deployment failed"
              |progress $ demo-example $ div
                {} $ :style $ {} (:width |320px)
                comp-progress 78
              |spinner $ demo-example
                comp-spinner $ respo-ui.schema/opts SpinnerOptions :label "|Loading results"
                <> "|Loading results"
              |skeleton $ demo-example $ div
                {}
                  :class-name $ str-spaced css/row-middle css/gap8
                  :style $ {} $ :width |320px
                comp-skeleton $ respo-ui.schema/opts SkeletonOptions :label "|Loading avatar" :kind :circle
                div
                  {} $ :class-name $ str-spaced css/column css/gap8 css/expand
                  comp-skeleton $ respo-ui.schema/opts SkeletonOptions :width |48%
                  comp-skeleton $ respo-ui.schema/opts SkeletonOptions :width |72%
              |empty $ demo-example $ comp-empty "|No components found"
                Some $ EmptyOptions :description $ Some "|Try another search term or clear the filters."
              |badge $ demo-example (comp-badge |3 None)
                comp-badge |12 $ respo-ui.schema/opts BadgeOptions :kind :info
                comp-badge |New $ respo-ui.schema/opts BadgeOptions :kind :success
                comp-badge |99+ $ respo-ui.schema/opts BadgeOptions :kind :error
                comp-badge "|Unread messages" $ respo-ui.schema/opts BadgeOptions :kind :warning :dot? true
              |button $ demo-example (comp-button |Default)
                comp-button |Primary $ respo-ui.schema/opts ButtonOptions :kind :primary
                comp-button |Danger $ respo-ui.schema/opts ButtonOptions :kind :danger
                comp-button "|Danger outline" $ respo-ui.schema/opts ButtonOptions :kind :danger-outline
                comp-button |Disabled $ respo-ui.schema/opts ButtonOptions :disabled true
              |input $ demo-example
                comp-input | $ respo-ui.schema/opts InputOptions :placeholder "|Search components"
                comp-input |Respo $ respo-ui.schema/opts InputOptions :disabled true
              |textarea $ demo-example $ comp-textarea |
                Some $ InputOptions :placeholder $ Some "|Notes about this component"
              |select $ demo-example (comp-select |calcit language-options None)
                comp-select |clojure language-options $ respo-ui.schema/opts SelectOptions :disabled true
              |checkbox $ demo-example
                comp-checkbox true $ respo-ui.schema/opts SwitchOptions :label |Subscribed
                comp-checkbox false $ respo-ui.schema/opts SwitchOptions :label |Unchecked
              |switch $ demo-example
                comp-switch true $ respo-ui.schema/opts SwitchOptions :label "|Compact mode"
                comp-switch false $ respo-ui.schema/opts SwitchOptions :label |Disabled :disabled true
              |radio-group $ demo-example $ comp-radio-group |calcit language-options
                Some $ RadioGroupOptions :name (Some |demo-language) :label $ Some |Language
              |field $ demo-example $ div
                {} $ :class-name $ str-spaced css/column css/gap16
                comp-field |Email
                  comp-input | $ respo-ui.schema/opts InputOptions :placeholder |you@example.com
                  Some $ FieldOptions :description (Some "|Used for notifications.") :required? $ Some true
                comp-field |Name
                  comp-input | $ respo-ui.schema/opts InputOptions :placeholder |Name
                  Some $ FieldOptions :error $ Some "|Name is required."
              |tabs $ demo-example
                div
                  {} $ :style $ {} (:min-width |320px)
                  comp-tabs
                    TabsOptions :selected $ Some :book
                    [] (TabRoute :tab :book |Book) (TabRoute :tab :card |Card) (TabRoute :tab :pl "|Programming language")
                    , ignore-tab-route
                comp-tabs
                  TabsOptions :selected (Some :card) :vertical? (Some true) :width $ Some 160
                  [] (TabRoute :tab :book |Book) (TabRoute :tab :card |Card) (TabRoute :tab :pl |Language)
                  , ignore-tab-route
              |breadcrumb $ demo-example $ comp-breadcrumb
                []
                  BreadcrumbItem :label |Home :href $ Some |#/index.html
                  BreadcrumbItem :label |Components :href $ Some |#/components.html
                  BreadcrumbItem :label |Navigation
                , None
              |pagination $ demo-example $ div
                {} $ :class-name $ str-spaced css/column css/gap8
                comp-pagination 6 20 None
                comp-pagination 2 5 None
              |steps $ demo-example
                comp-steps 1
                  [] (StepItem :title |Account) (StepItem :title |Profile) (StepItem :title |Review)
                  , None
                comp-steps 1
                  []
                    StepItem :title "|Create project" :description $ Some "|Pick a name."
                    StepItem :title "|Add members" :description $ Some "|Invite people."
                    StepItem :title |Deploy :description $ Some "|Ship the build."
                  Some $ StepsOptions :vertical? $ Some true
              _ $ <> |
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Element)
        'current-iso-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn current-iso-string ()
            :iso $ shared/date-now-snapshot
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'demo-example $ %{} 'CodeEntry
          :doc "|Render live component expressions above the same expressions formatted as Cirru code. The code text is generated when the macro expands, so the preview and the code cannot drift apart."
          :code $ quote $ defmacro demo-example (& exprs)
            let
                code $ trim $ ->
                  join-string
                    map exprs $ fn (e)
                      trim $ format-to-cirru e
                    , "|\n"
                  &str:replace "|\"\\\"" "|\""
                  &str:replace "|\\\"\"" "|\""
              quasiquote $ div
                {} $ :class-name style-demo-block
                div
                  {} $ :class-name style-demo-stage
                  ~@ exprs
                div
                  {} $ :class-name style-demo-code
                  comp-cirru-snippet ~code $ Option :none
          :examples $ []
          :schema $ quote $ Macro (& Syntax)
            -> $ Expr respo.schema/Element
        'doc-matches? $ %{} 'CodeEntry
          :doc "|True when the query is blank or appears, ignoring ASCII case, in the doc's title, name, group or summary."
          :code $ quote $ defn doc-matches? (doc query)
            let
                needle $ lower-ascii $ trim query
              if (blank? needle) true $ includes?
                lower-ascii $ str doc.:title "| " doc.:id "| comp-" doc.:id "| " doc.:group "| " doc.:summary
                , needle
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.component-docs/ComponentDoc String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |matches-fields)
            :code $ quote $ match
              find component-docs $ fn (doc) (= doc.:id |radio-group)
              (:some doc)
                do
                  assert= true $ doc-matches? doc "|  "
                  assert= true $ doc-matches? doc |RADIO
                  assert= true $ doc-matches? doc |comp-radio
                  assert= true $ doc-matches? doc |form
                  assert= true $ doc-matches? doc "|vertical layout"
                  assert= false $ doc-matches? doc |tooltip
              (:none) (raise "|radio-group doc is missing")
        'ignore-tab-route $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn ignore-tab-route (route dispatch!) &unit
          :examples $ []
          :schema $ quote $ Fn (TabRoute Value)
            Fn Op $ -> Unit
            -> Unit
            :generics Value Op
        'language-options $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def language-options
            [] (respo-ui.schema/SelectOption :value |calcit :label |Calcit) (respo-ui.schema/SelectOption :value |clojure :label |Clojure) (respo-ui.schema/SelectOption :value |haskell :label |Haskell)
              respo-ui.schema/SelectOption :value |rust :label |Rust :disabled $ Some true
          :examples $ []
          :schema $ quote $ List SelectOption
        'lower-ascii $ %{} 'CodeEntry
          :doc "|Lower-case ASCII letters so search ignores case. Calcit has no built-in lower-case."
          :code $ quote $ defn lower-ascii (text)
            foldl (range 65 91) text $ fn (acc code)
              &str:replace acc (char-from-code code)
                char-from-code $ + code 32
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'render-card-group $ %{} 'CodeEntry
          :doc "|One category heading and the grid of the given component cards."
          :code $ quote $ defn render-card-group (group docs)
            div
              {}
                :id $ str |category- group.:id
                :class-name style-card-group
              div
                {} $ :class-name style-group-title
                <> group.:title
              list->
                {} $ :class-name style-card-grid
                map docs $ fn (doc)
                  [] doc.:id $ render-component-card doc
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.sidebar/ComponentGroup (List respo-ui.comp.component-docs/ComponentDoc) (-> respo.schema/Element) (:features :io :state)
        'render-component-card $ %{} 'CodeEntry
          :doc "|A clickable card with the component's title, name and summary."
          :code $ quote $ defn render-component-card (doc)
            button
              {} (:type |button) (:class-name style-component-card)
                :on-click $ on-route $ component-path doc.:id
              div
                {} $ :class-name style-card-title
                <> doc.:title
              div
                {} $ :class-name style-card-name
                <> $ str |comp- doc.:id
              div
                {} $ :class-name style-card-summary
                <> doc.:summary
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.component-docs/ComponentDoc (-> respo.schema/Element) (:features :io :state)
        'render-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-entry (url title)
            div ({})
              a $ {} (:href url) (:target |_blank) (:rel |noreferrer) (:class-name css/link) (:inner-text title)
          :examples $ []
          :schema $ quote $ Fn String String (-> respo.schema/Element)
        'style-card-grid $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-grid
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fill, minmax(220px, 1fr))") (:gap tokens/space-3)
          :examples $ []
          :schema $ quote String
        'style-card-group $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-group
            {} $ |& $ {} (:margin-top tokens/space-8) (:scroll-margin-top tokens/space-4)
          :examples $ []
          :schema $ quote String
        'style-card-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-name
            {} $ |& $ {} (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:color tokens/color-primary-active)
          :examples $ []
          :schema $ quote String
        'style-card-summary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-summary
            {} $ |& $ {} (:margin-top tokens/space-1) (:font-size tokens/text-sm) (:line-height tokens/leading-normal) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-card-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-card-title
            {} $ |& $ {} (:font-size tokens/text-md) (:font-weight tokens/weight-semibold) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-component-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-component-card
            {}
              |& $ {} (:display :flex) (:flex-direction :column) (:align-items :flex-start) (:gap tokens/space-1) (:padding tokens/space-4) (:border-radius tokens/radius-lg) (:font-family tokens/font-sans) (:text-align :left) (:cursor :pointer) (:background-color tokens/color-surface) (:transition tokens/transition-colors)
                :border $ str "|1px solid " tokens/color-border
              |&:hover $ {} (:border-color tokens/color-primary-border) (:box-shadow tokens/shadow-sm)
              |&:focus-visible $ {} (:outline :none) (:border-color tokens/color-primary) (:box-shadow tokens/focus-ring)
          :examples $ []
          :schema $ quote String
        'style-components-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-components-page
            {} $ |& $ {} (:max-width |1040px) (:padding-bottom tokens/space-16)
          :examples $ []
          :schema $ quote String
        'style-demo-block $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-demo-block
            {} $ |& $ {} (:overflow :hidden) (:border-radius tokens/radius-lg) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-demo-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-demo-code
            {} $ |& $ {} (:padding "|4px 16px 8px")
          :examples $ []
          :schema $ quote String
        'style-demo-stage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-demo-stage
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:gap tokens/space-3) (:padding "|32px 24px") (:background-size "|16px 16px") (:background-color tokens/color-surface-subtle)
              :border-bottom $ str "|1px solid " tokens/color-border
              :background-image $ str "|radial-gradient(" tokens/color-border "| 1px, transparent 1px)"
          :examples $ []
          :schema $ quote String
        'style-group-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-group-title
            {} $ |& $ {} (:margin-bottom tokens/space-3) (:font-size tokens/text-lg) (:font-weight tokens/weight-semibold) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-hero-lead $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-lead
            {} $ |& $ {} (:max-width |680px) (:margin-top tokens/space-2) (:font-size tokens/text-md) (:line-height tokens/leading-relaxed) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-page-hero $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-page-hero
            {} $ |& $ {} (:padding tokens/space-6) (:border-radius tokens/radius-lg) (:background-color tokens/color-surface-subtle)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-page-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-page-title
            {} $ |& $ {} (:font-size tokens/text-3xl) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-resource-links $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-resource-links
            {} $ |& $ {} (:flex-wrap :wrap) (:margin-top tokens/space-3)
          :examples $ []
          :schema $ quote String
        'style-search-bar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-search-bar
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:gap tokens/space-3) (:margin-top tokens/space-6)
          :examples $ []
          :schema $ quote String
        'style-search-count $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-search-count
            {} $ |& $ {} (:font-size tokens/text-sm) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-search-input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-search-input
            {} $ |& $ {} (:flex 1) (:min-width |240px) (:max-width |420px)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry
        :doc "|Component overview page and the live examples shown on each component page."
        :code $ quote $ ns respo-ui.comp.components
          :require
            respo.core :refer $ defcomp div a <> list-> button
            respo-ui.css :as css
            respo-ui.tokens :as tokens
            respo.css :refer $ defstyle
            respo-ui.comp :refer $ comp-tabs comp-placeholder comp-cirru-snippet comp-button comp-attributes comp-snippet comp-time comp-tag comp-close comp-catoptric-text comp-copy comp-input comp-textarea comp-select comp-switch comp-checkbox comp-avatar comp-skeleton comp-spinner comp-empty comp-card comp-progress comp-alert comp-divider comp-radio-group comp-field comp-badge comp-breadcrumb comp-pagination comp-steps comp-collapse comp-kbd comp-tooltip
            js-ffi.shared :as shared
            respo-ui.schema :refer $ ButtonOptions InputOptions SelectOption SelectOptions SwitchOptions RadioGroupOptions FieldOptions BadgeOptions CardOptions CollapseOptions TooltipOptions AvatarOptions SkeletonOptions SpinnerOptions EmptyOptions DividerOptions TabsOptions TabRoute BreadcrumbItem StepItem StepsOptions AttributesOptions PresentationOptions
            respo-ui.comp.sidebar :refer $ on-route component-path component-groups
            respo-ui.comp.component-docs :refer $ component-docs
    'respo-ui.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                router $ respo-ui.schema/route-from-parsed $ :router store
                states store.:states
                route-name $ match router
                  (:index) :index
                  (:widgets) :widgets
                  (:layouts) :layouts
                  (:fonts) :fonts
                  (:design) :design
                  (:components) :components
                  (:component _) :component
                  (:utils) :utils
                  (:not-found _) :not-found
                  _ :index
              respo.core/create-list-element :div
                {}
                  :class-name $ str-spaced css/preset css/global css/fullscreen css/column
                  :style $ {} $ :overflow :hidden
                concat
                  [] $ [] 0 $ comp-topbar route-name
                  [] $ [] 1 $ respo.core/create-list-element :div
                    {} $ :class-name style-shell-body
                    concat
                      if (not= route-name :index)
                        [] $ [] 0 $ comp-sidenav route-name
                          match router
                            (:component id) id
                            _ |
                        []
                      [] $ [] 1 $ div
                        {} $ :class-name $ if (= route-name :index) css-content-home css-content
                        respo.schema/RenderNode :element $ div $ {} (:id |content-top)
                        respo.schema/RenderNode :component $ match router
                          (:index) (comp-home)
                          (:widgets) (comp-widgets-page)
                          (:layouts) (comp-layouts-page)
                          (:fonts) (comp-fonts-page)
                          (:design) (comp-design-page)
                          (:components)
                            let
                                branch $ >> states :components
                              comp-components-page (respo.core/state-cursor branch) (respo.core/pick-state branch 'String |)
                          (:component id) (comp-component-page id)
                          (:utils) (comp-utils-page)
                          (:not-found pp)
                            respo-ui.comp/comp-empty (to-lispy-string router) None
                          _ $ do (eprintln |unknown-router router) (comp-home)
                  if dev?
                    [] $ [] 2 $ comp-inspect |Store store
                      {} $ :bottom 0
                    []
          :examples $ []
          :schema $ quote $ Fn respo-ui.schema/Store (-> respo.schema/Component) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |conditional-child-keys)
            :code $ quote $ do
              let
                  home $ comp-container $ respo-ui.schema/Store :states ({}) :router (respo-router.parser/parse-address-typed |/index.html respo-ui.router/dict)
                  home-root $ match
                    .unwrap $ :tree home
                    (:element element) element
                    (:component _) (raise |expected-element-root)
                  body-node $ .unwrap $ :node
                    .unwrap $ .get (:children home-root) 1
                  body $ match body-node
                    (:element element) element
                    (:component _) (raise |expected-element-shell)
                assert= 0 $ :key $ .unwrap
                  .get (:children home-root) 0
                assert= 1 $ :key $ .unwrap
                  .get (:children home-root) 1
                assert= 1 $ count $ :children body
                assert= 1 $ :key $ .unwrap
                  .get (:children body) 0
              let
                  design $ comp-container $ respo-ui.schema/Store :states ({}) :router (respo-router.parser/parse-address-typed |/design.html respo-ui.router/dict)
                  design-root $ match
                    .unwrap $ :tree design
                    (:element element) element
                    (:component _) (raise |expected-element-root)
                  body-node $ .unwrap $ :node
                    .unwrap $ .get (:children design-root) 1
                  body $ match body-node
                    (:element element) element
                    (:component _) (raise |expected-element-shell)
                assert= 2 $ count $ :children body
                assert= 0 $ :key $ .unwrap
                  .get (:children body) 0
                assert= 1 $ :key $ .unwrap
                  .get (:children body) 1
            :tags $ #{} :js-only
        'comp-utils-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-utils-page ()
            div ({})
              div ({}) (<> |Utils)
              div
                {} $ :class-name $ str-spaced css/column css/gap8
                div ({}) (<> "|tab-echo! to open new tab and show EDN data.")
                div
                  {} $ :class-name $ str-spaced css/row css/gap8
                  div
                    {} $ :class-name $ str-spaced css/row css/gap8
                    button $ {} (:inner-text |Echo) (:class-name css/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn respo-ui.schema/Op $ -> Unit
                          -> Unit
                        tab-echo! $ {} (:type :message)
                          :demo $ {} $ :a 1
                          :vv $ range $ random-count
                        , &unit
                  comp-cirru-snippet "|respo-ui.util/tab-echo! data" None
                div
                  {} $ :class-name $ str-spaced css/row css/gap8
                  div
                    {} $ :class-name $ str-spaced css/row css/gap8
                    button $ {} (:inner-text |Echo) (:class-name css/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn respo-ui.schema/Op $ -> Unit
                          -> Unit
                        tab-echo!
                          {} (:type :message)
                            :demo $ {} $ :a 1
                            :html "|code <code> cc c cc </code>"
                          Some :json
                        , &unit
                  comp-cirru-snippet "|respo-ui.util/tab-echo! data :json" None
                div
                  {} $ :class-name $ str-spaced css/row css/gap8
                  div
                    {} $ :class-name $ str-spaced css/row css/gap8
                    button $ {} (:inner-text |Echo) (:class-name css/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn respo-ui.schema/Op $ -> Unit
                          -> Unit
                        tab-echo!
                          {} (:type :message)
                            :demo $ {} $ :a 1
                            :html "|code <code> cc c cc </code>"
                          Some :edn
                        , &unit
                  comp-cirru-snippet "|respo-ui.util/tab-echo! data :edn" None
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'css-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-content
            {}
              |$0 $ {} (:flex |1) (:min-width |0) (:overflow-y :auto) (:box-sizing :border-box) (:padding "|8px 32px 48px")
              |$0$0 $ {} (:contained "|@media (max-width: 760px)") (:padding "|8px 16px 48px")
          :examples $ []
          :schema $ quote String
        'css-content-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-content-home
            {} $ |$0 $ {} (:flex |1) (:min-width |0) (:overflow-y :auto)
          :examples $ []
          :schema $ quote String
        'random-count $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn random-count ()
            floor $ * 100 $ js-ffi.contract/expect-number |Math.random (js/Math.random)
          :examples $ []
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'style-shell-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-shell-body
            {} $ |& $ {} (:display :flex) (:flex |1) (:min-height |0)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.container
          :require
            respo.util.format :refer $ hsl
            respo.core :refer $ defcomp >> div span input button <>
            respo.comp.space :refer $ =<
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            respo-ui.comp.sidebar :refer $ comp-topbar comp-sidenav
            respo-ui.comp.home :refer $ comp-home
            respo-ui.comp.widgets-page :refer $ comp-widgets-page
            respo-ui.comp.layouts-page :refer $ comp-layouts-page
            respo-ui.comp.fonts-page :refer $ comp-fonts-page
            respo-ui.comp.design-page :refer $ comp-design-page
            respo-ui.comp.components :refer $ comp-components-page
            respo-ui.comp.component-page :refer $ comp-component-page
            respo.css :refer $ defstyle
            respo-ui.css :as css
            respo-ui.config :refer $ dev?
            respo-ui.util :refer $ tab-echo!
            respo-ui.comp :refer $ comp-cirru-snippet
    'respo-ui.comp.design-page $ %{} 'FileEntry
      :defs $ {}
        'DesignNote $ %{} 'CodeEntry (:doc "|A titled paragraph on the design system page.")
          :code $ quote $ defstruct DesignNote (:title String) (:body String)
          :examples $ []
          :schema $ quote StructDef
        'TokenGroup $ %{} 'CodeEntry (:doc "|A titled set of token names shown together.")
          :code $ quote $ defstruct TokenGroup (:title String)
            :names $ List String
          :examples $ []
          :schema $ quote StructDef
        'color-groups $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def color-groups
            []
              TokenGroup :title |Text :names $ [] |color-text |color-text-secondary |color-text-muted |color-text-disabled |color-text-inverse
              TokenGroup :title "|Surface and border" :names $ [] |color-bg |color-surface |color-surface-subtle |color-surface-muted |color-border |color-border-strong |color-border-hover
              TokenGroup :title |Primary :names $ [] |color-primary |color-primary-hover |color-primary-active |color-primary-soft |color-primary-border |color-focus
              TokenGroup :title |Info :names $ [] |color-info |color-info-soft |color-info-border |color-info-text
              TokenGroup :title |Success :names $ [] |color-success |color-success-soft |color-success-border |color-success-text
              TokenGroup :title |Warning :names $ [] |color-warning |color-warning-soft |color-warning-border |color-warning-text
              TokenGroup :title |Danger :names $ [] |color-danger |color-danger-soft |color-danger-border |color-danger-text |color-overlay
          :examples $ []
          :schema $ quote $ List TokenGroup
        'comp-design-page $ %{} 'CodeEntry
          :doc "|Design system page: principles, every token and the component conventions."
          :code $ quote $ defcomp comp-design-page ()
            div
              {} $ :class-name style-page
              div
                {} $ :class-name style-hero
                div
                  {} $ :class-name style-eyebrow
                  <> |Foundations
                div
                  {} $ :class-name style-title
                  <> "|Design system"
                div
                  {} $ :class-name style-lead
                  <> "|One set of tokens and rules behind every Respo UI component. Tokens are CSS custom properties named --rui-*, declared on :root by respo-ui.tokens, and read in Calcit through defs such as tokens/color-primary. Override the variables to theme an app; never write raw colors or sizes inside a component."
              render-principles
              render-section-head |color |Color "|A neutral gray ramp carries the interface. Blue is the single accent for actions, selection and focus. Green, amber and red only signal state. Components use the semantic names below, not the palette."
              render-palette
              render-color-groups
              render-section-head |typography |Typography "|Hind for interface text, Source Code Pro for code and keys, Josefin Sans only for brand titles. Body and controls use text-md; labels and descriptions step down to text-sm."
              render-token-table (tokens-of |font) :font
              render-token-table (tokens-of |text) :text
              render-section-head |spacing |Spacing "|Every padding, gap and offset comes from a 4px grid. Components own their inner spacing; space between components belongs to layout classes such as css/stack and css/cluster."
              render-token-table (tokens-of |space) :space
              render-section-head |shape |Shape "|Four radii: sm for small marks, md for controls, lg for containers, full for pills."
              render-token-table (tokens-of |radius) :radius
              render-section-head |sizing "|Control sizing" "|All interactive controls share three heights so they line up in a toolbar or a form row. md is the default."
              render-token-table (tokens-of |control) :control
              render-section-head |elevation |Elevation "|Shadows are reserved for surfaces that float. Resting cards use a border; hover and popovers lift with shadows; focus uses its own ring."
              render-token-table (tokens-of |shadow) :shadow
              render-section-head |motion "|Motion and layers" "|Transitions animate color, opacity and transform only, with duration-fast for hover and press. Layers keep floating surfaces in a fixed order."
              render-token-table (tokens-of |motion) :plain
              render-token-table (tokens-of |layer) :plain
              render-section-head |conventions "|Component conventions" "|Rules every component follows. New components and reviews check against this list."
              render-rules
              render-section-head |usage "|Using tokens" "|Read tokens in defstyle through respo-ui.tokens. To theme an app, override the variables after the library styles load."
              div
                {} $ :class-name style-usage
                comp-cirru-snippet "|ns app.comp.panel\n  :require\n    respo-ui.tokens :as tokens\n    respo.css :refer $ defstyle\n\ndefstyle style-panel $ {}\n  |& $ {} (:padding tokens/space-4) (:border-radius tokens/radius-lg)\n    :background-color tokens/color-surface\n    :border $ str \"|1px solid \" tokens/color-border" None
                comp-snippet "|:root {\n  --rui-blue-500: hsl(262 70% 56%);\n  --rui-blue-600: hsl(262 64% 48%);\n  --rui-radius-md: 4px;\n}" None
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'palette-families $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def palette-families ([] |gray |blue |green |amber |red)
          :examples $ []
          :schema $ quote $ List String
        'principles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def principles
            []
              DesignNote :title "|Quiet by default" :body "|Neutral surfaces and one accent. Color appears only when it means something: an action, a selection or a state."
              DesignNote :title "|Native first" :body "|Buttons, inputs, selects, details and checkboxes are native elements, so keyboard and screen reader behaviour come for free."
              DesignNote :title "|Controlled state" :body "|Values come in as arguments and changes go out through :on-change. Components keep no hidden state."
              DesignNote :title "|One geometry" :body "|Sizes come from a 4px grid, three control heights and four radii, so components line up without tweaks."
          :examples $ []
          :schema $ quote $ List DesignNote
        'render-color-groups $ %{} 'CodeEntry
          :doc "|Semantic colors as swatch cards, one row per role."
          :code $ quote $ defn render-color-groups ()
            list->
              {} $ :class-name style-color-groups
              map color-groups $ fn (group)
                [] group.:title $ div ({})
                  div
                    {} $ :class-name style-group-title
                    <> group.:title
                  list->
                    {} $ :class-name style-swatch-grid
                    map
                      filter (tokens-of |color)
                        fn (token) (includes? group.:names token.:name)
                      fn (token)
                        [] token.:name $ div
                          {} $ :class-name style-swatch-card
                          div $ {} (:class-name style-swatch-color)
                            :style $ {} $ :background-color (token-var token.:name)
                          div
                            {} $ :class-name style-swatch-meta
                            div
                              {} $ :class-name style-code
                              <> $ str |tokens/ token.:name
                            div
                              {} $ :class-name style-value
                              <> token.:value
                            div
                              {} $ :class-name style-swatch-note
                              <> token.:note
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Element)
        'render-palette $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-palette ()
            list->
              {} $ :class-name style-palette
              map palette-families $ fn (family)
                [] family $ div
                  {} $ :class-name style-palette-row
                  div
                    {} $ :class-name style-palette-name
                    <> family
                  list->
                    {} $ :class-name style-palette-ramp
                    map
                      filter (tokens-of |palette)
                        fn (token)
                          starts-with? token.:name $ str family |-
                      fn (token)
                        [] token.:name $ div
                          {} (:class-name style-ramp-step) (:title token.:value)
                          div $ {} (:class-name style-ramp-chip)
                            :style $ {} $ :background-color (token-var token.:name)
                          div
                            {} $ :class-name style-ramp-label
                            <> $ &str:replace token.:name (str family |-) |
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Element)
        'render-principles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-principles ()
            list->
              {} $ :class-name style-principles
              map principles $ fn (item)
                let
                    title item.:title
                    body item.:body
                  [] title $ div
                    {} $ :class-name style-principle
                    div
                      {} $ :class-name style-principle-title
                      <> title
                    div
                      {} $ :class-name style-principle-body
                      <> body
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Element)
        'render-rules $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-rules ()
            list->
              {} $ :class-name style-rules
              map rules $ fn (item)
                let
                    title item.:title
                    body item.:body
                  [] title $ div
                    {} $ :class-name style-rule
                    div
                      {} $ :class-name style-rule-title
                      <> title
                    div
                      {} $ :class-name style-principle-body
                      <> body
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Element)
        'render-sample $ %{} 'CodeEntry
          :doc "|Visual sample of one token, chosen by the kind of table."
          :code $ quote $ defn render-sample (kind token)
            let
                css-ref $ token-var token.:name
              match kind
                :swatch $ div $ {} (:class-name style-sample-swatch)
                  :style $ {} $ :background-color css-ref
                :font $ div
                  {} (:class-name style-sample-text)
                    :style $ {} $ :font-family css-ref
                  <> "|Aa 组件 0123"
                :text $ div
                  {} (:class-name style-sample-text)
                    :style $ if (starts-with? token.:name |text-)
                      {} $ :font-size css-ref
                      if (starts-with? token.:name |weight-)
                        {} $ :font-weight css-ref
                        {} $ :line-height css-ref
                  <> |Aa
                :space $ div $ {} (:class-name style-sample-space)
                  :style $ {} $ :width css-ref
                :radius $ div $ {} (:class-name style-sample-radius)
                  :style $ {} $ :border-radius css-ref
                :control $ div
                  {} (:class-name style-sample-control)
                    :style $ if (ends-with? token.:name |-padding)
                      {} $ :padding-inline css-ref
                      {} $ :height css-ref
                  <> |Button
                :shadow $ div $ {} (:class-name style-sample-shadow)
                  :style $ {} $ :box-shadow css-ref
                _ $ div
                  {} $ :class-name style-sample-plain
                  <> token.:value
          :examples $ []
          :schema $ quote $ Fn Tag tokens/DesignToken (-> respo.schema/Element)
        'render-section-head $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-section-head (id title lead)
            div
              {}
                :id $ str |design- id
                :class-name style-section-head
              div
                {} $ :class-name style-section-title
                <> title
              div
                {} $ :class-name style-section-lead
                <> lead
          :examples $ []
          :schema $ quote $ Fn String String String (-> respo.schema/Element)
        'render-token-table $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-token-table (tokens kind)
            div
              {} $ :class-name style-table
              div
                {} $ :class-name $ str-spaced style-row style-row-head
                <> |Sample
                <> |Token
                <> |Usage
              list-> ({})
                map tokens $ fn (token)
                  [] token.:name $ div
                    {} $ :class-name style-row
                    div
                      {} $ :class-name style-cell-sample
                      render-sample kind token
                    div ({})
                      div
                        {} $ :class-name style-code
                        <> $ str |tokens/ token.:name
                      div
                        {} $ :class-name style-value
                        <> $ str |--rui- token.:name "| · " token.:value
                    div
                      {} $ :class-name style-note
                      <> token.:note
          :examples $ []
          :schema $ quote $ Fn (List tokens/DesignToken) Tag (-> respo.schema/Element)
        'rules $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def rules
            []
              DesignNote :title |Sizes :body "|Controls are control-md high with control-md-padding and text-md, so inputs, selects and buttons line up. control-sm (with text-sm) suits dense toolbars and table rows; control-lg (with text-lg) suits prominent actions. Controls use radius-md; tags, badges and kbd use radius-sm."
              DesignNote :title |States :body "|Every interactive element styles hover, active, :focus-visible and disabled. Focus adds focus-ring and never removes the outline without it. Disabled uses color-text-disabled on color-surface-muted, cursor not-allowed and no hover."
              DesignNote :title |Intent :body "|:kind picks the intent: :info, :success, :warning or :error, mapped to the info, success, warning and danger tokens. Solid fills use color-*; soft surfaces use color-*-soft, color-*-border and color-*-text."
              DesignNote :title |Validation :body "|An invalid field gets a color-danger border, aria-invalid and a message in color-danger-text below it. Required marks use color-danger-text."
              DesignNote :title |Spacing :body "|Inner padding and gaps use space-* tokens. A component sets no outer margin; the parent layout spaces its children."
              DesignNote :title |Text :body "|Body and controls: text-md, leading-normal. Labels: text-sm, weight-medium. Captions: text-xs, color-text-muted. Titles use weight-semibold, not the display font."
              DesignNote :title |Motion :body "|Animate color, background, opacity and transform with duration-fast and ease. Expanding content uses duration-normal. Wrap anything larger in prefers-reduced-motion."
              DesignNote :title |Accessibility :body "|Text contrast is at least 4.5:1. Icon-only controls carry aria-label. Targets are at least 24px. State is exposed with aria attributes, not only color."
              DesignNote :title |Naming :body "|Options structs are named <Component>Options in respo-ui.schema. Style defs are style-<component>-<part>. Components read colors, font sizes, radii, control heights, shadows and durations from tokens/<name> and contain no raw hsl values. Paddings and gaps stay on the 4px grid."
          :examples $ []
          :schema $ quote $ List DesignNote
        'style-cell-sample $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cell-sample
            {} $ |& $ {} (:display :flex) (:align-items :center) (:min-height tokens/control-md) (:min-width 0) (:overflow :hidden)
          :examples $ []
          :schema $ quote String
        'style-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-code
            {} $ |& $ {} (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:color tokens/color-text) (:overflow-wrap :anywhere)
          :examples $ []
          :schema $ quote String
        'style-color-groups $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-color-groups
            {} $ |& $ {} (:display :flex) (:flex-direction :column) (:gap tokens/space-6) (:margin-top tokens/space-8)
          :examples $ []
          :schema $ quote String
        'style-eyebrow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-eyebrow
            {} $ |& $ {} (:font-size tokens/text-sm) (:font-weight tokens/weight-semibold) (:color tokens/color-primary) (:line-height tokens/leading-normal)
          :examples $ []
          :schema $ quote String
        'style-group-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-group-title
            {} $ |& $ {} (:margin-bottom tokens/space-2) (:font-size tokens/text-sm) (:font-weight tokens/weight-semibold) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-hero $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero
            {} $ |& $ {} (:padding "|32px 0 8px") (:max-width |760px)
          :examples $ []
          :schema $ quote String
        'style-lead $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-lead
            {} $ |& $ {} (:margin-top tokens/space-3) (:font-size tokens/text-lg) (:line-height tokens/leading-relaxed) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-note $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-note
            {} $ |& $ {} (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-page
            {} $ |& $ {} (:max-width |1080px) (:padding-bottom tokens/space-16) (:color tokens/color-text)
          :examples $ []
          :schema $ quote String
        'style-palette $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-palette
            {} $ |& $ {} (:display :flex) (:flex-direction :column) (:gap tokens/space-3) (:margin-bottom tokens/space-6)
          :examples $ []
          :schema $ quote String
        'style-palette-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-palette-name
            {} $ |& $ {} (:width |56px) (:flex-shrink 0) (:font-family tokens/font-mono) (:font-size tokens/text-sm) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-palette-ramp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-palette-ramp
            {} $ |& $ {} (:display :flex) (:flex 1) (:min-width 0) (:gap tokens/space-1) (:overflow-x :auto)
          :examples $ []
          :schema $ quote String
        'style-palette-row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-palette-row
            {} $ |& $ {} (:display :flex) (:align-items :center) (:gap tokens/space-4)
          :examples $ []
          :schema $ quote String
        'style-principle $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-principle
            {} $ |& $ {} (:padding tokens/space-5) (:border-radius tokens/radius-lg) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border
              :border-top $ str "|3px solid " tokens/color-primary
          :examples $ []
          :schema $ quote String
        'style-principle-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-principle-body
            {} $ |& $ {} (:margin-top tokens/space-2) (:font-size tokens/text-sm) (:line-height tokens/leading-normal) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-principle-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-principle-title
            {} $ |& $ {} (:font-size tokens/text-lg) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight)
          :examples $ []
          :schema $ quote String
        'style-principles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-principles
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(220px, 1fr))") (:gap tokens/space-4) (:margin-top tokens/space-8)
          :examples $ []
          :schema $ quote String
        'style-ramp-chip $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-ramp-chip
            {} $ |& $ {} (:height tokens/control-lg) (:border-radius tokens/radius-md)
              :box-shadow $ str "|inset 0 0 0 1px " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-ramp-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-ramp-label
            {} $ |& $ {} (:margin-top tokens/space-1) (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:line-height tokens/leading-normal) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-ramp-step $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-ramp-step
            {} $ |& $ {} (:flex "|1 0 56px") (:max-width |96px)
          :examples $ []
          :schema $ quote String
        'style-row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-row
            {}
              |& $ {} (:display :grid)
                :grid-template-columns "|112px minmax(160px, 1.2fr) minmax(140px, 1fr) minmax(160px, 1.4fr)"
                :gap tokens/space-4
                :align-items :center
                :padding "|10px 16px"
                :font-size tokens/text-sm
                :line-height tokens/leading-normal
                :border-top $ str "|1px solid " tokens/color-border
              |&:first-child $ {} $ :border-top :none
          :examples $ []
          :schema $ quote String
        'style-row-head $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-row-head
            {} $ |& $ {} (:font-size tokens/text-xs) (:font-weight tokens/weight-semibold) (:text-transform :uppercase) (:letter-spacing |0.04em) (:color tokens/color-text-muted) (:background-color tokens/color-surface-subtle)
          :examples $ []
          :schema $ quote String
        'style-rule $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-rule
            {} $ |& $ {} (:padding tokens/space-4) (:border-radius tokens/radius-lg) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-rule-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-rule-title
            {} $ |& $ {} (:font-size tokens/text-md) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight)
          :examples $ []
          :schema $ quote String
        'style-rules $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-rules
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(300px, 1fr))") (:gap tokens/space-3)
          :examples $ []
          :schema $ quote String
        'style-sample-control $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-control
            {} $ |& $ {} (:display :inline-flex) (:align-items :center) (:height tokens/control-md) (:padding-inline tokens/control-md-padding) (:border-radius tokens/radius-md) (:font-size tokens/text-sm) (:color tokens/color-text) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border-strong
          :examples $ []
          :schema $ quote String
        'style-sample-plain $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-plain
            {} $ |& $ {} (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:color tokens/color-text-secondary) (:overflow-wrap :anywhere)
          :examples $ []
          :schema $ quote String
        'style-sample-radius $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-radius
            {} $ |& $ {} (:width tokens/control-lg) (:height tokens/control-lg) (:background-color tokens/color-primary-soft)
              :border $ str "|2px solid " tokens/color-primary
          :examples $ []
          :schema $ quote String
        'style-sample-shadow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-shadow
            {} $ |& $ {} (:width |72px) (:height tokens/control-md) (:border-radius tokens/radius-md) (:background-color tokens/color-surface)
          :examples $ []
          :schema $ quote String
        'style-sample-space $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-space
            {} $ |& $ {} (:height tokens/space-3) (:border-radius tokens/radius-sm) (:background-color tokens/color-primary)
          :examples $ []
          :schema $ quote String
        'style-sample-swatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-swatch
            {} $ |& $ {} (:width |72px) (:height tokens/control-md) (:border-radius tokens/radius-md)
              :box-shadow $ str "|inset 0 0 0 1px " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-sample-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sample-text
            {} $ |& $ {} (:white-space :nowrap) (:line-height tokens/leading-tight)
          :examples $ []
          :schema $ quote String
        'style-section-head $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-section-head
            {} $ |& $ {} (:margin-top tokens/space-12) (:margin-bottom tokens/space-4) (:scroll-margin-top tokens/space-4) (:max-width |760px)
          :examples $ []
          :schema $ quote String
        'style-section-lead $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-section-lead
            {} $ |& $ {} (:margin-top tokens/space-2) (:font-size tokens/text-md) (:line-height tokens/leading-normal) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-section-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-section-title
            {} $ |& $ {} (:font-size tokens/text-2xl) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight)
          :examples $ []
          :schema $ quote String
        'style-swatch-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-swatch-card
            {} $ |& $ {} (:border-radius tokens/radius-lg) (:overflow :hidden) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-swatch-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-swatch-color
            {} $ |& $ {} (:height |56px)
              :border-bottom $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-swatch-grid $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-swatch-grid
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fill, minmax(150px, 1fr))") (:gap tokens/space-3)
          :examples $ []
          :schema $ quote String
        'style-swatch-meta $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-swatch-meta
            {} $ |& $ {} (:padding "|8px 12px 10px") (:line-height tokens/leading-normal)
          :examples $ []
          :schema $ quote String
        'style-swatch-note $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-swatch-note
            {} $ |& $ {} (:margin-top tokens/space-1) (:font-size tokens/text-xs) (:color tokens/color-text-secondary)
          :examples $ []
          :schema $ quote String
        'style-table $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-table
            {} $ |& $ {} (:margin-bottom tokens/space-4) (:border-radius tokens/radius-lg) (:overflow :hidden) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-border
          :examples $ []
          :schema $ quote String
        'style-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-title
            {} $ |& $ {} (:margin-top tokens/space-1) (:font-size tokens/text-3xl) (:font-weight tokens/weight-semibold) (:line-height tokens/leading-tight)
          :examples $ []
          :schema $ quote String
        'style-usage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-usage
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(min(100%, 420px), 1fr))") (:gap tokens/space-4) (:align-items :start)
          :examples $ []
          :schema $ quote String
        'style-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-value
            {} $ |& $ {} (:font-family tokens/font-mono) (:font-size tokens/text-xs) (:color tokens/color-text-muted) (:overflow-wrap :anywhere)
          :examples $ []
          :schema $ quote String
        'token-var $ %{} 'CodeEntry (:doc "|CSS var() reference for a token name.")
          :code $ quote $ defn token-var (name) (str "|var(--rui-" name "|)")
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'tokens-of $ %{} 'CodeEntry (:doc "|Tokens of one group, in declaration order.")
          :code $ quote $ defn tokens-of (group)
            filter tokens/design-tokens $ fn (token) (= token.:group group)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List tokens/DesignToken
      :ns $ %{} 'NsEntry (:doc "|Design system page of the showcase site.")
        :code $ quote $ ns respo-ui.comp.design-page
          :require
            respo.core :refer $ defcomp div <> list->
            respo.css :refer $ defstyle
            respo-ui.tokens :as tokens
            respo-ui.comp :refer $ comp-cirru-snippet comp-snippet
    'respo-ui.comp.docs $ %{} 'FileEntry
      :defs $ {} $ 'comp-doc-block
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-doc-block (text)
            div $ {} (:inner-text text)
              :style $ {} (:white-space :pre-wrap) (:line-height |1.6) (:color |#555)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.docs
          :require $ respo.core :refer $ defcomp div
    'respo-ui.comp.fonts-page $ %{} 'FileEntry
      :defs $ {}
        'comp-fonts-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-fonts-page ()
            div ({})
              div
                {} $ :style style-section
                <> "|Normal fonts"
              comp-doc-block "|which can be used with `css/font-normal`. It's Hind fonts."
              render-font-demo css/font-normal ui/font-normal 300
              render-font-demo css/font-normal ui/font-normal 400
              render-font-demo css/font-normal ui/font-normal 500
              space-x 0
              div
                {} $ :style style-section
                <> "|Fancy fonts"
              comp-doc-block "|which can be used with `css/font-fancy`. Josefin Sans is used here."
              render-font-demo css/font-fancy! ui/font-fancy 100
              render-font-demo css/font-fancy! ui/font-fancy 300
              render-font-demo css/font-fancy! ui/font-fancy 400
              space-x 0
              div
                {} $ :style style-section
                <> "|Code fonts"
              comp-doc-block "|which can be used with `css/font-code`."
              render-font-demo css/font-code ui/font-code 100
              render-font-demo css/font-code ui/font-code 300
              render-font-demo css/font-code ui/font-code 400
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'css-demo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-demo
            {} $ |& $ {} (:font-size 16) (:font-weight |bold) (:line-height |32px)
          :examples $ []
          :schema $ quote String
        'render-font-demo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-font-demo (css-family family weight)
            div
              {}
                :class-name $ str-spaced css-family css-demo
                :style $ {} $ :font-weight weight
              <> $ str "|This is a demo of the font, guess what you like: " family "| " weight
          :examples $ []
          :schema $ quote $ Fn String String Number (-> respo.schema/Element)
        'style-section $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-section
            {} (:font-size 24) (:font-family ui/font-fancy) (:line-height |60px)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.fonts-page
          :require
            respo.core :refer $ defcomp div <>
            respo-ui.css :as css
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x
            respo.css :refer $ defstyle
            respo-ui.comp.docs :refer $ comp-doc-block
    'respo-ui.comp.home $ %{} 'FileEntry
      :defs $ {}
        'comp-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-home ()
            div ({})
              div
                {} $ :class-name style-hero
                div
                  {} $ :class-name style-hero-inner
                  div
                    {} $ :class-name style-hero-badge
                    <> $ str |v config/version "| · Calcit + Respo"
                  div
                    {} $ :class-name style-hero-title
                    <> "|Respo UI"
                  div
                    {} $ :class-name style-hero-tagline
                    <> "|Typed UI components for Respo apps"
                  div
                    {} $ :class-name style-hero-lead
                    <> "|Controlled controls, named option structs and static CSS classes, written in Calcit. Copy a snippet, pass your state in, and keep the rest of the app in your store."
                  div
                    {} $ :class-name style-hero-actions
                    comp-button "|Browse components" $ Some $ ButtonOptions :kind (Some :primary) :on-click
                      Some $ on-route |components.html
                    comp-button "|Layout classes" $ Some $ ButtonOptions :on-click
                      Some $ on-route |layouts.html
                    a $ {} (:href |https://github.com/Respo/respo-ui.calcit) (:target |_blank) (:rel |noreferrer)
                      :class-name $ str-spaced css/button style-hero-link
                      :inner-text |GitHub
                  div
                    {} $ :class-name style-hero-install
                    comp-cirru-snippet (str "|Respo/respo-ui.calcit |" config/version) None
              div
                {} $ :class-name style-home-section
                div
                  {} $ :class-name style-feature-grid
                  render-feature "|Typed option structs" "|Every component takes positional data and one Option of a named struct. Write only the fields you use; the checker catches typos."
                  render-feature "|Controlled by design" "|Values go in, :on-change comes out with d!. No hidden component state, so the store stays the single source of truth."
                  render-feature "|Static CSS" "|Styles are generated once by defstyle. Rendering only joins short class names, with no per-render style objects."
                  render-feature "|Accessible defaults" "|Native details, radio and checkbox elements, roles and aria labels, and visible keyboard focus come built in."
              div
                {} $ :class-name style-home-section
                div
                  {} $ :class-name style-home-heading
                  <> "|See it at a glance"
                div
                  {} $ :class-name style-home-sub
                  <> "|Real components from the library, rendered live. Open the components page for each one with its code."
                div
                  {} $ :class-name style-gallery-sheet
                  comp-home-gallery
              div
                {} $ :class-name style-home-section
                div
                  {} $ :class-name style-home-heading
                  <> "|Everything in the box"
                div
                  {} $ :class-name style-home-sub
                  <> "|33 components in six groups. Pick a group to jump into the components page."
                keyed->
                  {} $ :class-name style-cat-grid
                  map component-groups $ fn (group)
                    keyed-element group.:id $ render-cat-card group
              div
                {} $ :class-name style-home-section
                div
                  {} $ :class-name style-home-heading
                  <> "|Quick start"
                div
                  {} $ :class-name style-home-sub
                  <> "|Add the module to deps.cirru, run caps, then import components and their option structs."
                div
                  {} $ :class-name $ str-spaced css/stack css/gap8
                  comp-cirru-snippet
                    str "|{} (:calcit-version |0.53.0)\n  :dependencies $ {}\n    |Respo/respo-ui.calcit |" config/version
                    , None
                  comp-cirru-snippet "|ns app.comp.demo $ :require\n  respo-ui.comp :refer $ comp-button\n  respo-ui.schema :refer $ ButtonOptions\n\ncomp-button |Save $ Option :some $ ButtonOptions :kind (Option :some :primary)" None
                  div
                    {} $ :class-name style-home-sub
                    <> "|Use Calcit CLI and @calcit/procs 0.53.0 together. Options are the last argument: pass Option :none for defaults, or write only the fields you use. Dialogs and prompts live in respo-alerts."
              div
                {} $ :class-name style-footer
                <> $ str "|Respo UI " config/version "| · MIT · Built with Calcit and Respo"
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component) (:features :io :state)
        'comp-home-gallery $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-home-gallery ()
            div
              {} $ :class-name style-gallery
              comp-card
                div
                  {} $ :class-name $ str-spaced css/column css/gap8
                  comp-input | $ respo-ui.schema/opts InputOptions :placeholder "|Search components"
                  comp-select |calcit language-options None
                  comp-switch true $ respo-ui.schema/opts SwitchOptions :label "|Compact mode"
                  div
                    {} $ :class-name $ str-spaced css/row css/gap8
                    comp-button |Cancel
                    comp-button |Save $ respo-ui.schema/opts ButtonOptions :kind :primary
                Some $ CardOptions :title $ Some "|Form controls"
              comp-card
                div
                  {} $ :class-name $ str-spaced css/column css/gap8
                  comp-alert :success "|All checks passed"
                  comp-alert :warning "|Usage is approaching the limit"
                  comp-progress 72
                  div
                    {} $ :class-name $ str-spaced css/row-middle css/gap8
                    comp-badge |12 $ respo-ui.schema/opts BadgeOptions :kind :info
                    comp-badge |New $ respo-ui.schema/opts BadgeOptions :kind :success
                    comp-tag :info |beta
                    comp-tag :error |deprecated
                Some $ CardOptions :title $ Some |Feedback
              comp-card
                div
                  {} $ :class-name $ str-spaced css/column css/gap16
                  comp-tabs
                    TabsOptions :selected $ Some :book
                    [] (TabRoute :tab :book |Book) (TabRoute :tab :card |Card) (TabRoute :tab :pl |Language)
                    , ignore-tab-route
                  comp-pagination 4 9 None
                  comp-steps 1
                    [] (StepItem :title |Account) (StepItem :title |Profile) (StepItem :title |Review)
                    , None
                Some $ CardOptions :title $ Some |Navigation
              comp-card
                div
                  {} $ :class-name $ str-spaced css/column css/gap16
                  div
                    {} $ :class-name $ str-spaced css/row-middle css/gap8
                    comp-avatar |CY $ respo-ui.schema/opts AvatarOptions :size :small
                    comp-avatar |RS None
                    comp-avatar |UI $ respo-ui.schema/opts AvatarOptions :size :large
                  div
                    {} $ :class-name $ str-spaced css/row-middle css/gap8
                    <> "|Search with"
                    comp-kbd ([] |Ctrl |K) None
                  comp-attributes $ AttributesOptions :items $ []
                    respo-ui.schema/AttributeItem :label (Some |Name) :value (Some |Respo) :span None
                    respo-ui.schema/AttributeItem :label (Some |Language) :value (Some |Calcit) :span None
                Some $ CardOptions :title $ Some "|Data display"
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'render-cat-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-cat-card (group)
            div
              {} (:class-name style-cat-card)
                :on-click $ on-route |components.html
              div
                {} $ :class-name style-cat-title
                <> group.:title
              div
                {} $ :class-name style-cat-items
                <> $ join-string (group-item-ids group.:id) "|  "
          :examples $ []
          :schema $ quote $ Fn respo-ui.comp.sidebar/ComponentGroup (-> respo.schema/Element) (:features :io :state)
        'render-feature $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-feature (title text)
            div
              {} $ :class-name style-feature-card
              div
                {} $ :class-name style-feature-title
                <> title
              div
                {} $ :class-name style-feature-text
                <> text
          :examples $ []
          :schema $ quote $ Fn String String (-> respo.schema/Element)
        'style-cat-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cat-card
            {}
              |& $ {} (:padding "|16px 18px") (:border-radius |10px) (:cursor :pointer) (:background-color :white) (:transition "|border-color 120ms, box-shadow 120ms")
                :border $ str "|1px solid " $ hsl 220 15 91
              |&:hover $ {}
                :border-color $ hsl 205 70 75
                :box-shadow $ str "|0 2px 10px " $ hsl 205 60 50 0.12
          :examples $ []
          :schema $ quote String
        'style-cat-grid $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cat-grid
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(300px, 1fr))") (:gap |16px)
          :examples $ []
          :schema $ quote String
        'style-cat-items $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cat-items
            {} $ |& $ {} (:margin-top |8px) (:font-size |13px) (:line-height |1.8) (:font-family ui/font-code)
              :color $ hsl 220 10 46
          :examples $ []
          :schema $ quote String
        'style-cat-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cat-title
            {} $ |& $ {} (:font-size |15px) (:font-weight |600)
              :color $ hsl 220 25 18
          :examples $ []
          :schema $ quote String
        'style-feature-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-feature-card
            {} $ |& $ {} (:padding "|18px 20px") (:border-radius |10px) (:background-color :white)
              :border $ str "|1px solid " $ hsl 220 15 91
              :border-top $ str "|3px solid " $ hsl 205 85 62
          :examples $ []
          :schema $ quote String
        'style-feature-grid $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-feature-grid
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(230px, 1fr))") (:gap |16px)
          :examples $ []
          :schema $ quote String
        'style-feature-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-feature-text
            {} $ |& $ {} (:margin-top |6px) (:font-size |14px) (:line-height |1.7)
              :color $ hsl 220 10 40
          :examples $ []
          :schema $ quote String
        'style-feature-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-feature-title
            {} $ |& $ {} (:font-size |16px) (:font-weight |600) (:line-height |1.4)
              :color $ hsl 220 25 18
          :examples $ []
          :schema $ quote String
        'style-footer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-footer
            {} $ |& $ {} (:margin-top |64px) (:padding "|24px 24px 40px") (:text-align :center) (:font-size |13px)
              :color $ hsl 220 10 50
              :border-top $ str "|1px solid " $ hsl 220 15 93
          :examples $ []
          :schema $ quote String
        'style-gallery $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-gallery
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(min(100%, 440px), 1fr))") (:gap |16px)
          :examples $ []
          :schema $ quote String
        'style-gallery-sheet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-gallery-sheet
            {} $ |& $ {} (:padding |20px) (:border-radius |12px) (:background-size "|16px 16px")
              :border $ str "|1px solid " $ hsl 220 15 93
              :background-color $ hsl 220 25 99
              :background-image $ str "|radial-gradient(" (hsl 220 15 88) "|  1px, transparent 1px)"
          :examples $ []
          :schema $ quote String
        'style-hero $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero
            {} $ |& $ {} (:padding "|72px 24px 56px") (:text-align :center)
              :background-image $ str "|radial-gradient(ellipse 80% 70% at 50% 0%, " (hsl 205 90 95) "|, transparent 70%)"
          :examples $ []
          :schema $ quote String
        'style-hero-actions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-actions
            {} $ |& $ {} (:display :flex) (:justify-content :center) (:flex-wrap :wrap) (:gap |12px) (:margin-top |28px)
          :examples $ []
          :schema $ quote String
        'style-hero-badge $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-badge
            {} $ |& $ {} (:display :inline-block) (:padding "|2px 12px") (:border-radius |12px) (:font-size |13px) (:line-height |22px)
              :color $ hsl 205 70 38
              :background-color $ hsl 205 90 95
              :border $ str "|1px solid " $ hsl 205 80 88
          :examples $ []
          :schema $ quote String
        'style-hero-inner $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-inner
            {} $ |& $ {} (:max-width |760px) (:margin "|0 auto")
          :examples $ []
          :schema $ quote String
        'style-hero-install $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-install
            {} $ |& $ {} (:max-width |420px) (:margin "|28px auto 0") (:text-align :left)
          :examples $ []
          :schema $ quote String
        'style-hero-lead $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-lead
            {} $ |& $ {} (:max-width |600px) (:margin "|14px auto 0") (:font-size |16px) (:line-height |1.7)
              :color $ hsl 220 10 40
          :examples $ []
          :schema $ quote String
        'style-hero-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-link
            {} $ |& $ {} (:text-decoration :none) (:display :inline-flex) (:align-items :center) (:box-sizing :border-box)
          :examples $ []
          :schema $ quote String
        'style-hero-tagline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-tagline
            {} $ |& $ {} (:margin-top |12px) (:font-size |24px) (:font-weight |500) (:line-height |1.3)
              :color $ hsl 220 25 18
          :examples $ []
          :schema $ quote String
        'style-hero-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-hero-title
            {} $ |& $ {} (:margin-top |20px) (:font-family ui/font-fancy) (:font-size |64px) (:font-weight |300) (:line-height |1.1) (:letter-spacing |-0.01em) (:color :transparent) (:background-clip |text) (:-webkit-background-clip |text)
              :background-image $ str "|linear-gradient(120deg, " (hsl 205 90 48) "|, " (hsl 265 70 56) "|)"
          :examples $ []
          :schema $ quote String
        'style-home-heading $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-home-heading
            {} $ |& $ {} (:font-family ui/font-fancy) (:font-size |30px) (:font-weight |500) (:line-height |1.3)
              :color $ hsl 220 25 18
          :examples $ []
          :schema $ quote String
        'style-home-section $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-home-section
            {} $ |& $ {} (:max-width |1080px) (:margin "|0 auto") (:padding "|48px 24px 0") (:box-sizing :border-box)
          :examples $ []
          :schema $ quote String
        'style-home-sub $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-home-sub
            {} $ |& $ {} (:margin "|6px 0 22px") (:font-size |15px) (:line-height |1.6)
              :color $ hsl 220 10 42
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.home
          :require
            respo.core :refer $ defcomp div a <> keyed-> keyed-element
            respo.css :refer $ defstyle
            respo.util.format :refer $ hsl
            respo-ui.comp :refer $ comp-cirru-snippet comp-button comp-card comp-input comp-select comp-switch comp-alert comp-progress comp-badge comp-tag comp-tabs comp-pagination comp-steps comp-avatar comp-kbd comp-attributes
            respo-ui.css :as css
            respo-ui.core :as ui
            respo-ui.config :as config
            respo-ui.schema :refer $ ButtonOptions InputOptions SwitchOptions CardOptions BadgeOptions TabsOptions TabRoute StepItem AvatarOptions AttributesOptions
            respo-ui.comp.sidebar :refer $ on-route component-groups group-item-ids
            respo-ui.comp.components :refer $ ignore-tab-route language-options
    'respo-ui.comp.layouts-page $ %{} 'FileEntry
      :defs $ {}
        'comp-layouts-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-layouts-page ()
            div
              {} $ :class-name $ str-spaced css/content-container style-layout-page
              div
                {} $ :class-name style-layout-hero
                div
                  {} $ :class-name style-layout-title
                  <> |Layouts
                comp-doc-block "|Use small layout primitives as stable CSS classes, then compose spacing and presentation classes at the call site. The examples below resize naturally without JavaScript layout calculations."
                div
                  {} $ :class-name $ str-spaced css/cluster css/gap8
                  div
                    {} $ :class-name style-class-chip
                    <> |css/stack
                  div
                    {} $ :class-name style-class-chip
                    <> |css/cluster
                  div
                    {} $ :class-name style-class-chip
                    <> |css/responsive-grid
                  div
                    {} $ :class-name style-class-chip
                    <> |css/with-sidebar
                  div
                    {} $ :class-name style-class-chip
                    <> |css/split-layout
                  div
                    {} $ :class-name style-class-chip
                    <> |css/reel
                  div
                    {} $ :class-name style-class-chip
                    <> |css/cover
                  div
                    {} $ :class-name style-class-chip
                    <> |css/content-container
              render-layout-section "|Stack + Cluster" "|Use `css/stack` for vertical rhythm and `css/cluster` for wrapped actions, tags, filters, or compact controls. Add `css/gap8` or `css/gap16` separately so spacing stays explicit." $ div
                {} $ :class-name style-demo-surface
                div
                  {} $ :class-name $ str-spaced css/stack css/gap16
                  render-box "|Primary content"
                  render-box "|Supporting content"
                  div
                    {} $ :class-name $ str-spaced css/cluster css/gap8
                    div
                      {} $ :class-name style-class-chip
                      <> |Design
                    div
                      {} $ :class-name style-class-chip
                      <> |Engineering
                    div
                      {} $ :class-name style-class-chip
                      <> |Documentation
                    div
                      {} $ :class-name style-class-chip
                      <> |Operations
              render-layout-section "|Responsive Grid" "|The grid uses `auto-fit` and a safe 240px preferred width. Cards fill available space and collapse to one column in narrow containers without media-query state in application code." $ div
                {} $ :class-name $ str-spaced css/responsive-grid css/gap16 style-demo-surface
                render-box |Overview
                render-box |Activity
                render-box |Members
                render-box |Usage
                render-box |Settings
              render-layout-section |Sidebar "|Place the navigation first and the main region last. `css/with-sidebar` assigns flexible bases and wraps the regions when the container becomes narrow." $ div
                {} $ :class-name $ str-spaced css/with-sidebar css/gap16 style-demo-surface
                div
                  {} $ :class-name $ str-spaced css/stack css/gap8 style-sidebar-pane
                  <> |Navigation
                  div
                    {} $ :class-name style-class-chip
                    <> |Overview
                  div
                    {} $ :class-name style-class-chip
                    <> |Members
                  div
                    {} $ :class-name style-class-chip
                    <> |Settings
                div
                  {} $ :class-name $ str-spaced css/stack css/gap8 style-content-pane
                  <> "|Main content"
                  render-box "|Flexible content region"
                  render-box "|Keeps min-width under control"
              render-layout-section "|Split Toolbar" "|Use `css/split-layout` for two-edge headers and toolbars. It wraps instead of overflowing, while nested `css/cluster` groups keep related actions together." $ div
                {} $ :class-name $ str-spaced css/split-layout css/gap16 style-demo-surface
                div
                  {} $ :class-name $ str-spaced css/stack css/gap8
                  <> "|Project members"
                  div
                    {} $ :class-name style-class-chip
                    <> "|24 active"
                div
                  {} $ :class-name $ str-spaced css/cluster css/gap8
                  div
                    {} $ :class-name style-class-chip
                    <> |Filter
                  div
                    {} $ :class-name style-class-chip
                    <> |Invite
                  div
                    {} $ :class-name style-class-chip
                    <> |Export
              render-layout-section "|Horizontal Reel" "|A reel is useful for previews, compact cards, and touch-friendly overflow. Children keep their intrinsic width and snap gently while scrolling." $ div
                {} $ :class-name $ str-spaced css/reel css/gap16 style-demo-surface
                div
                  {} $ :class-name $ str-spaced style-demo-item style-reel-item
                  <> "|Preview 1"
                div
                  {} $ :class-name $ str-spaced style-demo-item style-reel-item
                  <> "|Preview 2"
                div
                  {} $ :class-name $ str-spaced style-demo-item style-reel-item
                  <> "|Preview 3"
                div
                  {} $ :class-name $ str-spaced style-demo-item style-reel-item
                  <> "|Preview 4"
              render-layout-section "|Cover + Container" "|Combine `css/cover` with `css/content-container` for focused screens such as sign-in, onboarding, empty states, and presentation stages. The preview shortens the cover height only for this documentation page." $ div
                {} $ :class-name $ str-spaced css/cover style-cover-preview
                div
                  {} $ :class-name $ str-spaced css/content-container css/stack css/gap8 style-cover-card
                  div
                    {} $ :class-name style-layout-title
                    <> "|Focused content"
                  <> "|Centered vertically, bounded horizontally."
                  div
                    {} $ :class-name $ str-spaced css/cluster css/gap8 css/row-center
                    div
                      {} $ :class-name style-class-chip
                      <> |Continue
                    div
                      {} $ :class-name style-class-chip
                      <> "|Learn more"
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'render-box $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-box (label)
            div
              {} $ :class-name style-demo-item
              <> label
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Element)
        'render-layout-section $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-layout-section (title description demo)
            div
              {} $ :class-name style-layout-section
              div
                {} $ :class-name style-layout-title
                <> title
              comp-doc-block description
              , demo
          :examples $ []
          :schema $ quote $ Fn String String respo.schema/Element (-> respo.schema/Element)
        'style-class-chip $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-class-chip
            {} $ |& $ {} (:padding "|4px 8px") (:border-radius |999px)
              :background-color $ hsl 0 0 93
              :font-family ui/font-code
              :font-size 12
              :line-height |20px
          :examples $ []
          :schema $ quote String
        'style-content-pane $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-content-pane
            {} $ |& $ {} (:padding 16) (:border-radius |8px)
              :background-color $ hsl 165 45 94
              :color $ hsl 165 45 28
          :examples $ []
          :schema $ quote String
        'style-cover-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cover-card
            {} $ |& $ {} (:padding "|20px 24px") (:border-radius |12px) (:background-color :white)
              :box-shadow $ str "|0 12px 36px " $ hsl 35 30 70 0.25
              :text-align :center
          :examples $ []
          :schema $ quote String
        'style-cover-preview $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-cover-preview
            {} $ |& $ {} (:min-height |240px!important) (:border-radius |12px)
              :background-color $ hsl 35 70 95
          :examples $ []
          :schema $ quote String
        'style-demo-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-demo-item
            {} $ |& $ {} (:display :grid) (:place-items :center) (:min-height 72) (:padding 12) (:border-radius |8px)
              :background-color $ hsl 210 60 95
              :color $ hsl 210 55 32
              :font-family ui/font-code
              :font-size 12
              :border $ str "|1px solid " $ hsl 210 40 86
          :examples $ []
          :schema $ quote String
        'style-demo-surface $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-demo-surface
            {} $ |& $ {} (:padding 16) (:border-radius |12px)
              :border $ str "|1px solid " $ hsl 0 0 88
              :background-color $ hsl 0 0 99
              :min-width 0
          :examples $ []
          :schema $ quote String
        'style-layout-hero $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-layout-hero
            {} $ |& $ {} (:padding "|24px 28px") (:border-radius |16px)
              :background-color $ hsl 210 60 97
              :border $ str "|1px solid " $ hsl 210 30 88
          :examples $ []
          :schema $ quote String
        'style-layout-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-layout-page
            {} $ |& $ {} (:padding-block "|24px 64px")
          :examples $ []
          :schema $ quote String
        'style-layout-section $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-layout-section
            {} $ |& $ {} (:margin-top 40)
          :examples $ []
          :schema $ quote String
        'style-layout-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-layout-title
            {} $ |& $ {} (:font-size 22) (:line-height |1.3) (:font-weight |600) (:margin-bottom 8)
          :examples $ []
          :schema $ quote String
        'style-reel-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-reel-item
            {} $ |& $ {} (:width 220) (:min-height 112)
          :examples $ []
          :schema $ quote String
        'style-sidebar-pane $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sidebar-pane
            {} $ |& $ {} (:padding 16) (:border-radius |8px)
              :background-color $ hsl 265 50 95
              :color $ hsl 265 45 32
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.layouts-page
          :require
            respo.core :refer $ defcomp div <>
            respo-ui.core :as ui
            respo.util.format :refer $ hsl
            respo.css :refer $ defstyle
            respo-ui.css :as css
            respo-ui.comp.docs :refer $ comp-doc-block
    'respo-ui.comp.sidebar $ %{} 'FileEntry
      :defs $ {}
        'ComponentGroup $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ComponentGroup (:id String) (:title String)
          :examples $ []
          :schema $ quote StructDef
        'comp-sidebar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-sidebar (router-name)
            div
              {} $ :style $ {} (:width 160) (:margin-right 24)
              div
                {} $ :style $ {} (:text-align :right)
                div $ {} $ :style style-logo
              space-x 0
              render-entry |index.html "|Respo UI" $ = :index router-name
              render-entry |layouts.html |Layouts $ = :layouts router-name
              render-entry |widgets.html |Widgets $ = :widgets router-name
              render-entry |fonts.html |Fonts $ = :fonts router-name
              render-entry |components.html |Components $ = :components router-name
              render-entry |utils.html |Utils $ = :utils router-name
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component) (:features :io :state)
        'comp-sidenav $ %{} 'CodeEntry
          :doc "|Left navigation. On component routes it lists every component, highlighting active-id."
          :code $ quote $ defcomp comp-sidenav (route-name active-id)
            respo.core/create-list-element :div
              {} $ :class-name style-sidenav
              concat
                [] $ [] 0 $ div
                  {} $ :class-name style-nav-title
                  <> |Overview
                [] $ [] 1 $ render-nav-item |index.html |Introduction (= route-name :index)
                [] $ [] 2 $ div
                  {} $ :class-name style-nav-title
                  <> |Foundations
                [] $ [] 3 $ render-nav-item |design.html "|Design system" (= route-name :design)
                if (= route-name :design)
                  [] $ [] 4 $ keyed-> ({})
                    map design-sections $ fn (section)
                      keyed-element section.:id $ div
                        {} (:class-name css-nav-sub)
                          :on-click $ on-jump $ str |#design- section.:id
                        <> section.:title
                  []
                [] $ [] 5 $ render-nav-item |layouts.html |Layouts (= route-name :layouts)
                [] $ [] 6 $ render-nav-item |fonts.html |Fonts (= route-name :fonts)
                [] $ [] 7 $ div
                  {} $ :class-name style-nav-title
                  <> |Components
                [] $ [] 8 $ render-nav-item |components.html |Overview (= route-name :components)
                [] $ [] 9 $ keyed-> ({})
                  map component-groups $ fn (group)
                    keyed-element group.:id $ render-nav-group group active-id
                [] $ [] 10 $ div
                  {} $ :class-name style-nav-title
                  <> |More
                [] $ [] 11 $ render-nav-item |widgets.html |Widgets (= route-name :widgets)
                [] $ [] 12 $ render-nav-item |utils.html |Utils (= route-name :utils)
          :examples $ []
          :schema $ quote $ Fn Tag String (-> respo.schema/Component) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |conditional-child-keys)
            :code $ quote $ let
                index-children $ match
                  .unwrap $ :tree $ comp-sidenav :index |
                  (:element element) (:children element)
                  (:component _) (raise |expected-element-root)
                design-children $ match
                  .unwrap $ :tree $ comp-sidenav :design |
                  (:element element) (:children element)
                  (:component _) (raise |expected-element-root)
              assert= 12 $ count index-children
              assert= 5 $ :key $ .unwrap (.get index-children 4)
              assert= 12 $ :key $ .unwrap (.get index-children 11)
              assert= 13 $ count design-children
              assert= 4 $ :key $ .unwrap (.get design-children 4)
              assert= 5 $ :key $ .unwrap (.get design-children 5)
            :tags $ #{} :js-only
        'comp-topbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-topbar (route-name)
            div
              {} $ :class-name style-topbar
              div
                {} (:class-name style-brand)
                  :on-click $ on-route |index.html
                div $ {} $ :class-name style-brand-logo
                div
                  {} $ :class-name style-brand-name
                  <> "|Respo UI"
                div
                  {} $ :class-name style-version
                  <> config/version
              div
                {} $ :class-name style-topbar-nav
                render-top-link |design.html |Design $ = route-name :design
                render-top-link |components.html |Components $ or (= route-name :components) (= route-name :component)
                render-top-link |layouts.html |Layouts $ = route-name :layouts
                render-top-link |widgets.html |Widgets $ = route-name :widgets
                render-top-link |fonts.html |Fonts $ = route-name :fonts
                render-top-link |utils.html |Utils $ = route-name :utils
              div $ {} $ :class-name css/expand
              a $ {} (:href |https://github.com/Respo/respo-ui.calcit) (:target |_blank) (:rel |noreferrer) (:class-name css-nav-link) (:inner-text |GitHub)
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component) (:features :io :state)
        'component-groups $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def component-groups
            [] (ComponentGroup :id |form :title "|Form controls") (ComponentGroup :id |navigation :title |Navigation) (ComponentGroup :id |disclosure :title "|Disclosure and hints") (ComponentGroup :id |feedback :title |Feedback) (ComponentGroup :id |data :title "|Data display") (ComponentGroup :id |utilities :title "|Code and utilities")
          :examples $ []
          :schema $ quote $ List ComponentGroup
        'component-path $ %{} 'CodeEntry (:doc "|Router path of one component page.")
          :code $ quote $ defn component-path (id) (str |component/ id)
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'css-nav-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-item
            {}
              |$0 $ {} (:padding "|0 10px") (:line-height |30px) (:border-radius |6px) (:font-size |14px) (:cursor :pointer) (:transition "|background-color 120ms")
                :color $ hsl 220 12 32
              |$0:hover $ {} $ :background-color (hsl 220 20 96)
          :examples $ []
          :schema $ quote String
        'css-nav-item-active $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-item-active
            {} $ |$0 $ {} (:padding "|0 10px") (:line-height |30px) (:border-radius |6px) (:font-size |14px) (:font-weight |600) (:cursor :pointer)
              :color $ hsl 205 80 40
              :background-color $ hsl 205 90 96
          :examples $ []
          :schema $ quote String
        'css-nav-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-link
            {}
              |$0 $ {} (:padding "|0 12px") (:line-height |32px) (:border-radius |6px) (:font-size |14px) (:cursor :pointer) (:text-decoration :none) (:transition "|background-color 120ms")
                :color $ hsl 220 12 38
              |$0:hover $ {}
                :color $ hsl 220 25 16
                :background-color $ hsl 220 20 96
          :examples $ []
          :schema $ quote String
        'css-nav-link-active $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-link-active
            {} $ |$0 $ {} (:padding "|0 12px") (:line-height |32px) (:border-radius |6px) (:font-size |14px) (:font-weight |600) (:cursor :pointer) (:text-decoration :none)
              :color $ hsl 205 80 40
              :background-color $ hsl 205 90 96
          :examples $ []
          :schema $ quote String
        'css-nav-sub $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-sub
            {}
              |$0 $ {} (:padding "|0 10px 0 22px") (:line-height |28px) (:border-radius tokens/radius-md) (:font-size tokens/text-sm) (:cursor :pointer) (:color tokens/color-text-secondary)
              |$0:hover $ {} (:color tokens/color-primary) (:background-color tokens/color-surface-subtle)
          :examples $ []
          :schema $ quote String
        'css-nav-sub-active $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav-sub-active
            {} $ |$0 $ {} (:padding "|0 10px 0 22px") (:line-height |28px) (:border-radius tokens/radius-md) (:font-size tokens/text-sm) (:font-weight tokens/weight-medium) (:cursor :pointer) (:color tokens/color-primary-active) (:background-color tokens/color-primary-soft)
          :examples $ []
          :schema $ quote String
        'css-sidebar-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-sidebar-entry
            {}
              |$0 $ {} (:line-height |40px) (:font-size 20) (:cursor |pointer) (:font-weight |lighter) (:font-family ui/font-fancy) (:text-align :right) (:padding "|0 16px")
                :color $ hsl 0 0 20
              |$0:hover $ {} $ :background-color (hsl 0 0 97)
          :examples $ []
          :schema $ quote String
        'design-sections $ %{} 'CodeEntry
          :doc "|Sections of the design system page, linked from the side navigation."
          :code $ quote $ def design-sections
            [] (ComponentGroup :id |color :title |Color) (ComponentGroup :id |typography :title |Typography) (ComponentGroup :id |spacing :title |Spacing) (ComponentGroup :id |shape :title |Shape) (ComponentGroup :id |sizing :title "|Control sizing") (ComponentGroup :id |elevation :title |Elevation) (ComponentGroup :id |motion :title "|Motion and layers") (ComponentGroup :id |conventions :title |Conventions) (ComponentGroup :id |usage :title "|Using tokens")
          :examples $ []
          :schema $ quote $ List ComponentGroup
        'group-item-ids $ %{} 'CodeEntry
          :doc "|Ids of the components in one group, in component-docs order. The sidenav, home cards and pager all read this order."
          :code $ quote $ defn group-item-ids (group-id)
            map
              filter component-docs $ fn (doc) (= doc.:group group-id)
              fn (doc) doc.:id
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List String
        'item-title $ %{} 'CodeEntry
          :doc "|Display title of a component id, from component-docs."
          :code $ quote $ defn item-title (id)
            match
              find component-docs $ fn (doc) (= doc.:id id)
              (:some doc) doc.:title
              (:none) id
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'on-jump $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-jump (selector)
            fn (e d!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
              match (query-selector selector)
                (:some el) (element-scroll-into-view! el)
                (:none) &unit
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/EventHandler) (:features :js-ffi)
        'on-route $ %{} 'CodeEntry
          :doc "|Navigate to a router path and scroll the content area back to the top."
          :code $ quote $ defn on-route (path-name) (on-route-to path-name |#content-top)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/EventHandler) (:features :io :js-ffi :state)
        'on-route-to $ %{} 'CodeEntry
          :doc "|Click handler that navigates to path-name, then scrolls the element matching selector into view."
          :code $ quote $ defn on-route-to (path-name selector)
            fn (e dispatch!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
              dispatch! $ respo-ui.schema/Op :router/nav path-name
              match (query-selector selector)
                (:some el) (element-scroll-into-view! el)
                (:none) &unit
          :examples $ []
          :schema $ quote $ Fn String String (-> respo.schema/EventHandler) (:features :io :js-ffi :state)
        'render-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-entry (path title selected?)
            div
              {} (:class-name css-sidebar-entry)
                :style $ if selected?
                  {} $ :background-color $ hsl 0 0 50 0.1
                  {}
                :on-click $ on-route path
              <> title
          :examples $ []
          :schema $ quote $ Fn String String Bool (-> respo.schema/Element) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |conditional-absence)
            :code $ quote $ do
              assert= "|<div class=\"css-sidebar-entry__respo-ui_comp_sidebar\"><span>Components</span></div>" $ respo.render.html/make-string $ render-entry |components |Components false
              assert= "|<div class=\"css-sidebar-entry__respo-ui_comp_sidebar\" style=\"background-color:hsl(0,0%,50%,0.1);\"><span>Components</span></div>" $ respo.render.html/make-string $ render-entry |components |Components true
            :tags $ #{} :js-only
        'render-nav-group $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-nav-group (group active-id)
            div ({})
              div
                {} $ :class-name style-nav-sub-title
                <> group.:title
              keyed-> ({})
                map (group-item-ids group.:id)
                  fn (item)
                    keyed-element item $ div
                      {}
                        :class-name $ if (= item active-id) css-nav-sub-active css-nav-sub
                        :on-click $ on-route $ component-path item
                      <> $ item-title item
          :examples $ []
          :schema $ quote $ Fn ComponentGroup String (-> respo.schema/Element) (:features :io :state)
        'render-nav-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-nav-item (path title active?)
            div
              {}
                :class-name $ if active? css-nav-item-active css-nav-item
                :on-click $ on-route path
              <> title
          :examples $ []
          :schema $ quote $ Fn String String Bool (-> respo.schema/Element) (:features :io :state)
        'render-top-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-top-link (path title active?)
            div
              {}
                :class-name $ if active? css-nav-link-active css-nav-link
                :on-click $ on-route path
              <> title
          :examples $ []
          :schema $ quote $ Fn String String Bool (-> respo.schema/Element) (:features :io :state)
        'style-brand $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-brand
            {} $ |& $ {} (:display :flex) (:align-items :center) (:gap |10px) (:cursor :pointer) (:flex-shrink 0)
          :examples $ []
          :schema $ quote String
        'style-brand-logo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-brand-logo
            {} $ |& $ {} (:width |28px) (:height |28px) (:background-size :cover) (:border-radius |6px)
              :background-image "|url(https://cos-sh.tiye.me/cos-up/bb4c2755050318e864b56f59145d726e-SubstractRespo.png)"
          :examples $ []
          :schema $ quote String
        'style-brand-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-brand-name
            {} $ |& $ {} (:font-family ui/font-fancy) (:font-size |22px) (:font-weight |300) (:line-height |1) (:white-space :nowrap)
              :color $ hsl 220 25 16
          :examples $ []
          :schema $ quote String
        'style-logo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-logo
            {}
              :background-image "|url(https://cos-sh.tiye.me/cos-up/bb4c2755050318e864b56f59145d726e-SubstractRespo.png)"
              :width 80
              :height 80
              :background-size :cover
              :display :inline-block
              :vertical-align :text-bottom
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'style-nav-sub-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-nav-sub-title
            {} $ |& $ {} (:margin "|12px 0 2px") (:padding "|0 10px 0 12px") (:font-size tokens/text-xs) (:font-weight tokens/weight-semibold) (:letter-spacing |0.02em) (:color tokens/color-text-muted)
          :examples $ []
          :schema $ quote String
        'style-nav-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-nav-title
            {} $ |& $ {} (:margin "|18px 0 6px") (:padding "|0 10px") (:font-size |12px) (:font-weight |600) (:letter-spacing |0.04em) (:text-transform :uppercase)
              :color $ hsl 220 10 52
          :examples $ []
          :schema $ quote String
        'style-sidenav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sidenav
            {}
              |& $ {} (:width |232px) (:flex-shrink 0) (:box-sizing :border-box) (:overflow-y :auto) (:padding "|20px 12px 48px 20px")
                :border-right $ str "|1px solid " $ hsl 220 15 94
              |&& $ {} (:contained "|@media (max-width: 760px)") (:display :none)
          :examples $ []
          :schema $ quote String
        'style-topbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-topbar
            {} $ |& $ {} (:display :flex) (:align-items :center) (:gap |20px) (:flex-shrink 0) (:height |56px) (:padding "|0 16px") (:box-sizing :border-box) (:background-color :white)
              :border-bottom $ str "|1px solid " $ hsl 220 15 92
          :examples $ []
          :schema $ quote String
        'style-topbar-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-topbar-nav
            {} $ |& $ {} (:display :flex) (:align-items :center) (:gap |4px) (:min-width 0) (:overflow-x :auto) (:white-space :nowrap)
          :examples $ []
          :schema $ quote String
        'style-version $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-version
            {} $ |& $ {} (:padding "|1px 8px") (:border-radius |10px) (:font-family ui/font-code) (:font-size |12px) (:line-height |18px)
              :color $ hsl 220 15 42
              :background-color $ hsl 220 20 95
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.sidebar
          :require
            respo.core :refer $ defcomp div <> a keyed-> keyed-element
            respo-ui.core :as ui
            respo.util.format :refer $ hsl
            respo.comp.space :refer $ space-x
            respo.css :refer $ defstyle
            respo-ui.css :as css
            respo-ui.config :as config
            js-ffi.browser :refer $ query-selector element-scroll-into-view!
            respo-ui.tokens :as tokens
            respo-ui.comp.component-docs :refer $ component-docs
    'respo-ui.comp.widgets-page $ %{} 'FileEntry
      :defs $ {}
        'comp-tags-styles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-tags-styles ()
            div
              {} $ :class-name $ str-spaced css/row-middle css/gap8
              span $ {} (:inner-text |css/tag) (:class-name css/tag)
              span $ {} (:inner-text |css/tag-stroke) (:class-name css/tag-stroke)
              span $ {} (:inner-text |css/tag-outline) (:class-name css/tag-outline)
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'comp-widgets-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-widgets-page ()
            div ({})
              div ({}) (<> |Widgets)
              div ({}) (<> "|link to external pages" ui/text-label) (space-x 0)
                a $ {} (:class-name css/link) (:inner-text |link)
              div ({}) (<> "|slight link without underscore" ui/text-label) (space-x 0)
                a $ {} (:class-name css/link-slight) (:inner-text |link)
              space-x 0
              div
                {} $ :style $ {} (:display |flex) (:align-items |stretch) (:flex-direction |row) (:gap 16)
                button
                  {} $ :class-name css/button-primary
                  <> |css/button-primary
                button
                  {} $ :class-name css/button
                  <> |css/button
                button
                  {} $ :class-name css/button-danger-outline
                  <> |css/button-danger-outline
                button
                  {} $ :class-name css/button-danger
                  <> |css/button-danger
              space-x 0
              div ({})
                input $ {} (:placeholder "|Some short text") (:class-name css/input)
                space-x 16
                button
                  {} $ :class-name css/button
                  <> |Add
                space-x 16
                <> |nothing ui/text-label
              space-x 0
              div ({})
                select
                  {} $ :class-name css/select
                  option $ {} (:selected true) (:inner-text |Haskell)
                  option $ {} (:selected false) (:inner-text |Clojure)
                  option $ {} (:selected false) (:inner-text |OCaml)
              space-x 0
              div ({})
                textarea $ {} (:placeholder "|Some long text") (:class-name css/textarea)
                space-x 16
                button
                  {} $ :class-name css/button
                  <> |Add
              div $ {} $ :style
                {} (:height 1) (:width |50%)
                  :background-color $ hsl 0 0 90
                  :margin "|48px 12px"
              space-x 0
              div ({})
                div ({}) (<> |Checkboxes ui/text-label)
                space-x 0
                comp-checkbox false $ respo-ui.schema/opts respo-ui.schema/SwitchOptions :label "|Option A"
                space-x 0
                comp-checkbox true $ respo-ui.schema/opts respo-ui.schema/SwitchOptions :label "|Option B (default checked)"
                space-x 0
                comp-checkbox false $ respo-ui.schema/opts respo-ui.schema/SwitchOptions :label "|Option C (disabled)" :disabled true
              space-x 0
              comp-tags-styles
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.comp.widgets-page
          :require
            respo.core :refer $ defcomp div input textarea button span select option a <> >>
            respo.comp.space :refer $ space-x
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.util.format :refer $ hsl
            respo-ui.comp :refer $ comp-checkbox
    'respo-ui.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            &= |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:title "|Respo UI") (:icon |http://cdn.tiye.me/logo/respo.png) (:storage-key |respo-ui)
          :examples $ []
          :schema $ quote $ Map Tag String
        'version $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def version |0.16.17
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.config
    'respo-ui.core $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def button
            {} (:display :inline-flex) (:align-items :center) (:justify-content :center) (:gap tokens/space-1-5) (:box-sizing :border-box) (:min-width tokens/space-16) (:height tokens/control-md) (:padding-block 0) (:border-radius tokens/radius-md) (:font-family tokens/font-sans) (:font-size tokens/text-md) (:font-weight tokens/weight-medium) (:line-height tokens/leading-tight) (:text-align :center) (:white-space :nowrap) (:vertical-align :middle) (:cursor :pointer) (:user-select :none) (:outline :none) (:padding-inline tokens/control-md-padding)
              :border $ str "|1px solid " tokens/color-border-strong
              :color tokens/color-text
              :background-color tokens/color-surface
              :transition tokens/transition-colors
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'button-danger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def button-danger
            merge-styles button $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-danger) (:border-color tokens/color-danger)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'button-primary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def button-primary
            merge-styles button $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-primary) (:border-color tokens/color-primary)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def card
            {} $ :padding tokens/space-4
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'center $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def center
            {} (:display |flex) (:flex-direction |column) (:justify-content |center) (:align-items |center)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'checkbox $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def checkbox
            {} (:accent-color tokens/color-primary) (:width tokens/space-4) (:height tokens/space-4) (:margin 0) (:cursor :pointer) (:vertical-align :middle)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'checkbox-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def checkbox-label
            {} (:display :inline-flex) (:align-items :center) (:gap tokens/space-2) (:line-height tokens/leading-tight) (:cursor :pointer) (:user-select :none)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'column $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def column
            {} (:display |flex) (:align-items |stretch) (:flex-direction |column)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'column-dispersive $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def column-dispersive
            {} (:display |flex) (:align-items |center) (:justify-content |space-around) (:flex-direction |column)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'column-evenly $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def column-evenly
            {} (:display |flex) (:align-items |center) (:justify-content |space-evenly) (:flex-direction |column)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'column-parted $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def column-parted
            {} (:display :flex) (:align-items :stretch) (:justify-content :space-between) (:flex-direction :column)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'default-fonts $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def default-fonts "|Hind,Verdana,'Hiragino Sans GB','WenQuanYi Micro Hei','Microsoft Yahei',sans-serif"
          :examples $ []
          :schema $ quote String
        'expand $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def expand
            {} (:flex |1) (:overflow :auto)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'flex $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def flex
            {} $ :flex 1
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'font-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def font-code "|Source Code Pro, Menlo, Ubuntu Mono, Consolas, monospace"
          :examples $ []
          :schema $ quote String
        'font-fancy $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def font-fancy "|Josefin Sans, Helvetica neue, Arial, sans-serif"
          :examples $ []
          :schema $ quote String
        'font-normal $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def font-normal "|Hind, Helvatica, Arial, sans-serif"
          :examples $ []
          :schema $ quote String
        'fullscreen $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def fullscreen
            {} (:position |absolute) (:left 0) (:top 0) (:width |100%) (:height |100%) (:overflow :auto)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'global $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def global
            {} (:line-height tokens/leading-normal) (:font-size tokens/text-md) (:font-family tokens/font-sans) (:color tokens/color-text)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'hsl $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn hsl (h s l a)
            match a
              (:some alpha)
                str "|hsl(" h |, s |%, l |%, alpha "|)"
              (:none) (str "|hsl(" h |, s |%, l "|%)")
          :examples $ []
          :schema $ quote $ Fn Number Number Number (Option Number) (-> String)
        'input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def input
            {} (:box-sizing :border-box) (:height tokens/control-md) (:min-width |120px) (:padding-inline tokens/control-md-padding) (:border-radius tokens/radius-md) (:outline :none) (:font-family tokens/font-sans) (:font-size tokens/text-md) (:line-height tokens/leading-tight) (:vertical-align :middle)
              :border $ str "|1px solid " tokens/color-border-strong
              :color tokens/color-text
              :background-color tokens/color-surface
              :transition tokens/transition-colors
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            {} (:display :inline-block) (:height tokens/control-sm) (:line-height tokens/control-sm) (:margin tokens/space-1) (:color tokens/color-primary) (:text-decoration :underline) (:text-underline-offset |2px) (:cursor :pointer) (:user-select :none) (:transition tokens/transition-colors)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'merge-styles $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn merge-styles (base overrides) (&merge base overrides)
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (Map Tag V)
            -> $ Map Tag V
            :generics V
        'row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def row
            {} (:display |flex) (:align-items |stretch) (:flex-direction |row)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'row-center $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def row-center
            {} (:display |flex) (:align-items |center) (:justify-content |center) (:flex-direction |row)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'row-dispersive $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def row-dispersive
            {} (:display |flex) (:align-items |center) (:justify-content |space-around) (:flex-direction |row)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'row-evenly $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def row-evenly
            {} (:display |flex) (:align-items |center) (:flex-direction |row) (:justify-content |space-evenly)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'row-middle $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def row-middle
            {} (:display :flex) (:align-items :center) (:justify-content :flex-start) (:flex-direction :row)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'row-parted $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def row-parted
            {} (:display |flex) (:align-items |center) (:justify-content |space-between) (:flex-direction |row)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'select $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def select
            {} (:box-sizing :border-box) (:height tokens/control-md) (:min-width |120px) (:padding-inline tokens/control-md-padding) (:border-radius tokens/radius-md) (:outline :none) (:font-family tokens/font-sans) (:font-size tokens/text-md) (:vertical-align :middle) (:cursor :pointer)
              :border $ str "|1px solid " tokens/color-border-strong
              :color tokens/color-text
              :background-color tokens/color-surface
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def tag
            {} (:display :inline-block) (:padding "|0 8px") (:border-radius tokens/radius-sm) (:font-size tokens/text-sm) (:line-height tokens/space-5) (:color tokens/color-text-inverse) (:background-color tokens/color-primary)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'tag-outline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def tag-outline
            merge-styles tag $ {} (:color tokens/color-primary-active) (:background-color tokens/color-surface)
              :border $ str "|1px solid " tokens/color-primary-border
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'tag-stroke $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def tag-stroke
            merge-styles tag $ {} (:color tokens/color-primary-active) (:background-color tokens/color-primary-soft)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'text-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def text-label
            {} (:display :inline-block) (:line-height tokens/control-md) (:font-size tokens/text-md) (:color tokens/color-text) (:vertical-align :middle)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'textarea $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def textarea
            {} (:box-sizing :border-box) (:min-width |240px) (:padding "|8px 12px") (:border-radius tokens/radius-md) (:outline :none) (:font-family tokens/font-sans) (:font-size tokens/text-md) (:line-height tokens/leading-normal) (:vertical-align :top)
              :border $ str "|1px solid " tokens/color-border-strong
              :color tokens/color-text
              :background-color tokens/color-surface
              :transition tokens/transition-colors
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.core
          :require $ respo-ui.tokens :as tokens
    'respo-ui.css $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle button
            {} (|$0 ui/button)
              |$0:hover $ {} (:color tokens/color-primary) (:border-color tokens/color-primary) (:background-color tokens/color-surface)
              |$0:active $ {} (:color tokens/color-primary-active) (:border-color tokens/color-primary-active) (:background-color tokens/color-primary-soft)
              |$0:focus-visible $ {} (:border-color tokens/color-primary) (:box-shadow tokens/focus-ring)
              "|$0:disabled, $0:disabled:hover, $0:disabled:active" $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:border-color tokens/color-border) (:background-color tokens/color-surface-muted) (:box-shadow :none)
          :examples $ []
          :schema $ quote String
        'button-danger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle button-danger
            {} (|$0 ui/button-danger)
              |$0:hover $ {} (:background-color tokens/color-danger-text) (:border-color tokens/color-danger-text)
              |$0:active $ {} (:background-color tokens/color-danger-text) (:border-color tokens/color-danger-text)
              |$0:focus-visible $ {} $ :box-shadow tokens/focus-ring
              "|$0:disabled, $0:disabled:hover, $0:disabled:active" $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:border-color tokens/color-border) (:background-color tokens/color-surface-muted) (:box-shadow :none)
          :examples $ []
          :schema $ quote String
        'button-danger-outline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle button-danger-outline
            {}
              |$0 $ ui/merge-styles ui/button $ {} (:color tokens/color-danger-text) (:border-color tokens/color-danger)
              |$0:hover $ {} $ :background-color tokens/color-danger-soft
              |$0:active $ {} (:background-color tokens/color-danger-soft) (:border-color tokens/color-danger-text)
              |$0:focus-visible $ {} $ :box-shadow tokens/focus-ring
              "|$0:disabled, $0:disabled:hover, $0:disabled:active" $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:border-color tokens/color-border) (:background-color tokens/color-surface-muted) (:box-shadow :none)
          :examples $ []
          :schema $ quote String
        'button-primary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle button-primary
            {} (|$0 ui/button-primary)
              |$0:hover $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-primary-hover) (:border-color tokens/color-primary-hover)
              |$0:active $ {} (:color tokens/color-text-inverse) (:background-color tokens/color-primary-active) (:border-color tokens/color-primary-active)
              |$0:focus-visible $ {} $ :box-shadow tokens/focus-ring
              "|$0:disabled, $0:disabled:hover, $0:disabled:active" $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:border-color tokens/color-border) (:background-color tokens/color-surface-muted) (:box-shadow :none)
          :examples $ []
          :schema $ quote String
        'card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle card
            {} $ |& $ {} (:padding tokens/space-4)
          :examples $ []
          :schema $ quote String
        'center $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle center
            {} $ |$0 ui/center
          :examples $ []
          :schema $ quote String
        'checkbox $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle checkbox
            {} (|$0 ui/checkbox)
              |$0:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring) (:border-radius tokens/radius-sm)
              |$0:disabled $ {} $ :cursor :not-allowed
          :examples $ []
          :schema $ quote String
        'checkbox-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle checkbox-label
            {} $ |$0 ui/checkbox-label
          :examples $ []
          :schema $ quote String
        'cluster $ %{} 'CodeEntry
          :doc "|Wrapping inline group for tags, actions, and compact controls."
          :code $ quote $ defstyle cluster
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:min-width 0)
          :examples $ []
          :schema $ quote String
        'column $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle column
            {} $ |$0 ui/column
          :examples $ []
          :schema $ quote String
        'column-dispersive $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle column-dispersive
            {} $ |$0 ui/column-dispersive
          :examples $ []
          :schema $ quote String
        'column-evenly $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle column-evenly
            {} $ |$0 ui/column-evenly
          :examples $ []
          :schema $ quote String
        'column-parted $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle column-parted
            {} $ |$0 ui/column-parted
          :examples $ []
          :schema $ quote String
        'content-container $ %{} 'CodeEntry
          :doc "|Centered content container capped at 1120px with 16px viewport gutters."
          :code $ quote $ defstyle content-container
            {} $ |& $ {} (:width "|min(calc(100% - 32px), 1120px)") (:margin-inline :auto) (:min-width 0)
          :examples $ []
          :schema $ quote String
        'cover $ %{} 'CodeEntry
          :doc "|Viewport-height centered layout for empty states, authentication, and focused content."
          :code $ quote $ defstyle cover
            {} $ |& $ {} (:display :grid) (:place-items :center) (:min-height |100vh) (:min-width 0)
          :examples $ []
          :schema $ quote String
        'expand $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle expand
            {} $ |$0 ui/expand
          :examples $ []
          :schema $ quote String
        'flex $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle flex
            {} $ |$0 $ {} (:flex |1)
          :examples $ []
          :schema $ quote String
        'font-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle font-code
            {} $ |$0 $ {} (:font-family tokens/font-mono)
          :examples $ []
          :schema $ quote String
        'font-code! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle font-code!
            {} $ |$0 $ {}
              :font-family $ str tokens/font-mono "| !important"
          :examples $ []
          :schema $ quote String
        'font-fancy $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle font-fancy
            {} $ |$0 $ {} (:font-family tokens/font-display)
          :examples $ []
          :schema $ quote String
        'font-fancy! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle font-fancy!
            {} $ |& $ {}
              :font-family $ str tokens/font-display "| !important"
          :examples $ []
          :schema $ quote String
        'font-normal $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle font-normal
            {} $ |& $ {} (:font-family tokens/font-sans)
          :examples $ []
          :schema $ quote String
        'font-normal! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle font-normal!
            {} $ |& $ {}
              :font-family $ str tokens/font-sans "| !important"
          :examples $ []
          :schema $ quote String
        'fullscreen $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle fullscreen
            {} $ |$0 $ {} (:position |absolute) (:left 0) (:top 0) (:width |100%) (:height |100%) (:overflow :auto)
          :examples $ []
          :schema $ quote String
        'gap16 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle gap16
            {} $ |& $ {} (:gap tokens/space-4)
          :examples $ []
          :schema $ quote String
        'gap8 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle gap8
            {} $ |& $ {} (:gap tokens/space-2)
          :examples $ []
          :schema $ quote String
        'global $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle global
            {} $ |$0 ui/global
          :examples $ []
          :schema $ quote String
        'hsl $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn hsl (h s l a)
            match a
              (:some alpha)
                str "|hsl(" h |, s |%, l |%, alpha "|)"
              (:none) (str "|hsl(" h |, s |%, l "|%)")
          :examples $ []
          :schema $ quote $ Fn Number Number Number (Option Number) (-> String)
        'input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle input
            {} (|$0 ui/input)
              |$0::placeholder $ {} $ :color tokens/color-text-muted
              "|$0:hover:not(:disabled):not(:focus)" $ {} $ :border-color tokens/color-border-hover
              |$0:focus $ {} (:border-color tokens/color-primary) (:box-shadow tokens/focus-ring)
              |$0:disabled $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:background-color tokens/color-surface-muted)
          :examples $ []
          :schema $ quote String
        'link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle link
            {} (|$0 ui/link)
              |$0:hover $ {} $ :color tokens/color-primary-hover
              |$0:active $ {} $ :color tokens/color-primary-active
              |$0:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring) (:border-radius tokens/radius-sm)
          :examples $ []
          :schema $ quote String
        'link-slight $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle link-slight
            {}
              |$0 $ ui/merge-styles ui/link $ {} (:text-decoration :none)
              |$0:hover $ {} (:color tokens/color-primary-hover) (:text-decoration :underline)
              |$0:active $ {} $ :color tokens/color-primary-active
              |$0:focus-visible $ {} (:outline :none) (:box-shadow tokens/focus-ring) (:border-radius tokens/radius-sm)
          :examples $ []
          :schema $ quote String
        'preset $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle preset
            {}
              |body $ {} (:margin 0) (:overscroll-behavior-x :none) (:overscroll-behavior-y :none)
              "|body *" $ {} $ :box-sizing :border-box
              |::-webkit-scrollbar $ {} (:width tokens/space-1) (:height tokens/space-1)
              |::-webkit-scrollbar-track $ {} $ :background-color tokens/color-surface
              |::-webkit-scrollbar-thumb $ {} (:background-color tokens/color-border-strong) (:border-radius tokens/radius-full)
              |::-webkit-scrollbar-corner $ {} $ :background-color :transparent
              |::-webkit-resizer $ {} $ :background-color :transparent
          :examples $ []
          :schema $ quote String
        'reel $ %{} 'CodeEntry
          :doc "|Horizontally scrollable row with proximity scroll snapping for cards and previews."
          :code $ quote $ defstyle reel
            {}
              |& $ {} (:display :flex) (:overflow-x :auto) (:overscroll-behavior-inline :contain) (:scroll-snap-type "|x proximity") (:min-width 0)
              "|& > *" $ {} (:flex "|0 0 auto") (:scroll-snap-align :start)
          :examples $ []
          :schema $ quote String
        'responsive-grid $ %{} 'CodeEntry
          :doc "|Auto-fit grid with a 240px preferred column width and safe narrow-screen fallback."
          :code $ quote $ defstyle responsive-grid
            {} $ |& $ {} (:display :grid) (:grid-template-columns "|repeat(auto-fit, minmax(min(100%, 240px), 1fr))") (:align-items :stretch) (:min-width 0)
          :examples $ []
          :schema $ quote String
        'row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle row
            {} $ |$0 ui/row
          :examples $ []
          :schema $ quote String
        'row-center $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle row-center
            {} $ |$0 ui/row-center
          :examples $ []
          :schema $ quote String
        'row-dispersive $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle row-dispersive
            {} $ |$0 ui/row-dispersive
          :examples $ []
          :schema $ quote String
        'row-evenly $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle row-evenly
            {} $ |$0 ui/row-evenly
          :examples $ []
          :schema $ quote String
        'row-middle $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle row-middle
            {} $ |$0 ui/row-middle
          :examples $ []
          :schema $ quote String
        'row-parted $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle row-parted
            {} $ |$0 ui/row-parted
          :examples $ []
          :schema $ quote String
        'select $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle select
            {}
              |$0 $ ui/merge-styles ui/select $ {} (:appearance |none) (:background-repeat |no-repeat) (:background-position "|right 10px center") (:transition tokens/transition-colors)
                :padding-right $ str "|calc(" tokens/control-md-padding "| + 16px)"
                :background-image "|url(\"data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 12 12'%3E%3Cpath d='M3 4.5l3 3 3-3' fill='none' stroke='%238a93a6' stroke-width='1.5' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E\")"
              "|$0:hover:not(:disabled):not(:focus)" $ {} $ :border-color tokens/color-border-hover
              |$0:focus $ {} (:border-color tokens/color-primary) (:box-shadow tokens/focus-ring)
              |$0:disabled $ {} (:cursor |not-allowed) (:color tokens/color-text-disabled) (:background-color tokens/color-surface-muted)
          :examples $ []
          :schema $ quote String
        'split-layout $ %{} 'CodeEntry
          :doc "|Wrapping two-edge layout for headers, toolbars, and action rows."
          :code $ quote $ defstyle split-layout
            {} $ |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :center) (:justify-content :space-between) (:min-width 0)
          :examples $ []
          :schema $ quote String
        'stack $ %{} 'CodeEntry
          :doc "|Vertical layout primitive. Compose with gap8 or gap16 to control spacing."
          :code $ quote $ defstyle stack
            {} $ |& $ {} (:display :flex) (:flex-direction :column) (:min-width 0)
          :examples $ []
          :schema $ quote String
        'tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle tag
            {} $ :& ui/tag
          :examples $ []
          :schema $ quote String
        'tag-outline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle tag-outline
            {} $ :& ui/tag-outline
          :examples $ []
          :schema $ quote String
        'tag-stroke $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle tag-stroke
            {} $ :& ui/tag-stroke
          :examples $ []
          :schema $ quote String
        'text-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle text-label
            {} $ |$0 ui/text-label
          :examples $ []
          :schema $ quote String
        'textarea $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle textarea
            {} (|$0 ui/textarea)
              |$0::placeholder $ {} $ :color tokens/color-text-muted
              "|$0:hover:not(:disabled):not(:focus)" $ {} $ :border-color tokens/color-border-hover
              |$0:focus $ {} (:border-color tokens/color-primary) (:box-shadow tokens/focus-ring)
              |$0:disabled $ {} (:cursor :not-allowed) (:color tokens/color-text-disabled) (:background-color tokens/color-surface-muted)
          :examples $ []
          :schema $ quote String
        'with-sidebar $ %{} 'CodeEntry
          :doc "|Responsive two-region layout. The first child is the sidebar and the last child is the main content."
          :code $ quote $ defstyle with-sidebar
            {}
              |& $ {} (:display :flex) (:flex-wrap :wrap) (:align-items :flex-start) (:min-width 0)
              "|& > :first-child" $ {} $ :flex "|1 1 220px"
              "|& > :last-child" $ {} (:flex "|999 1 480px") (:min-width "|min(100%, 480px)")
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.css
          :require (respo-ui.core :as ui) (respo-ui.tokens :as tokens)
            respo.css :refer $ defstyle
            respo.util.format :refer $ hsl
    'respo-ui.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store
            .assoc schema/store :router $ initial-router
          :examples $ []
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ shared/console-log! $ str |Dispatch: op
            let
                prev @*store
                next $ updater prev op
              reset! *store next
              when
                not= (:router next) (:router prev)
                render-router!
              render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'get-mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-mount-target ()
            .unwrap $ respo-browser/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'initial-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn initial-router ()
            let
                location $ browser/location-snapshot
              parse-address-typed
                slice (location :hash) 1
                , router/dict
          :examples $ []
          :schema $ quote $ Fn (-> respo-router.schema/ParsedRouter) (:features :js-ffi)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            println "|Running mode:" $ if config/dev? |dev |release
            render-router!
            listen-typed! router/dict
              fn (route)
                dispatch! $ schema/Op :router/route route
              , router/mode
            render-app!
            println "|App started!"
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            let
                hud-str! $ js-cast hud! $ Fn String String (-> Unit) (:features :js-ffi)
                hud-val! $ js-cast hud! $ Fn String JsValue (-> Unit) (:features :js-ffi)
              if (js-nullish? build-errors)
                do (clear-cache!) (render-app!) (hud-str! |ok~ |Ok) (println "|Code updated!")
                hud-val! |error $ js-value:from build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! (get-mount-target) (comp-container @*store) dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-router! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-router! ()
            let
                store @*store
              render-url-typed! store.:router router/dict router/mode
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.main
          :require
            respo.core :refer $ render! clear-cache!
            respo-ui.comp.container :refer $ comp-container
            respo-ui.router :as router
            respo-ui.schema :as schema
            respo-ui.config :as config
            respo-router.parser :refer $ parse-address-typed
            respo-router.core :refer $ render-url-typed!
            respo-router.listener :refer $ listen-typed!
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            js-ffi.browser :as browser
            js-ffi.shared :as shared
            respo-ui.updater :refer $ updater
            respo.ffi.browser :as respo-browser
    'respo-ui.router $ %{} 'FileEntry
      :defs $ {}
        'dict $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dict
            []
              respo-router.schema/RouteRule :name :index :pattern $ [] |index.html
              respo-router.schema/RouteRule :name :dev :pattern $ [] |dev.html
              respo-router.schema/RouteRule :name :fonts :pattern $ [] |fonts.html
              respo-router.schema/RouteRule :name :design :pattern $ [] |design.html
              respo-router.schema/RouteRule :name :widgets :pattern $ [] |widgets.html
              respo-router.schema/RouteRule :name :layouts :pattern $ [] |layouts.html
              respo-router.schema/RouteRule :name :components :pattern $ [] |components.html
              respo-router.schema/RouteRule :name :component :pattern $ [] |component :name
              respo-router.schema/RouteRule :name :utils :pattern $ [] |utils.html
          :examples $ []
          :schema $ quote $ List respo-router.schema/RouteRule
        'mode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mode :hash
          :examples $ []
          :schema $ quote Tag
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.router
    'respo-ui.schema $ %{} 'FileEntry
      :defs $ {}
        'AttributeItem $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct AttributeItem
            :label $ Option String
            :value $ Option respo-ui.schema/Content
            :span $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'AttributesOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-attributes. Item keeps the collection item type visible to callers."
          :code $ quote $ defstruct AttributesOptions
            :items $ List respo-ui.schema/AttributeItem
            :title $ Option String
            :item-width $ Option Number
            :item-height $ Option Number
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
            :css-item $ Option String
            :css-label $ Option String
            :css-value $ Option String
            :css-title $ Option String
          :examples $ [] $ quote
            AttributesOptions :items $ []
          :schema $ quote StructDef
        'AvatarOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-avatar image metadata, size, class name, and style."
          :code $ quote $ defstruct AvatarOptions
            :src $ Option String
            :alt $ Option String
            :title $ Option String
            :size $ Option Tag
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            AvatarOptions :title (Some "|Chen Yong") :size $ Some :large
          :schema $ quote StructDef
        'BadgeOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct BadgeOptions
            :kind $ Option Tag
            :dot? $ Option Bool
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            BadgeOptions :dot? $ Some true
          :schema $ quote StructDef
        'BreadcrumbItem $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct BreadcrumbItem (:label String)
            :href $ Option String
          :examples $ [] $ quote
            BreadcrumbItem :label |Home :href $ Some |#/
          :schema $ quote StructDef
        'BreadcrumbOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct BreadcrumbOptions
            :separator $ Option String
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ []
          :schema $ quote StructDef
        'ButtonOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-button: kind, native type, disabled state, click handler, class name, and style."
          :code $ quote $ defstruct ButtonOptions
            :kind $ Option Tag
            :type $ Option String
            :disabled $ Option Bool
            :on-click $ Option respo.schema/EventHandler
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            ButtonOptions :kind $ Some :primary
          :schema $ quote StructDef
        'CardOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-card with a string title and generic footer content."
          :code $ quote $ defstruct CardOptions
            :title $ Option String
            :footer $ Option respo-ui.schema/ContentNode
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            CardOptions :title $ Some |Summary
          :schema $ quote StructDef
        'CollapseOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CollapseOptions
            :open? $ Option Bool
            :name $ Option String
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            CollapseOptions :name $ Some |faq
          :schema $ quote StructDef
        'Content $ %{} 'CodeEntry
          :doc "|Component content: String, Number, Tag and Bool render as text; Element and Component pass through unchanged. Use an empty string for no body."
          :code $ quote $ defunion Content String Number Tag Bool respo.schema/Element respo.schema/Component
          :examples $ []
          :schema $ quote UnionDef
        'ContentNode $ %{} 'CodeEntry
          :doc "|An unwrapped Respo Element or Component, returned by render-content and accepted by optional UI node slots. Use Option :none for absence."
          :code $ quote $ defunion ContentNode respo.schema/Element respo.schema/Component
          :examples $ []
          :schema $ quote UnionDef
          :tests $ [] $ %{} 'TestEntry (:name |preserves-element-component-and-absence)
            :code $ quote $ let
                element $ respo.core/<> "|union element slot"
                component $ respo.comp.space/comp-space 1 1
                empty-options $ EmptyOptions :icon (Some element) :action $ Some component
                card $ CardOptions :footer $ Some component
              match
                .unwrap $ :icon empty-options
                (Element node)
                  assert= true $ identical? element node
                (Component node) (raise "|Unexpected UI slot node kind")
              match
                .unwrap $ :action empty-options
                (Element node) (raise "|Unexpected UI slot node kind")
                (Component node)
                  assert= true $ identical? component node
              match
                .unwrap $ :footer card
                (Element node) (raise "|Unexpected UI slot node kind")
                (Component node)
                  assert= true $ identical? component node
              assert= true $ .none? $ :footer (CardOptions)
              match (respo-ui.comp/render-content component)
                (Component actual)
                  assert |component-identity $ identical? component actual
                (Element actual) (assert |component-kind false)
            :tags $ #{} :js-only :unit
        'DemoStateNode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DemoStateNode String Bool (Map respo.schema/CoordKey DemoStateNode)
          :examples $ []
          :schema $ quote UnionDef
        'DividerOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-divider, including vertical orientation."
          :code $ quote $ defstruct DividerOptions
            :vertical? $ Option Bool
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            DividerOptions :vertical? $ Some true
          :schema $ quote StructDef
        'EmptyOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-empty with generic icon and action slots."
          :code $ quote $ defstruct EmptyOptions
            :icon $ Option respo-ui.schema/ContentNode
            :description $ Option String
            :action $ Option respo-ui.schema/ContentNode
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            EmptyOptions :description $ Some "|Try another search term."
          :schema $ quote StructDef
        'FieldOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FieldOptions
            :for $ Option String
            :description $ Option String
            :error $ Option String
            :required? $ Option Bool
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            FieldOptions :error $ Some "|Required field"
          :schema $ quote StructDef
        'InlineStyleValue $ %{} 'CodeEntry
          :doc "|Inline CSS values: scalar StyleValue or Option StyleValue; none omits a property. Existing exported static StyleValue maps stay scalar."
          :code $ quote $ defunion InlineStyleValue respo-ui.schema/StyleValue (Option respo-ui.schema/StyleValue)
          :examples $ []
          :schema $ quote UnionDef
          :tests $ [] $ %{} 'TestEntry (:name |inline-styles-preserve-optional-properties)
            :code $ quote $ let
                styles $ assert-type
                  {} (:opacity 0.5) (:color |red) (:border-color None)
                    :outline-color $ Some :blue
                  Map Tag InlineStyleValue
                node $ respo-ui.comp/comp-button |Save $ Some
                  ButtonOptions :style $ Some styles
                html $ respo.render.html/make-string node
              assert= true $ includes? html |opacity:0.5;
              assert= true $ includes? html |color:red;
              assert= true $ includes? html |outline-color:blue;
              assert= false $ includes? html |border-color:
              , &unit
            :tags $ #{} :js-only
        'InputOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-input and comp-textarea. :on-change receives the current text and d!; :on-input receives the RespoEvent and d! for the same Op."
          :code $ quote $ defstruct InputOptions
            [] $ quote Op
            :id $ Option String
            :type $ Option String
            :placeholder $ Option String
            :disabled $ Option Bool
            :on-input $ Option $ Fn respo.schema/RespoEvent
              Fn Op $ -> Unit
              -> Unit
            :on-change $ :: 'Option $ :: 'Fn
              {}
                :args $ [] 'String $ :: 'Fn
                  {}
                    :args $ [] $ quote Op
                    :return 'Unit
                :return 'Unit
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :doc "|Dispatch Op of the demo app, bound to the :dispatch-op type slot."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) DemoStateNode
            :router/nav String
            :router/route respo-router.schema/ParsedRouter
          :examples $ []
          :schema $ quote EnumDef
        'PageRoute $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum PageRoute (:index) (:widgets) (:layouts) (:fonts) (:design) (:components) (:component String) (:utils) (:not-found String)
          :examples $ []
          :schema $ quote EnumDef
        'PaginationOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct PaginationOptions
            [] $ quote Op
            :siblings $ Option Number
            :on-change $ :: 'Option $ :: 'Fn
              {}
                :args $ [] 'Number $ :: 'Fn
                  {}
                    :args $ [] $ quote Op
                    :return 'Unit
                :return 'Unit
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            PaginationOptions :siblings $ Some 2
          :schema $ quote StructDef
        'PresentationOptions $ %{} 'CodeEntry
          :doc "|Shared typed class-name and style options for presentation-only components."
          :code $ quote $ defstruct PresentationOptions
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            PresentationOptions :class-name $ Some |status
          :schema $ quote StructDef
        'RadioGroupOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RadioGroupOptions
            [] $ quote Op
            :name $ Option String
            :label $ Option String
            :vertical? $ Option Bool
            :disabled $ Option Bool
            :on-change $ :: 'Option $ :: 'Fn
              {}
                :args $ [] 'String $ :: 'Fn
                  {}
                    :args $ [] $ quote Op
                    :return 'Unit
                :return 'Unit
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            RadioGroupOptions :name $ Some |language
          :schema $ quote StructDef
        'SelectOption $ %{} 'CodeEntry
          :doc "|A typed native select item with string value and label plus optional disabled state."
          :code $ quote $ defstruct SelectOption (:value String) (:label String)
            :disabled $ Option Bool
          :examples $ [] $ quote (SelectOption :value |calcit :label |Calcit)
          :schema $ quote StructDef
        'SelectOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-select. The Op generic preserves the operation accepted by the dispatcher passed to on-change."
          :code $ quote $ defstruct SelectOptions
            [] $ quote Op
            :id $ Option String
            :disabled $ Option Bool
            :on-change $ :: 'Option $ :: 'Fn
              {}
                :args $ [] 'String $ :: 'Fn
                  {}
                    :args $ [] $ quote Op
                    :return 'Unit
                :return 'Unit
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            SelectOptions :disabled $ Some false
          :schema $ quote StructDef
        'SkeletonOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-skeleton: label, kind, dimensions, class name, and style."
          :code $ quote $ defstruct SkeletonOptions
            :label $ Option String
            :kind $ Option Tag
            :width $ Option String
            :height $ Option String
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            SkeletonOptions :kind (Some :text) :width $ Some |60%
          :schema $ quote StructDef
        'SpinnerOptions $ %{} 'CodeEntry
          :doc "|Typed options for comp-spinner, including its accessible label."
          :code $ quote $ defstruct SpinnerOptions
            :label $ Option String
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            SpinnerOptions :label $ Some "|Loading results"
          :schema $ quote StructDef
        'StepItem $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct StepItem (:title String)
            :description $ Option String
          :examples $ [] $ quote
            StepItem :title |Profile :description $ Some "|Tell us about you"
          :schema $ quote StructDef
        'StepsOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct StepsOptions
            :vertical? $ Option Bool
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry
          :doc "|Typed application store shape for the documentation site."
          :code $ quote $ defstruct Store (:router respo-router.schema/ParsedRouter)
            :states $ Map Tag respo-ui.schema/DemoStateNode
          :examples $ []
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |nominal-store-metadata)
            :code $ quote $ do (assert-type Store StructDef) (assert-type store Store)
              assert= :struct-def $ struct-definition-kind Store
              assert=
                Store :router (respo-router.parser/parse-address-typed |/ dict) :states $ {}
                , store
            :tags $ #{} :regression :unit
        'StyleValue $ %{} 'CodeEntry
          :doc "|Scalar CSS values used by exported static UI styles: String, Number or Tag. This does not describe optional or open caller-provided style maps."
          :code $ quote $ defunion StyleValue String Number Tag
          :examples $ []
          :schema $ quote UnionDef
        'SwitchOptions $ %{} 'CodeEntry
          :doc "|Typed options shared by comp-switch and comp-checkbox. The Op generic preserves the dispatched operation type."
          :code $ quote $ defstruct SwitchOptions
            [] $ quote Op
            :label $ Option String
            :disabled $ Option Bool
            :on-change $ :: 'Option $ :: 'Fn
              {}
                :args $ [] 'Bool $ :: 'Fn
                  {}
                    :args $ [] $ quote Op
                    :return 'Unit
                :return 'Unit
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            SwitchOptions :label $ Some "|Compact mode"
          :schema $ quote StructDef
        'TabRoute $ %{} 'CodeEntry
          :doc "|Normalized typed tab route carrying a generic value and string display label."
          :code $ quote $ defenum TabRoute
            [] $ quote Value
            :tab Value String
          :examples $ [] $ quote (TabRoute :tab :book |Book)
          :schema $ quote EnumDef
        'TabsOptions $ %{} 'CodeEntry
          :doc "|Typed visual and selection options for comp-tabs with a generic selected value."
          :code $ quote $ defstruct TabsOptions
            [] $ quote Value
            :selected $ :: 'Option $ quote Value
            :vertical? $ Option Bool
            :width $ Option Number
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
            :tab-class-name $ Option String
            :tab-style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
            :selected-tab-style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            TabsOptions :selected $ Some :book
          :schema $ quote StructDef
        'TooltipOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct TooltipOptions
            :placement $ Option Tag
            :class-name $ Option String
            :style $ Option $ Map Tag respo-ui.schema/InlineStyleValue
          :examples $ [] $ quote
            TooltipOptions :placement $ Some :bottom
          :schema $ quote StructDef
        'field-or $ %{} 'CodeEntry
          :doc "|Read an optional field from optional options, falling back to `default` when either the options or the field is none: `field-or options :disabled false`."
          :code $ quote $ defmacro field-or (value field default)
            let
                option-value $ gensym |option-value
                field-value $ gensym |field-value
              quasiquote $ match ~value
                (:some ~option-value)
                  match (~field ~option-value)
                    (:some ~field-value) ~field-value
                    (:none) ~default
                (:none) ~default
          :examples $ [] $ quote
            field-or (opts ButtonOptions :kind :primary) :disabled false
          :schema $ quote $ Macro Syntax Syntax Syntax
            -> $ Expr Dynamic
        'option-field $ %{} 'CodeEntry
          :doc "|Read an optional field from optional options and keep it as an Option, for `match` or `.some?` checks."
          :code $ quote $ defmacro option-field (value field)
            let
                option-value $ gensym |option-value
              quasiquote $ match ~value
                (:some ~option-value) (~field ~option-value)
                (:none) (calcit.core/Option :none)
          :examples $ [] $ quote
            option-field (opts ButtonOptions :kind :primary) :kind
          :schema $ quote $ Macro Syntax Syntax
            -> $ Expr Dynamic
        'opts $ %{} 'CodeEntry
          :doc "|Shorthand for typed component options: `opts ButtonOptions :kind :primary :on-click f` expands to `Option :some $ ButtonOptions :kind (Option :some :primary) :on-click (Option :some f)`. Fields you leave out stay `Option :none`."
          :code $ quote $ defmacro opts (struct-name & pairs)
            if
              even? $ .len pairs
              let
                  fields $ map-indexed pairs $ fn (idx node)
                    if (even? idx) node $ [] 'calcit.core/Option :some node
                quasiquote $ calcit.core/Option :some $ ~struct-name ~@fields
              raise "|opts expects field and value pairs"
          :examples $ [] $ quote (opts ButtonOptions :kind :primary :type |submit)
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr Dynamic
          :tests $ [] $ %{} 'TestEntry (:name |reads-shorthand-options)
            :code $ quote $ let
                options $ respo-ui.schema/opts PresentationOptions :class-name |status
              assert= |status $ field-or options :class-name |
              assert= |none $ field-or (respo-ui.schema/opts PresentationOptions) :class-name |none
              assert= (calcit.core/Option :some |status) (option-field options :class-name)
              assert= true $ .none? $ option-field (respo-ui.schema/opts PresentationOptions) :style
        'route-from-parsed $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn route-from-parsed (router)
            match
              first $ :path router
              (:none) (PageRoute :index)
              (:some step)
                match step
                  (:unmatched path)
                    PageRoute :not-found $ .join-string path |/
                  (:matched entry)
                    match (:name entry)
                      :index $ PageRoute :index
                      :widgets $ PageRoute :widgets
                      :layouts $ PageRoute :layouts
                      :fonts $ PageRoute :fonts
                      :design $ PageRoute :design
                      :components $ PageRoute :components
                      :component $ PageRoute :component $ .unwrap
                        first $ :params entry
                      :utils $ PageRoute :utils
                      _ $ PageRoute :index
          :examples $ []
          :schema $ quote $ Fn respo-router.schema/ParsedRouter (-> PageRoute)
          :tests $ [] $ %{} 'TestEntry (:name |agrees-with-legacy)
            :code $ quote $ do
              &doseq
                address $ [] |/index.html |/dev.html |/widgets.html |/layouts.html |/fonts.html |/design.html |/components.html |/utils.html |/component/button |/missing "|/missing/中文😀"
                assert=
                  route-from-router $ parse-address address dict
                  route-from-parsed $ respo-router.parser/parse-address-typed address dict
            :tags $ #{} :regression :router
        'route-from-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn route-from-router (router)
            match
              first $ :path router
              (:none) (PageRoute :index)
              (:some step)
                match step
                  (:unmatched path)
                    PageRoute :not-found $ .join-string path |/
                  (:matched entry)
                    match (:name entry)
                      :index $ PageRoute :index
                      :widgets $ PageRoute :widgets
                      :layouts $ PageRoute :layouts
                      :fonts $ PageRoute :fonts
                      :design $ PageRoute :design
                      :components $ PageRoute :components
                      :component $ PageRoute :component $ .unwrap
                        first $ :params entry
                      :utils $ PageRoute :utils
                      _ $ PageRoute :index
          :examples $ []
          :schema $ quote $ Fn respo-router.schema/Router (-> PageRoute)
          :tests $ []
            %{} 'TestEntry (:name |empty-path)
              :code $ quote $ assert= (PageRoute :index) (route-from-router respo-router.schema/router)
              :tags $ #{} :boundary :router
            %{} 'TestEntry (:name |all-published-page-routes)
              :code $ quote $ do
                assert= (PageRoute :index)
                  route-from-router $ parse-address |/index.html dict
                assert= (PageRoute :index)
                  route-from-router $ parse-address |/dev.html dict
                assert= (PageRoute :widgets)
                  route-from-router $ parse-address |/widgets.html dict
                assert= (PageRoute :layouts)
                  route-from-router $ parse-address |/layouts.html dict
                assert= (PageRoute :fonts)
                  route-from-router $ parse-address |/fonts.html dict
                assert= (PageRoute :design)
                  route-from-router $ parse-address |/design.html dict
                assert= (PageRoute :components)
                  route-from-router $ parse-address |/components.html dict
                assert= (PageRoute :utils)
                  route-from-router $ parse-address |/utils.html dict
              :tags $ #{} :regression :router
            %{} 'TestEntry (:name |published-router-unicode-404)
              :code $ quote $ assert= (PageRoute :not-found "|missing/中文😀")
                route-from-router $ parse-address "|/missing/中文😀" dict
              :tags $ #{} :boundary :router
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :router (respo-router.parser/parse-address-typed |/ dict) :states $ {}
          :examples $ []
          :schema $ quote Store
        'struct-definition-kind $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn struct-definition-kind (definition) :struct-def
          :examples $ []
          :schema $ quote $ Fn StructDef (-> Tag)
        'with-class-name $ %{} 'CodeEntry
          :doc "|Append the caller's optional :class-name to a component's own classes; without one the classes stay as they are."
          :code $ quote $ defn with-class-name (base class-name)
            match class-name
              (:some extra) (str-spaced base extra)
              (:none) base
          :examples $ []
          :schema $ quote $ Fn String (Option String) (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.schema
          :require
            respo-ui.router :refer $ dict
            respo-router.parser :refer $ parse-address
    'respo-ui.tokens $ %{} 'FileEntry
      :defs $ {}
        'DesignToken $ %{} 'CodeEntry
          :doc "|One design token: its group, CSS variable name without the --rui- prefix, default value and usage note."
          :code $ quote $ defstruct DesignToken (:group String) (:name String) (:value String) (:note String)
          :examples $ []
          :schema $ quote StructDef
        'amber-200 $ %{} 'CodeEntry (:doc "|Default: hsl(42 80% 76%)")
          :code $ quote $ def amber-200 "|var(--rui-amber-200)"
          :examples $ []
          :schema $ quote String
        'amber-50 $ %{} 'CodeEntry (:doc "|Default: hsl(45 95% 94%)")
          :code $ quote $ def amber-50 "|var(--rui-amber-50)"
          :examples $ []
          :schema $ quote String
        'amber-500 $ %{} 'CodeEntry (:doc "|Default: hsl(38 92% 50%)")
          :code $ quote $ def amber-500 "|var(--rui-amber-500)"
          :examples $ []
          :schema $ quote String
        'amber-700 $ %{} 'CodeEntry (:doc "|Default: hsl(32 85% 28%)")
          :code $ quote $ def amber-700 "|var(--rui-amber-700)"
          :examples $ []
          :schema $ quote String
        'blue-100 $ %{} 'CodeEntry (:doc "|Default: hsl(220 85% 93%)")
          :code $ quote $ def blue-100 "|var(--rui-blue-100)"
          :examples $ []
          :schema $ quote String
        'blue-200 $ %{} 'CodeEntry (:doc "|Default: hsl(220 80% 85%)")
          :code $ quote $ def blue-200 "|var(--rui-blue-200)"
          :examples $ []
          :schema $ quote String
        'blue-300 $ %{} 'CodeEntry (:doc "|Default: hsl(220 80% 74%)")
          :code $ quote $ def blue-300 "|var(--rui-blue-300)"
          :examples $ []
          :schema $ quote String
        'blue-50 $ %{} 'CodeEntry (:doc "|Default: hsl(220 90% 97%)")
          :code $ quote $ def blue-50 "|var(--rui-blue-50)"
          :examples $ []
          :schema $ quote String
        'blue-500 $ %{} 'CodeEntry (:doc "|Default: hsl(220 78% 54%)")
          :code $ quote $ def blue-500 "|var(--rui-blue-500)"
          :examples $ []
          :schema $ quote String
        'blue-600 $ %{} 'CodeEntry (:doc "|Default: hsl(220 72% 48%)")
          :code $ quote $ def blue-600 "|var(--rui-blue-600)"
          :examples $ []
          :schema $ quote String
        'blue-700 $ %{} 'CodeEntry (:doc "|Default: hsl(220 70% 40%)")
          :code $ quote $ def blue-700 "|var(--rui-blue-700)"
          :examples $ []
          :schema $ quote String
        'color-bg $ %{} 'CodeEntry (:doc "|Page background. Default: var(--rui-gray-50)")
          :code $ quote $ def color-bg "|var(--rui-color-bg)"
          :examples $ []
          :schema $ quote String
        'color-border $ %{} 'CodeEntry
          :doc "|Dividers and card borders. Default: var(--rui-gray-200)"
          :code $ quote $ def color-border "|var(--rui-color-border)"
          :examples $ []
          :schema $ quote String
        'color-border-hover $ %{} 'CodeEntry
          :doc "|Hovered control borders. Default: var(--rui-gray-400)"
          :code $ quote $ def color-border-hover "|var(--rui-color-border-hover)"
          :examples $ []
          :schema $ quote String
        'color-border-strong $ %{} 'CodeEntry (:doc "|Control borders. Default: var(--rui-gray-300)")
          :code $ quote $ def color-border-strong "|var(--rui-color-border-strong)"
          :examples $ []
          :schema $ quote String
        'color-danger $ %{} 'CodeEntry (:doc "|Solid danger fill. Default: var(--rui-red-500)")
          :code $ quote $ def color-danger "|var(--rui-color-danger)"
          :examples $ []
          :schema $ quote String
        'color-danger-border $ %{} 'CodeEntry (:doc "|Soft danger border. Default: var(--rui-red-200)")
          :code $ quote $ def color-danger-border "|var(--rui-color-danger-border)"
          :examples $ []
          :schema $ quote String
        'color-danger-soft $ %{} 'CodeEntry
          :doc "|Soft danger background. Default: var(--rui-red-50)"
          :code $ quote $ def color-danger-soft "|var(--rui-color-danger-soft)"
          :examples $ []
          :schema $ quote String
        'color-danger-text $ %{} 'CodeEntry
          :doc "|Danger text on soft background. Default: var(--rui-red-700)"
          :code $ quote $ def color-danger-text "|var(--rui-color-danger-text)"
          :examples $ []
          :schema $ quote String
        'color-focus $ %{} 'CodeEntry
          :doc "|Focus ring color. Default: hsl(220 78% 56% / 0.28)"
          :code $ quote $ def color-focus "|var(--rui-color-focus)"
          :examples $ []
          :schema $ quote String
        'color-info $ %{} 'CodeEntry (:doc "|Solid info fill. Default: var(--rui-blue-500)")
          :code $ quote $ def color-info "|var(--rui-color-info)"
          :examples $ []
          :schema $ quote String
        'color-info-border $ %{} 'CodeEntry (:doc "|Soft info border. Default: var(--rui-blue-200)")
          :code $ quote $ def color-info-border "|var(--rui-color-info-border)"
          :examples $ []
          :schema $ quote String
        'color-info-soft $ %{} 'CodeEntry
          :doc "|Soft info background. Default: var(--rui-blue-50)"
          :code $ quote $ def color-info-soft "|var(--rui-color-info-soft)"
          :examples $ []
          :schema $ quote String
        'color-info-text $ %{} 'CodeEntry
          :doc "|Info text on soft background. Default: var(--rui-blue-700)"
          :code $ quote $ def color-info-text "|var(--rui-color-info-text)"
          :examples $ []
          :schema $ quote String
        'color-overlay $ %{} 'CodeEntry
          :doc "|Backdrop behind dialogs. Default: hsl(220 25% 14% / 0.45)"
          :code $ quote $ def color-overlay "|var(--rui-color-overlay)"
          :examples $ []
          :schema $ quote String
        'color-primary $ %{} 'CodeEntry
          :doc "|Primary actions, selection, links. Default: var(--rui-blue-500)"
          :code $ quote $ def color-primary "|var(--rui-color-primary)"
          :examples $ []
          :schema $ quote String
        'color-primary-active $ %{} 'CodeEntry
          :doc "|Pressed primary fills, link text. Default: var(--rui-blue-700)"
          :code $ quote $ def color-primary-active "|var(--rui-color-primary-active)"
          :examples $ []
          :schema $ quote String
        'color-primary-border $ %{} 'CodeEntry
          :doc "|Borders of soft primary surfaces. Default: var(--rui-blue-200)"
          :code $ quote $ def color-primary-border "|var(--rui-color-primary-border)"
          :examples $ []
          :schema $ quote String
        'color-primary-hover $ %{} 'CodeEntry
          :doc "|Hover on primary fills. Default: var(--rui-blue-600)"
          :code $ quote $ def color-primary-hover "|var(--rui-color-primary-hover)"
          :examples $ []
          :schema $ quote String
        'color-primary-soft $ %{} 'CodeEntry
          :doc "|Selected rows, soft fills. Default: var(--rui-blue-50)"
          :code $ quote $ def color-primary-soft "|var(--rui-color-primary-soft)"
          :examples $ []
          :schema $ quote String
        'color-success $ %{} 'CodeEntry
          :doc "|Solid success fill. Default: var(--rui-green-500)"
          :code $ quote $ def color-success "|var(--rui-color-success)"
          :examples $ []
          :schema $ quote String
        'color-success-border $ %{} 'CodeEntry
          :doc "|Soft success border. Default: var(--rui-green-200)"
          :code $ quote $ def color-success-border "|var(--rui-color-success-border)"
          :examples $ []
          :schema $ quote String
        'color-success-soft $ %{} 'CodeEntry
          :doc "|Soft success background. Default: var(--rui-green-50)"
          :code $ quote $ def color-success-soft "|var(--rui-color-success-soft)"
          :examples $ []
          :schema $ quote String
        'color-success-text $ %{} 'CodeEntry
          :doc "|Success text on soft background. Default: var(--rui-green-700)"
          :code $ quote $ def color-success-text "|var(--rui-color-success-text)"
          :examples $ []
          :schema $ quote String
        'color-surface $ %{} 'CodeEntry
          :doc "|Controls, cards, popovers. Default: var(--rui-gray-0)"
          :code $ quote $ def color-surface "|var(--rui-color-surface)"
          :examples $ []
          :schema $ quote String
        'color-surface-muted $ %{} 'CodeEntry
          :doc "|Code blocks, skeletons, tracks. Default: var(--rui-gray-100)"
          :code $ quote $ def color-surface-muted "|var(--rui-color-surface-muted)"
          :examples $ []
          :schema $ quote String
        'color-surface-subtle $ %{} 'CodeEntry
          :doc "|Hover fills and table stripes. Default: var(--rui-gray-50)"
          :code $ quote $ def color-surface-subtle "|var(--rui-color-surface-subtle)"
          :examples $ []
          :schema $ quote String
        'color-text $ %{} 'CodeEntry
          :doc "|Body text and headings. Default: var(--rui-gray-900)"
          :code $ quote $ def color-text "|var(--rui-color-text)"
          :examples $ []
          :schema $ quote String
        'color-text-disabled $ %{} 'CodeEntry (:doc "|Disabled controls. Default: var(--rui-gray-400)")
          :code $ quote $ def color-text-disabled "|var(--rui-color-text-disabled)"
          :examples $ []
          :schema $ quote String
        'color-text-inverse $ %{} 'CodeEntry (:doc "|Text on solid fills. Default: var(--rui-gray-0)")
          :code $ quote $ def color-text-inverse "|var(--rui-color-text-inverse)"
          :examples $ []
          :schema $ quote String
        'color-text-muted $ %{} 'CodeEntry
          :doc "|Hints, placeholders, separators. Default: var(--rui-gray-500)"
          :code $ quote $ def color-text-muted "|var(--rui-color-text-muted)"
          :examples $ []
          :schema $ quote String
        'color-text-secondary $ %{} 'CodeEntry
          :doc "|Descriptions and labels. Default: var(--rui-gray-600)"
          :code $ quote $ def color-text-secondary "|var(--rui-color-text-secondary)"
          :examples $ []
          :schema $ quote String
        'color-warning $ %{} 'CodeEntry
          :doc "|Solid warning fill. Default: var(--rui-amber-500)"
          :code $ quote $ def color-warning "|var(--rui-color-warning)"
          :examples $ []
          :schema $ quote String
        'color-warning-border $ %{} 'CodeEntry
          :doc "|Soft warning border. Default: var(--rui-amber-200)"
          :code $ quote $ def color-warning-border "|var(--rui-color-warning-border)"
          :examples $ []
          :schema $ quote String
        'color-warning-soft $ %{} 'CodeEntry
          :doc "|Soft warning background. Default: var(--rui-amber-50)"
          :code $ quote $ def color-warning-soft "|var(--rui-color-warning-soft)"
          :examples $ []
          :schema $ quote String
        'color-warning-text $ %{} 'CodeEntry
          :doc "|Warning text on soft background. Default: var(--rui-amber-700)"
          :code $ quote $ def color-warning-text "|var(--rui-color-warning-text)"
          :examples $ []
          :schema $ quote String
        'control-lg $ %{} 'CodeEntry (:doc "|Height of lg controls. Default: 40px")
          :code $ quote $ def control-lg "|var(--rui-control-lg)"
          :examples $ []
          :schema $ quote String
        'control-lg-padding $ %{} 'CodeEntry
          :doc "|Horizontal padding of lg controls. Default: 16px"
          :code $ quote $ def control-lg-padding "|var(--rui-control-lg-padding)"
          :examples $ []
          :schema $ quote String
        'control-md $ %{} 'CodeEntry (:doc "|Height of md controls. Default: 32px")
          :code $ quote $ def control-md "|var(--rui-control-md)"
          :examples $ []
          :schema $ quote String
        'control-md-padding $ %{} 'CodeEntry
          :doc "|Horizontal padding of md controls. Default: 12px"
          :code $ quote $ def control-md-padding "|var(--rui-control-md-padding)"
          :examples $ []
          :schema $ quote String
        'control-sm $ %{} 'CodeEntry (:doc "|Height of sm controls. Default: 24px")
          :code $ quote $ def control-sm "|var(--rui-control-sm)"
          :examples $ []
          :schema $ quote String
        'control-sm-padding $ %{} 'CodeEntry (:doc "|Horizontal padding of sm controls. Default: 8px")
          :code $ quote $ def control-sm-padding "|var(--rui-control-sm-padding)"
          :examples $ []
          :schema $ quote String
        'css-variables $ %{} 'CodeEntry
          :doc "|Turn tokens into a map of --rui-* custom properties."
          :code $ quote $ defn css-variables (tokens)
            foldl tokens ({})
              fn (acc token)
                .assoc acc (str |--rui- token.:name) token.:value
          :examples $ []
          :schema $ quote $ Fn (List DesignToken)
            -> $ Map String String
          :tests $ [] $ %{} 'TestEntry (:name |typed-token-map-empty-duplicate-unicode-once)
            :code $ quote $ let
                calls $ ref 0
                first-token $ DesignToken :group |test :name |tone :value |black :note |first
                next-token $ DesignToken :group |test :name |tone :value "|蓝色" :note |last
                spacing-token $ DesignToken :group |test :name |spacing :value |0 :note |zero
                converted $ css-variables $ do (swap! calls inc) ([] first-token next-token spacing-token)
              assert= ({})
                css-variables $ []
              assert=
                {} (|--rui-tone "|蓝色") (|--rui-spacing |0)
                , converted
              assert= 1 @calls
            :tags $ #{} :regression :unit
        'design-tokens $ %{} 'CodeEntry
          :doc "|Every token with its default value. The theme style and the design system page are both generated from this list."
          :code $ quote $ def design-tokens
            []
              DesignToken :group |palette :name |gray-0 :value "|hsl(220 0% 100%)" :note |
              DesignToken :group |palette :name |gray-50 :value "|hsl(220 20% 98%)" :note |
              DesignToken :group |palette :name |gray-100 :value "|hsl(220 18% 96%)" :note |
              DesignToken :group |palette :name |gray-200 :value "|hsl(220 16% 92%)" :note |
              DesignToken :group |palette :name |gray-300 :value "|hsl(220 14% 84%)" :note |
              DesignToken :group |palette :name |gray-400 :value "|hsl(220 12% 70%)" :note |
              DesignToken :group |palette :name |gray-500 :value "|hsl(220 10% 46%)" :note |
              DesignToken :group |palette :name |gray-600 :value "|hsl(220 12% 42%)" :note |
              DesignToken :group |palette :name |gray-700 :value "|hsl(220 16% 30%)" :note |
              DesignToken :group |palette :name |gray-800 :value "|hsl(220 20% 20%)" :note |
              DesignToken :group |palette :name |gray-900 :value "|hsl(220 25% 14%)" :note |
              DesignToken :group |palette :name |blue-50 :value "|hsl(220 90% 97%)" :note |
              DesignToken :group |palette :name |blue-100 :value "|hsl(220 85% 93%)" :note |
              DesignToken :group |palette :name |blue-200 :value "|hsl(220 80% 85%)" :note |
              DesignToken :group |palette :name |blue-300 :value "|hsl(220 80% 74%)" :note |
              DesignToken :group |palette :name |blue-500 :value "|hsl(220 78% 54%)" :note |
              DesignToken :group |palette :name |blue-600 :value "|hsl(220 72% 48%)" :note |
              DesignToken :group |palette :name |blue-700 :value "|hsl(220 70% 40%)" :note |
              DesignToken :group |palette :name |green-50 :value "|hsl(145 55% 96%)" :note |
              DesignToken :group |palette :name |green-200 :value "|hsl(145 40% 80%)" :note |
              DesignToken :group |palette :name |green-500 :value "|hsl(145 55% 38%)" :note |
              DesignToken :group |palette :name |green-700 :value "|hsl(145 60% 26%)" :note |
              DesignToken :group |palette :name |amber-50 :value "|hsl(45 95% 94%)" :note |
              DesignToken :group |palette :name |amber-200 :value "|hsl(42 80% 76%)" :note |
              DesignToken :group |palette :name |amber-500 :value "|hsl(38 92% 50%)" :note |
              DesignToken :group |palette :name |amber-700 :value "|hsl(32 85% 28%)" :note |
              DesignToken :group |palette :name |red-50 :value "|hsl(4 85% 96%)" :note |
              DesignToken :group |palette :name |red-200 :value "|hsl(4 70% 86%)" :note |
              DesignToken :group |palette :name |red-500 :value "|hsl(4 72% 52%)" :note |
              DesignToken :group |palette :name |red-700 :value "|hsl(4 68% 40%)" :note |
              DesignToken :group |color :name |color-text :value "|var(--rui-gray-900)" :note "|Body text and headings"
              DesignToken :group |color :name |color-text-secondary :value "|var(--rui-gray-600)" :note "|Descriptions and labels"
              DesignToken :group |color :name |color-text-muted :value "|var(--rui-gray-500)" :note "|Hints, placeholders, separators"
              DesignToken :group |color :name |color-text-disabled :value "|var(--rui-gray-400)" :note "|Disabled controls"
              DesignToken :group |color :name |color-text-inverse :value "|var(--rui-gray-0)" :note "|Text on solid fills"
              DesignToken :group |color :name |color-bg :value "|var(--rui-gray-50)" :note "|Page background"
              DesignToken :group |color :name |color-surface :value "|var(--rui-gray-0)" :note "|Controls, cards, popovers"
              DesignToken :group |color :name |color-surface-subtle :value "|var(--rui-gray-50)" :note "|Hover fills and table stripes"
              DesignToken :group |color :name |color-surface-muted :value "|var(--rui-gray-100)" :note "|Code blocks, skeletons, tracks"
              DesignToken :group |color :name |color-border :value "|var(--rui-gray-200)" :note "|Dividers and card borders"
              DesignToken :group |color :name |color-border-strong :value "|var(--rui-gray-300)" :note "|Control borders"
              DesignToken :group |color :name |color-border-hover :value "|var(--rui-gray-400)" :note "|Hovered control borders"
              DesignToken :group |color :name |color-primary :value "|var(--rui-blue-500)" :note "|Primary actions, selection, links"
              DesignToken :group |color :name |color-primary-hover :value "|var(--rui-blue-600)" :note "|Hover on primary fills"
              DesignToken :group |color :name |color-primary-active :value "|var(--rui-blue-700)" :note "|Pressed primary fills, link text"
              DesignToken :group |color :name |color-primary-soft :value "|var(--rui-blue-50)" :note "|Selected rows, soft fills"
              DesignToken :group |color :name |color-primary-border :value "|var(--rui-blue-200)" :note "|Borders of soft primary surfaces"
              DesignToken :group |color :name |color-info :value "|var(--rui-blue-500)" :note "|Solid info fill"
              DesignToken :group |color :name |color-info-soft :value "|var(--rui-blue-50)" :note "|Soft info background"
              DesignToken :group |color :name |color-info-border :value "|var(--rui-blue-200)" :note "|Soft info border"
              DesignToken :group |color :name |color-info-text :value "|var(--rui-blue-700)" :note "|Info text on soft background"
              DesignToken :group |color :name |color-success :value "|var(--rui-green-500)" :note "|Solid success fill"
              DesignToken :group |color :name |color-success-soft :value "|var(--rui-green-50)" :note "|Soft success background"
              DesignToken :group |color :name |color-success-border :value "|var(--rui-green-200)" :note "|Soft success border"
              DesignToken :group |color :name |color-success-text :value "|var(--rui-green-700)" :note "|Success text on soft background"
              DesignToken :group |color :name |color-warning :value "|var(--rui-amber-500)" :note "|Solid warning fill"
              DesignToken :group |color :name |color-warning-soft :value "|var(--rui-amber-50)" :note "|Soft warning background"
              DesignToken :group |color :name |color-warning-border :value "|var(--rui-amber-200)" :note "|Soft warning border"
              DesignToken :group |color :name |color-warning-text :value "|var(--rui-amber-700)" :note "|Warning text on soft background"
              DesignToken :group |color :name |color-danger :value "|var(--rui-red-500)" :note "|Solid danger fill"
              DesignToken :group |color :name |color-danger-soft :value "|var(--rui-red-50)" :note "|Soft danger background"
              DesignToken :group |color :name |color-danger-border :value "|var(--rui-red-200)" :note "|Soft danger border"
              DesignToken :group |color :name |color-danger-text :value "|var(--rui-red-700)" :note "|Danger text on soft background"
              DesignToken :group |color :name |color-focus :value "|hsl(220 78% 56% / 0.28)" :note "|Focus ring color"
              DesignToken :group |color :name |color-overlay :value "|hsl(220 25% 14% / 0.45)" :note "|Backdrop behind dialogs"
              DesignToken :group |font :name |font-sans :value "|Hind, Verdana, 'Hiragino Sans GB', 'WenQuanYi Micro Hei', 'Microsoft Yahei', sans-serif" :note "|Interface text"
              DesignToken :group |font :name |font-mono :value "|'Source Code Pro', Menlo, 'Ubuntu Mono', Consolas, monospace" :note "|Code, keys, numbers in tables"
              DesignToken :group |font :name |font-display :value "|'Josefin Sans', 'Helvetica Neue', Arial, sans-serif" :note "|Brand and hero titles only"
              DesignToken :group |text :name |text-xs :value |12px :note "|Badges, captions"
              DesignToken :group |text :name |text-sm :value |13px :note "|Secondary text, small controls"
              DesignToken :group |text :name |text-md :value |14px :note "|Body and controls"
              DesignToken :group |text :name |text-lg :value |16px :note "|Card titles, large controls"
              DesignToken :group |text :name |text-xl :value |20px :note "|Section titles"
              DesignToken :group |text :name |text-2xl :value |24px :note "|Page titles"
              DesignToken :group |text :name |text-3xl :value |32px :note "|Hero titles"
              DesignToken :group |text :name |leading-tight :value |1.25 :note "|Headings, controls"
              DesignToken :group |text :name |leading-normal :value |1.5 :note "|Body text"
              DesignToken :group |text :name |leading-relaxed :value |1.75 :note "|Long-form docs"
              DesignToken :group |text :name |weight-regular :value |400 :note |
              DesignToken :group |text :name |weight-medium :value |500 :note |
              DesignToken :group |text :name |weight-semibold :value |600 :note |
              DesignToken :group |space :name |space-0-5 :value |2px :note |
              DesignToken :group |space :name |space-1 :value |4px :note |
              DesignToken :group |space :name |space-1-5 :value |6px :note |
              DesignToken :group |space :name |space-2 :value |8px :note |
              DesignToken :group |space :name |space-3 :value |12px :note |
              DesignToken :group |space :name |space-4 :value |16px :note |
              DesignToken :group |space :name |space-5 :value |20px :note |
              DesignToken :group |space :name |space-6 :value |24px :note |
              DesignToken :group |space :name |space-8 :value |32px :note |
              DesignToken :group |space :name |space-10 :value |40px :note |
              DesignToken :group |space :name |space-12 :value |48px :note |
              DesignToken :group |space :name |space-16 :value |64px :note |
              DesignToken :group |radius :name |radius-sm :value |4px :note "|Tags, kbd, checkboxes"
              DesignToken :group |radius :name |radius-md :value |6px :note "|Buttons, inputs, selects"
              DesignToken :group |radius :name |radius-lg :value |10px :note "|Cards, alerts, popovers"
              DesignToken :group |radius :name |radius-full :value |999px :note "|Pills, switches, avatars"
              DesignToken :group |control :name |control-sm :value |24px :note "|Height of sm controls"
              DesignToken :group |control :name |control-sm-padding :value |8px :note "|Horizontal padding of sm controls"
              DesignToken :group |control :name |control-md :value |32px :note "|Height of md controls"
              DesignToken :group |control :name |control-md-padding :value |12px :note "|Horizontal padding of md controls"
              DesignToken :group |control :name |control-lg :value |40px :note "|Height of lg controls"
              DesignToken :group |control :name |control-lg-padding :value |16px :note "|Horizontal padding of lg controls"
              DesignToken :group |shadow :name |shadow-xs :value "|0 1px 2px hsl(220 30% 20% / 0.06)" :note "|Controls and resting cards"
              DesignToken :group |shadow :name |shadow-sm :value "|0 1px 3px hsl(220 30% 20% / 0.08), 0 1px 2px hsl(220 30% 20% / 0.04)" :note "|Hovered cards"
              DesignToken :group |shadow :name |shadow-md :value "|0 6px 16px hsl(220 30% 20% / 0.12)" :note "|Tooltips, dropdowns"
              DesignToken :group |shadow :name |shadow-lg :value "|0 16px 40px hsl(220 30% 20% / 0.18)" :note "|Dialogs and drawers"
              DesignToken :group |shadow :name |focus-ring :value "|0 0 0 3px var(--rui-color-focus)" :note "|Applied on :focus-visible"
              DesignToken :group |motion :name |duration-fast :value |120ms :note "|Hover and press feedback"
              DesignToken :group |motion :name |duration-normal :value |200ms :note "|Expand, fade, slide"
              DesignToken :group |motion :name |duration-slow :value |320ms :note "|Large surfaces"
              DesignToken :group |motion :name |ease :value "|cubic-bezier(0.2, 0, 0, 1)" :note "|Standard easing"
              DesignToken :group |layer :name |z-dropdown :value |1000 :note |
              DesignToken :group |layer :name |z-sticky :value |1100 :note |
              DesignToken :group |layer :name |z-overlay :value |1200 :note |
              DesignToken :group |layer :name |z-modal :value |1300 :note |
              DesignToken :group |layer :name |z-tooltip :value |1400 :note |
          :examples $ []
          :schema $ quote $ List DesignToken
        'duration-fast $ %{} 'CodeEntry (:doc "|Hover and press feedback. Default: 120ms")
          :code $ quote $ def duration-fast "|var(--rui-duration-fast)"
          :examples $ []
          :schema $ quote String
        'duration-normal $ %{} 'CodeEntry (:doc "|Expand, fade, slide. Default: 200ms")
          :code $ quote $ def duration-normal "|var(--rui-duration-normal)"
          :examples $ []
          :schema $ quote String
        'duration-slow $ %{} 'CodeEntry (:doc "|Large surfaces. Default: 320ms")
          :code $ quote $ def duration-slow "|var(--rui-duration-slow)"
          :examples $ []
          :schema $ quote String
        'ease $ %{} 'CodeEntry
          :doc "|Standard easing. Default: cubic-bezier(0.2, 0, 0, 1)"
          :code $ quote $ def ease "|var(--rui-ease)"
          :examples $ []
          :schema $ quote String
        'focus-ring $ %{} 'CodeEntry
          :doc "|Applied on :focus-visible. Default: 0 0 0 3px var(--rui-color-focus)"
          :code $ quote $ def focus-ring "|var(--rui-focus-ring)"
          :examples $ []
          :schema $ quote String
        'font-display $ %{} 'CodeEntry
          :doc "|Brand and hero titles only. Default: 'Josefin Sans', 'Helvetica Neue', Arial, sans-serif"
          :code $ quote $ def font-display "|var(--rui-font-display)"
          :examples $ []
          :schema $ quote String
        'font-mono $ %{} 'CodeEntry
          :doc "|Code, keys, numbers in tables. Default: 'Source Code Pro', Menlo, 'Ubuntu Mono', Consolas, monospace"
          :code $ quote $ def font-mono "|var(--rui-font-mono)"
          :examples $ []
          :schema $ quote String
        'font-sans $ %{} 'CodeEntry
          :doc "|Interface text. Default: Hind, Verdana, 'Hiragino Sans GB', 'WenQuanYi Micro Hei', 'Microsoft Yahei', sans-serif"
          :code $ quote $ def font-sans "|var(--rui-font-sans)"
          :examples $ []
          :schema $ quote String
        'gray-0 $ %{} 'CodeEntry (:doc "|Default: hsl(220 0% 100%)")
          :code $ quote $ def gray-0 "|var(--rui-gray-0)"
          :examples $ []
          :schema $ quote String
        'gray-100 $ %{} 'CodeEntry (:doc "|Default: hsl(220 18% 96%)")
          :code $ quote $ def gray-100 "|var(--rui-gray-100)"
          :examples $ []
          :schema $ quote String
        'gray-200 $ %{} 'CodeEntry (:doc "|Default: hsl(220 16% 92%)")
          :code $ quote $ def gray-200 "|var(--rui-gray-200)"
          :examples $ []
          :schema $ quote String
        'gray-300 $ %{} 'CodeEntry (:doc "|Default: hsl(220 14% 84%)")
          :code $ quote $ def gray-300 "|var(--rui-gray-300)"
          :examples $ []
          :schema $ quote String
        'gray-400 $ %{} 'CodeEntry (:doc "|Default: hsl(220 12% 70%)")
          :code $ quote $ def gray-400 "|var(--rui-gray-400)"
          :examples $ []
          :schema $ quote String
        'gray-50 $ %{} 'CodeEntry (:doc "|Default: hsl(220 20% 98%)")
          :code $ quote $ def gray-50 "|var(--rui-gray-50)"
          :examples $ []
          :schema $ quote String
        'gray-500 $ %{} 'CodeEntry (:doc "|Default: hsl(220 10% 46%)")
          :code $ quote $ def gray-500 "|var(--rui-gray-500)"
          :examples $ []
          :schema $ quote String
        'gray-600 $ %{} 'CodeEntry (:doc "|Default: hsl(220 12% 42%)")
          :code $ quote $ def gray-600 "|var(--rui-gray-600)"
          :examples $ []
          :schema $ quote String
        'gray-700 $ %{} 'CodeEntry (:doc "|Default: hsl(220 16% 30%)")
          :code $ quote $ def gray-700 "|var(--rui-gray-700)"
          :examples $ []
          :schema $ quote String
        'gray-800 $ %{} 'CodeEntry (:doc "|Default: hsl(220 20% 20%)")
          :code $ quote $ def gray-800 "|var(--rui-gray-800)"
          :examples $ []
          :schema $ quote String
        'gray-900 $ %{} 'CodeEntry (:doc "|Default: hsl(220 25% 14%)")
          :code $ quote $ def gray-900 "|var(--rui-gray-900)"
          :examples $ []
          :schema $ quote String
        'green-200 $ %{} 'CodeEntry (:doc "|Default: hsl(145 40% 80%)")
          :code $ quote $ def green-200 "|var(--rui-green-200)"
          :examples $ []
          :schema $ quote String
        'green-50 $ %{} 'CodeEntry (:doc "|Default: hsl(145 55% 96%)")
          :code $ quote $ def green-50 "|var(--rui-green-50)"
          :examples $ []
          :schema $ quote String
        'green-500 $ %{} 'CodeEntry (:doc "|Default: hsl(145 55% 38%)")
          :code $ quote $ def green-500 "|var(--rui-green-500)"
          :examples $ []
          :schema $ quote String
        'green-700 $ %{} 'CodeEntry (:doc "|Default: hsl(145 60% 26%)")
          :code $ quote $ def green-700 "|var(--rui-green-700)"
          :examples $ []
          :schema $ quote String
        'leading-normal $ %{} 'CodeEntry (:doc "|Body text. Default: 1.5")
          :code $ quote $ def leading-normal "|var(--rui-leading-normal)"
          :examples $ []
          :schema $ quote String
        'leading-relaxed $ %{} 'CodeEntry (:doc "|Long-form docs. Default: 1.75")
          :code $ quote $ def leading-relaxed "|var(--rui-leading-relaxed)"
          :examples $ []
          :schema $ quote String
        'leading-tight $ %{} 'CodeEntry (:doc "|Headings, controls. Default: 1.25")
          :code $ quote $ def leading-tight "|var(--rui-leading-tight)"
          :examples $ []
          :schema $ quote String
        'radius-full $ %{} 'CodeEntry (:doc "|Pills, switches, avatars. Default: 999px")
          :code $ quote $ def radius-full "|var(--rui-radius-full)"
          :examples $ []
          :schema $ quote String
        'radius-lg $ %{} 'CodeEntry (:doc "|Cards, alerts, popovers. Default: 10px")
          :code $ quote $ def radius-lg "|var(--rui-radius-lg)"
          :examples $ []
          :schema $ quote String
        'radius-md $ %{} 'CodeEntry (:doc "|Buttons, inputs, selects. Default: 6px")
          :code $ quote $ def radius-md "|var(--rui-radius-md)"
          :examples $ []
          :schema $ quote String
        'radius-sm $ %{} 'CodeEntry (:doc "|Tags, kbd, checkboxes. Default: 4px")
          :code $ quote $ def radius-sm "|var(--rui-radius-sm)"
          :examples $ []
          :schema $ quote String
        'red-200 $ %{} 'CodeEntry (:doc "|Default: hsl(4 70% 86%)")
          :code $ quote $ def red-200 "|var(--rui-red-200)"
          :examples $ []
          :schema $ quote String
        'red-50 $ %{} 'CodeEntry (:doc "|Default: hsl(4 85% 96%)")
          :code $ quote $ def red-50 "|var(--rui-red-50)"
          :examples $ []
          :schema $ quote String
        'red-500 $ %{} 'CodeEntry (:doc "|Default: hsl(4 72% 52%)")
          :code $ quote $ def red-500 "|var(--rui-red-500)"
          :examples $ []
          :schema $ quote String
        'red-700 $ %{} 'CodeEntry (:doc "|Default: hsl(4 68% 40%)")
          :code $ quote $ def red-700 "|var(--rui-red-700)"
          :examples $ []
          :schema $ quote String
        'shadow-lg $ %{} 'CodeEntry
          :doc "|Dialogs and drawers. Default: 0 16px 40px hsl(220 30% 20% / 0.18)"
          :code $ quote $ def shadow-lg "|var(--rui-shadow-lg)"
          :examples $ []
          :schema $ quote String
        'shadow-md $ %{} 'CodeEntry
          :doc "|Tooltips, dropdowns. Default: 0 6px 16px hsl(220 30% 20% / 0.12)"
          :code $ quote $ def shadow-md "|var(--rui-shadow-md)"
          :examples $ []
          :schema $ quote String
        'shadow-sm $ %{} 'CodeEntry
          :doc "|Hovered cards. Default: 0 1px 3px hsl(220 30% 20% / 0.08), 0 1px 2px hsl(220 30% 20% / 0.04)"
          :code $ quote $ def shadow-sm "|var(--rui-shadow-sm)"
          :examples $ []
          :schema $ quote String
        'shadow-xs $ %{} 'CodeEntry
          :doc "|Controls and resting cards. Default: 0 1px 2px hsl(220 30% 20% / 0.06)"
          :code $ quote $ def shadow-xs "|var(--rui-shadow-xs)"
          :examples $ []
          :schema $ quote String
        'space-0-5 $ %{} 'CodeEntry (:doc "|Default: 2px")
          :code $ quote $ def space-0-5 "|var(--rui-space-0-5)"
          :examples $ []
          :schema $ quote String
        'space-1 $ %{} 'CodeEntry (:doc "|Default: 4px")
          :code $ quote $ def space-1 "|var(--rui-space-1)"
          :examples $ []
          :schema $ quote String
        'space-1-5 $ %{} 'CodeEntry (:doc "|Default: 6px")
          :code $ quote $ def space-1-5 "|var(--rui-space-1-5)"
          :examples $ []
          :schema $ quote String
        'space-10 $ %{} 'CodeEntry (:doc "|Default: 40px")
          :code $ quote $ def space-10 "|var(--rui-space-10)"
          :examples $ []
          :schema $ quote String
        'space-12 $ %{} 'CodeEntry (:doc "|Default: 48px")
          :code $ quote $ def space-12 "|var(--rui-space-12)"
          :examples $ []
          :schema $ quote String
        'space-16 $ %{} 'CodeEntry (:doc "|Default: 64px")
          :code $ quote $ def space-16 "|var(--rui-space-16)"
          :examples $ []
          :schema $ quote String
        'space-2 $ %{} 'CodeEntry (:doc "|Default: 8px")
          :code $ quote $ def space-2 "|var(--rui-space-2)"
          :examples $ []
          :schema $ quote String
        'space-3 $ %{} 'CodeEntry (:doc "|Default: 12px")
          :code $ quote $ def space-3 "|var(--rui-space-3)"
          :examples $ []
          :schema $ quote String
        'space-4 $ %{} 'CodeEntry (:doc "|Default: 16px")
          :code $ quote $ def space-4 "|var(--rui-space-4)"
          :examples $ []
          :schema $ quote String
        'space-5 $ %{} 'CodeEntry (:doc "|Default: 20px")
          :code $ quote $ def space-5 "|var(--rui-space-5)"
          :examples $ []
          :schema $ quote String
        'space-6 $ %{} 'CodeEntry (:doc "|Default: 24px")
          :code $ quote $ def space-6 "|var(--rui-space-6)"
          :examples $ []
          :schema $ quote String
        'space-8 $ %{} 'CodeEntry (:doc "|Default: 32px")
          :code $ quote $ def space-8 "|var(--rui-space-8)"
          :examples $ []
          :schema $ quote String
        'text-2xl $ %{} 'CodeEntry (:doc "|Page titles. Default: 24px")
          :code $ quote $ def text-2xl "|var(--rui-text-2xl)"
          :examples $ []
          :schema $ quote String
        'text-3xl $ %{} 'CodeEntry (:doc "|Hero titles. Default: 32px")
          :code $ quote $ def text-3xl "|var(--rui-text-3xl)"
          :examples $ []
          :schema $ quote String
        'text-lg $ %{} 'CodeEntry (:doc "|Card titles, large controls. Default: 16px")
          :code $ quote $ def text-lg "|var(--rui-text-lg)"
          :examples $ []
          :schema $ quote String
        'text-md $ %{} 'CodeEntry (:doc "|Body and controls. Default: 14px")
          :code $ quote $ def text-md "|var(--rui-text-md)"
          :examples $ []
          :schema $ quote String
        'text-sm $ %{} 'CodeEntry (:doc "|Secondary text, small controls. Default: 13px")
          :code $ quote $ def text-sm "|var(--rui-text-sm)"
          :examples $ []
          :schema $ quote String
        'text-xl $ %{} 'CodeEntry (:doc "|Section titles. Default: 20px")
          :code $ quote $ def text-xl "|var(--rui-text-xl)"
          :examples $ []
          :schema $ quote String
        'text-xs $ %{} 'CodeEntry (:doc "|Badges, captions. Default: 12px")
          :code $ quote $ def text-xs "|var(--rui-text-xs)"
          :examples $ []
          :schema $ quote String
        'theme $ %{} 'CodeEntry
          :doc "|Declares every --rui-* token on :root. Loaded with this namespace; override the variables in your own CSS to theme components."
          :code $ quote $ defstyle theme
            {} $ |:root $ css-variables design-tokens
          :examples $ []
          :schema $ quote String
        'transition-colors $ %{} 'CodeEntry
          :doc "|Transition shorthand for hover and press feedback on color, background, border and shadow."
          :code $ quote $ def transition-colors
            str "|color " duration-fast "| " ease "|, background-color " duration-fast "| " ease "|, border-color " duration-fast "| " ease "|, box-shadow " duration-fast "| " ease
          :examples $ []
          :schema $ quote String
        'weight-medium $ %{} 'CodeEntry (:doc "|Default: 500")
          :code $ quote $ def weight-medium "|var(--rui-weight-medium)"
          :examples $ []
          :schema $ quote String
        'weight-regular $ %{} 'CodeEntry (:doc "|Default: 400")
          :code $ quote $ def weight-regular "|var(--rui-weight-regular)"
          :examples $ []
          :schema $ quote String
        'weight-semibold $ %{} 'CodeEntry (:doc "|Default: 600")
          :code $ quote $ def weight-semibold "|var(--rui-weight-semibold)"
          :examples $ []
          :schema $ quote String
        'z-dropdown $ %{} 'CodeEntry (:doc "|Default: 1000")
          :code $ quote $ def z-dropdown "|var(--rui-z-dropdown)"
          :examples $ []
          :schema $ quote String
        'z-modal $ %{} 'CodeEntry (:doc "|Default: 1300")
          :code $ quote $ def z-modal "|var(--rui-z-modal)"
          :examples $ []
          :schema $ quote String
        'z-overlay $ %{} 'CodeEntry (:doc "|Default: 1200")
          :code $ quote $ def z-overlay "|var(--rui-z-overlay)"
          :examples $ []
          :schema $ quote String
        'z-sticky $ %{} 'CodeEntry (:doc "|Default: 1100")
          :code $ quote $ def z-sticky "|var(--rui-z-sticky)"
          :examples $ []
          :schema $ quote String
        'z-tooltip $ %{} 'CodeEntry (:doc "|Default: 1400")
          :code $ quote $ def z-tooltip "|var(--rui-z-tooltip)"
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry
        :doc "|Design tokens as CSS custom properties. Components read tokens through these defs so a theme can override --rui-* variables."
        :code $ quote $ ns respo-ui.tokens
          :require $ respo.css :refer $ defstyle
    'respo-ui.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op)
            match op
              (:states cursor s)
                match
                  try-decode-map-as
                    update-state-tree (:states store) cursor s
                    Map Tag respo-ui.schema/DemoStateNode
                  (:ok states) (.assoc store :states states)
                  (:err error) (raise error)
              (:router/nav path)
                .assoc store :router $ parse-address-typed path router/dict
              (:router/route route) (.assoc store :router route)
          :examples $ []
          :schema $ quote $ Fn schema/Store schema/Op (-> schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |typed-store-updates-preserve-input)
              :code $ quote $ let
                  route $ parse-address-typed |/widgets.html router/dict
                  states $ {} $ :data false
                  original $ schema/Store :router route :states states
                  next-route $ parse-address-typed |/component/button router/dict
                  routed $ updater original $ schema/Op :router/route next-route
                  edited $ updater original $ schema/Op :states ([]) |new-state
                  navigated $ updater original $ schema/Op :router/nav |/
                assert= (schema/Store :router next-route :states states) routed
                assert=
                  schema/Store :router route :states $ {} $ :data |new-state
                  , edited
                assert= states $ :states navigated
                assert= (parse-address-typed |/ router/dict) (:router navigated)
                assert= (schema/Store :router route :states states) original
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :expect-trap "|decode-map-as failed at $.key: expected tag, got string"
              :name |invalid-cursor-remains-rejected
              :code $ quote $ let
                  original $ schema/Store :router (respo-router.parser/parse-address-typed |/ router/dict) :states $ {}
                  op $ schema/Op :states ([] |bad-root-key) |bad-cursor
                updater original op
              :tags $ #{} :regression :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.updater
          :require (respo-ui.schema :as schema) (respo-ui.router :as router)
            respo.cursor :refer $ update-state-tree
            respo-router.parser :refer $ parse-address-typed
    'respo-ui.util $ %{} 'FileEntry
      :defs $ {}
        'TabEcho $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum TabEcho (:generics Data) (:tab-echo Data)
          :examples $ []
          :schema $ quote EnumDef
        'santinize-html-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn santinize-html-text (content)
            &str:replace
              &str:replace
                &str:replace (&str:replace content |& |&amp;) |< |&lt;
                , |> |&gt;
              , "| " |&nbsp;
          :examples $ []
          :schema $ quote $ Fn String (-> String)
          :tests $ []
            %{} 'TestEntry (:name |escapes-html-and-spaces)
              :code $ quote $ assert= |&lt;a&gt;&nbsp;b (santinize-html-text "|<a> b")
            %{} 'TestEntry (:name |escapes-html-entities)
              :code $ quote $ assert= |&amp;#60;script&amp;#62; (santinize-html-text |&#60;script&#62;)
        'tab-echo! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn tab-echo! (data format)
            match (.unwrap-or format :viewer)
              :json $ let
                  content $ js-ffi.contract/expect-string |JSON.stringify $ js/JSON.stringify (calcit.js/to-js-data data) js/undefined 2
                .fold (browser/window-open |about:blank)
                  fn () &unit
                  fn (window)
                    let
                        document window.:document
                      browser/element-set-inner-html!
                        .unwrap $ js-nullish->option document.:body
                        str |<pre> (santinize-html-text content) |</pre>
                    , &unit
              :edn $ let
                  content $ format-cirru-edn data
                .fold (browser/window-open |about:blank)
                  fn () &unit
                  fn (window)
                    let
                        document window.:document
                      browser/element-set-inner-html!
                        .unwrap $ js-nullish->option document.:body
                        str |<pre> (santinize-html-text content) |</pre>
                    , &unit
              _ $ let
                  content $ format-cirru-edn $ TabEcho :tab-echo data
                  app |https://r.tiye.me/Memkits/edn-tree-viewer/?mode=dev
                .fold (browser/window-open app)
                  fn () &unit
                  fn (window)
                    browser/set-timeout!
                      fn () $ window .post-message! content |https://r.tiye.me
                      , 20
                    browser/set-timeout!
                      fn () $ window .post-message! content |https://r.tiye.me
                      , 200
                    , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn Data (Option Tag) (-> Unit) (:generics Data) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns respo-ui.util
          :require $ js-ffi.browser :as browser
