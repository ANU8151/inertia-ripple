import { defineConfig } from "vitest/config";
import path from "path";
import { ripple } from "@ripple-ts/vite-plugin";

let ripplePlugins = ripple({ excludeRippleExternalModules: true });
if (!Array.isArray(ripplePlugins)) {
  ripplePlugins = [ripplePlugins];
}

// 🛠️ ასინქრონული Vitest Patch + ფაილის გაფართოების ფილტრი
ripplePlugins.forEach((plugin: any) => {
  if (!plugin || !plugin.transform) return;

  const isObject =
    typeof plugin.transform === "object" && plugin.transform.handler;
  const originalTransform = isObject
    ? plugin.transform.handler
    : plugin.transform;

  const patchedTransform = async function (
    this: any,
    code: string,
    id: string,
    options: any,
  ) {
    // 🪄 თუ ფაილი არ არის .tsrx, პლაგინს საერთოდ არ ვაკარებთ და ვაბრუნებთ ორიგინალ კოდს უცვლელად!
    if (!id.endsWith(".tsrx") && !id.includes("node_modules")) {
      return null;
    }

    const safeContext = this || {};
    if (!safeContext.config) safeContext.config = {};
    if (!safeContext.environment) safeContext.environment = { config: {} };
    if (!safeContext.server) safeContext.server = { config: {} };

    try {
      const result = originalTransform.call(safeContext, code, id, options);
      return result instanceof Promise ? await result : result;
    } catch (err: any) {
      return { code, map: null };
    }
  };

  if (isObject) {
    plugin.transform.handler = patchedTransform;
  } else {
    plugin.transform = patchedTransform;
  }
});

export default defineConfig({
  plugins: ripplePlugins,
  resolve: process.env.VITEST ? { conditions: ["browser"] } : undefined,
  build: {
    lib: {
      entry: path.resolve(__dirname, "src/index.tsrx"),
      name: "InertiaRipple",
      fileName: (format) =>
        `inertia-ripple.${format === "es" ? "js" : format + ".cjs"}`,
      formats: ["es", "umd"],
    },
    rollupOptions: {
      external: ["ripple", "@inertiajs/core"],
      output: {
        globals: {
          ripple: "Ripple",
          "@inertiajs/core": "Inertia",
        },
      },
    },
  },
  test: {
    environment: "happy-dom",
    globals: true,
    include: ["tests/**/*.{test,spec}.{js,mjs,cjs,ts,mts,cts,jsx,tsx,tsrx}"],
  },
});
