import { test, expect, type Page } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";
import { login } from "./sample-owner";
test.describe.configure({ mode: "parallel" });

async function audit(page: Page, label: string, width: number) {
  await page.evaluate(() => document.fonts.ready);
  await expect
    .poll(() => page.evaluate(() => document.documentElement.scrollWidth))
    .toBeLessThanOrEqual(width);
  const { violations } = await new AxeBuilder({ page })
    .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa"])
    .analyze();
  expect
    .soft(
      violations.map((v) => [v.id, v.nodes[0].html, v.nodes[0].failureSummary]),
      label,
    )
    .toEqual([]);
  await page.screenshot({
    path: "test-results/review-" + label + ".png",
    animations: "disabled",
  });
}
for (const width of [320, 768, 1440]) {
  test("Portal accessibility at " + width + "px", async ({ page }) => {
    test.setTimeout(150000);
    await page.setViewportSize({ width, height: width === 320 ? 568 : 900 });
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.goto("/");
    await expect(page.locator("#email")).toBeVisible();
    await audit(page, "Login-" + width, width);
    await login(page, "Settings");
    if (width === 320) {
      const toggle = page.getByRole("button", { name: "Toggle Sidebar" });
      await toggle.click();
      await audit(page, "Navigation-320", width);
      await expect(
        page.getByRole("button", { name: "Analytics" }),
      ).toBeInViewport({ ratio: 1 });
      await page.getByRole("button", { name: "Close navigation" }).click();
      await expect(page.getByRole("dialog")).toHaveCount(0);
    }
    for (const theme of ["light", "dark"]) {
      if (theme === "dark") {
        await page.getByRole("button", { name: "Appearance" }).click();
        await page.getByRole("button", { name: "Dark", exact: true }).click();
        await page.getByRole("button", { name: "Store profile" }).click();
      }
      for (const name of [
        "Dashboard",
        "Products",
        "Inventory",
        "Customers",
        "Expenses",
        "Sales",
        "Reports",
        "Analytics",
        "Settings",
      ]) {
        if (width < 768)
          await page.getByRole("button", { name: "Toggle Sidebar" }).click();
        await page
          .locator('[data-sidebar="menu-button"]')
          .filter({ hasText: name })
          .click();
        await expect(
          page.getByRole("heading", { name, exact: true }),
        ).toBeVisible();
        await expect(page.getByRole("dialog")).toHaveCount(0);
        await page.mouse.move(0, 0);
        await audit(page, name + "-" + width + "-" + theme, width);
        await expect(page).toHaveTitle(name + " · Sari POS");
      }
    }
  });
}

test("Keyboard navigation, empty results and a payment error on a small phone", async ({
  page,
}) => {
  await page.setViewportSize({ width: 320, height: 568 });
  await login(page, "Customers");
  const skip = page.getByRole("link", { name: "Skip to content" });
  await skip.focus();
  await page.keyboard.press("Enter");
  await expect(page.locator("#page-content")).toBeFocused();
  await page.getByLabel("Search customers").fill("No matches");
  await expect(page.getByText("No matching customers.")).toBeVisible();
  await page.getByText("Clear filters").click();
  await page.getByText("Lina Cruz").click();
  await page.getByText("Record payment").click();
  const amount = page.getByLabel("Amount received");
  await amount.fill("1.234");
  await expect(amount).toHaveAccessibleDescription(/positive amount/);
  await expect(page.getByText("Confirm payment")).toBeDisabled();
  await audit(page, "Payment-error-320", 320);
  await page.keyboard.press("Escape");
  await expect(page.getByRole("dialog")).toHaveCount(0);
});
