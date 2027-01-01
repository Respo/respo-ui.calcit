import { respoCssPlugin } from "./.calcit/modules/respo.calcit/vite-plugin-respo-css.mjs";

export default {
  base: process.env.VITE_BASE_URL || "./",
  plugins: [respoCssPlugin()],
  build: {
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes("node_modules")) {
            return "vendor";
          }
          if (id.includes("/js-out/$runtime") || id.includes("/js-out/calcit.") || id.includes("/js-out/js-ffi.")) {
            return "calcit-runtime";
          }
          if (id.includes("/js-out/respo.") || id.includes("/js-out/respo-router.")) {
            return "respo-framework";
          }
          if (
            id.includes("/js-out/respo-ui.comp.mjs") ||
            id.includes("/js-out/respo-ui.schema.mjs") ||
            id.includes("/js-out/respo-ui.tokens.mjs") ||
            id.includes("/js-out/respo-ui.css.mjs") ||
            id.includes("/js-out/respo-ui.core.mjs")
          ) {
            return "respo-ui-core";
          }
          if (id.includes("/js-out/respo-ui.comp.")) {
            return "respo-ui-showcase";
          }
        },
      },
    },
  },
};
