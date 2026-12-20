import { defineConfig } from "@playwright/test";
const baseURL = "http://127.0.0.1:5181";
export default defineConfig({
  testMatch: "*.spec.ts",
  use: { baseURL, channel: process.env.PLAYWRIGHT_CHANNEL || "chrome" },
  webServer: {
    command:
      "npm run dev -- --host 127.0.0.1 --port 5181 --strictPort --bypass-lock --mode test",
    url: baseURL,
    env: {
      VITE_SUPABASE_URL: baseURL,
      VITE_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_test",
    },
  },
});
