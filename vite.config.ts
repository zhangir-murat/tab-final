import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { tableCatalog } from "./src/table-links";

export default defineConfig({
  base: "./",
  plugins: [
    react(),
    {
      name: "tab-table-links",
      configureServer(server) {
        server.middlewares.use("/tab-tables.json", (_request, response) => {
          response.setHeader("Content-Type", "application/json");
          response.end(JSON.stringify(tableCatalog()));
        });
      },
      generateBundle() {
        this.emitFile({
          type: "asset",
          fileName: "tab-tables.json",
          source: JSON.stringify(tableCatalog()),
        });
        const appId = process.env.TAB_APP_CLIP_APP_ID;
        if (!appId) return;
        if (!/^[A-Z0-9]{10}\.[A-Za-z0-9.-]+\.Clip$/.test(appId)) {
          this.error(
            "TAB_APP_CLIP_APP_ID must contain the Apple Team ID and App Clip bundle ID.",
          );
        }
        this.emitFile({
          type: "asset",
          fileName: ".well-known/apple-app-site-association",
          source: JSON.stringify({
            appclips: { apps: [appId] },
            applinks: {
              details: [
                {
                  appIDs: [appId.slice(0, -".Clip".length)],
                  components: [{ "/": "/", "?": { table: "?*" } }],
                },
              ],
            },
          }),
        });
      },
    },
  ],
});
