import { expect, type Page } from "@playwright/test";
export async function login(page: Page, section = "Products") {
  await page.route("**/auth/v1/token*", (route) =>
    route.fulfill({
      json: {
        access_token: "fake",
        token_type: "bearer",
        refresh_token: "mock",
        expires_in: 3600,
        user: { id: "demo", email: "owner@example.com" },
      },
    }),
  );
  await page.route("**/auth/v1/logout*", (route) =>
    route.fulfill({ status: 204 }),
  );
  await page.route("**/rest/v1/stores*", (route) =>
    route.fulfill({
      json: [
        {
          store_name: "Juan’s Sari-Sari Store",
          setup_completed_at: "2026-12-01",
        },
      ],
    }),
  );
  await page.goto("/" + section.toLowerCase());
  await page.locator("#email").fill("owner@example.com");
  await page.locator("#password").fill("fictional");
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(
    page.getByRole("heading", { name: section, exact: true }),
  ).toBeVisible();
}
