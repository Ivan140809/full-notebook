import { execFileSync } from "node:child_process";
import { defineConfig } from "vite";

//  compiles when a moon file changes, and re-compiles when a moon.mod or moon.pkg file changes.
function moonbit() {
  const build = () =>
    execFileSync("moon", ["build", "--target", "js"], { stdio: "inherit" });

  return {
    name: "moonbit",
    buildStart: build,
    configureServer(server) {
      server.watcher.on("change", (file) => {
        if (!/\.mbt$|moon\.(mod|pkg)$/.test(file)) return;
        try {
          build();
        } catch {
          // moon ya mostró el error; se reintenta con el próximo cambio.
        }
      });
    },
  };
}

export default defineConfig({
  plugins: [moonbit()],
  clearScreen: false,
  // La política de seguridad no admite imágenes ni fuentes incrustadas como data:.
  build: { assetsInlineLimit: 0 },
  server: {
    port: 1420,
    strictPort: true,
    host: process.env.TAURI_DEV_HOST || false,
  },
});
