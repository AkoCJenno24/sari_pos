import { test, expect, type Page } from "@playwright/test";

async function fill(page: Page) {
  await page.getByLabel("Email", { exact: true }).fill("owner@example.com");
  await page.getByLabel("Password", { exact: true }).fill("fictional-password");
}

test("responsive login, keyboard, validation and visibility", async ({
  page,
}) => {
  await page.goto("/");
  await expect(page.getByRole("heading")).toHaveText("Welcome back");
  await page.evaluate(() => document.fonts.ready);
  expect(
    await page.evaluate(() => document.fonts.check("600 24px Inter")),
  ).toBe(true);
  for (const width of [320, 375, 768, 1440]) {
    await page.setViewportSize({ width, height: width < 400 ? 640 : 900 });
    await expect(
      page.getByRole("button", { name: "Sign in" }),
    ).toBeInViewport();
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBe(width);
    await page.screenshot({ path: "test-results/login-" + width + ".png" });
  }
  await page.keyboard.press("Tab");
  const email = page.getByLabel("Email", { exact: true });
  await expect(email).toBeFocused();
  await email.fill("invalid");
  await page.keyboard.press("Tab");
  await expect(page.getByText("Enter a valid email address.")).toBeVisible();
  await email.clear();
  await page.getByText("Sign in", { exact: true }).click();
  await expect(page.getByText("Enter your email address.")).toBeVisible();
  await expect(page.getByText("Enter your password.")).toBeVisible();
  await fill(page);
  await page.getByRole("button", { name: "Show password" }).click();
  await expect(page.locator("#password")).toHaveAttribute("type", "text");
  await page.getByRole("button", { name: "Hide password" }).click();
  await expect(page.locator("#password")).toHaveAttribute("type", "password");
});

for (const [code, text] of [
  ["invalid_credentials", "Incorrect email or password"],
  ["email_not_confirmed", "Confirm your email"],
  ["offline", "Couldn’t connect"],
]) {
  test(code, async ({ page }) => {
    await page.route("**/auth/v1/token*", (route) =>
      code === "offline"
        ? route.abort()
        : route.fulfill({
            status: 400,
            headers: { "X-Supabase-Api-Version": "2024-01-01" },
            json: { code, message: code },
          }),
    );
    await page.goto("/");
    await fill(page);
    await page.keyboard.press("Enter");
    await expect(page.getByRole("alert")).toContainText(text, {
      timeout: 15000,
    });
    await expect(page.getByRole("button", { name: "Sign in" })).toBeEnabled();
  });
}

for (const setup of [true, false]) {
  test(
    "owner login, refresh and local logout with setup " + setup,
    async ({ page }) => {
      let requests = 0;
      let logout = "";
      let release!: () => void;
      const wait = new Promise<void>((resolve) => {
        release = resolve;
      });
      await page.route("**/auth/v1/token*", async (route) => {
        requests++;
        await wait;
        await route.fulfill({
          json: {
            access_token: "fictional",
            token_type: "bearer",
            refresh_token: "mock",
            expires_in: 3600,
            user: { id: "test-owner", email: "owner@example.com" },
          },
        });
      });
      await page.route("**/rest/v1/stores*", (route) => {
        const request = route.request();
        expect(request.method()).toBe("GET");
        expect(new URL(request.url()).searchParams.get("owner_id")).toBe(
          "eq.test-owner",
        );
        return route.fulfill({
          json: [
            {
              store_name: "Test Tindahan",
              setup_completed_at: setup ? "2026-12-01" : null,
            },
          ],
        });
      });
      await page.route("**/auth/v1/logout*", (route) => {
        logout = route.request().url();
        return route.fulfill({ status: 204 });
      });
      await page.goto("/");
      await fill(page);
      await page.keyboard.press("Enter");
      await expect(
        page.getByRole("button", { name: "Signing in…" }),
      ).toBeDisabled();
      await page.keyboard.press("Enter");
      release();
      const expected = page.getByText(
        setup ? "Test Tindahan" : "Finish setting up",
        { exact: false },
      );
      await expect(expected).toBeVisible();
      expect(requests).toBe(1);
      await page.reload();
      await expect(expected).toBeVisible();
      if (setup) {
        await page.getByRole("button", { name: "Owner menu" }).click();
        await page.getByRole("menuitem", { name: "Sign out" }).click();
      } else await page.getByRole("button", { name: "Sign out" }).click();
      await expect(page.getByText("Welcome back")).toBeVisible();
      await expect.poll(() => logout).toContain("scope=local");
      await page.reload();
      await expect(page.getByText("Welcome back")).toBeVisible();
    },
  );
}
