import { test, expect } from "@playwright/test";
import { login } from "./sample-owner";
test("profile validation, receipt, theme, navigation and reset", async ({
  page,
}) => {
  await login(page, "Settings");
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  const input = page.getByLabel("Store name");
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 900 });
    await expect(input).toBeVisible();
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    if (width === 1440 || width === 320)
      await page.screenshot({
        path: "test-results/settings-" + width + ".png",
        fullPage: true,
      });
  }
  const original = await input.inputValue();
  await input.fill("    ");
  await expect(button("Apply preview")).toBeDisabled();
  await expect(page.getByRole("alert")).toBeVisible();
  await button("Cancel").click();
  await expect(input).toHaveValue(original);
  await input.fill("  Demo   Store ");
  await button("Apply preview").click();
  await expect(page.locator("header").getByText("Demo Store")).toBeVisible();
  await button("Appearance").click();
  await button("Dark").click();
  await button("Filipino").click();
  await expect(page.getByText("Salamat po!")).toBeVisible();
  await expect(page.locator("html")).toHaveClass(/dark/);
  await expect(page.getByText("Store preview updated")).toBeHidden({
    timeout: 8000,
  });
  await page.screenshot({
    path: "test-results/settings-dark.png",
    fullPage: true,
    animations: "disabled",
  });
  await page.setViewportSize({ width: 1440, height: 900 });
  await button("Dashboard").click();
  await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible();
  await button("Owner menu").click();
  await page.getByRole("menuitem", { name: "Settings" }).click();
  await expect(input).toHaveValue("Demo Store");
  await button("Restore original name").click();
  await expect(input).toHaveValue(original);
  await input.fill("Local demo");
  await button("Apply preview").click();
  await page.reload();
  await expect(input).toHaveValue(original);
  await expect(page.locator("html")).not.toHaveClass(/dark/);
});
test("backup, plan and security simulations stay local, owner sign-out clears theme", async ({
  page,
}) => {
  await login(page, "Settings");
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  const writes: string[] = [];
  page.on("request", (r) => {
    if (!["GET", "HEAD", "OPTIONS"].includes(r.method())) writes.push(r.url());
  });
  await page.setViewportSize({ width: 320, height: 800 });
  await button("Backup").click();
  await button("Simulate backup").click();
  const saved = await page.getByText(/· Manila/).innerText();
  await button("Simulate interruption").click();
  await expect(page.getByText(saved)).toBeVisible();
  await expect(page.getByText(/Changes are pending/)).toBeVisible();
  await button("Retry simulation").click();
  await expect(page.getByText(/Simulation complete/)).toBeVisible();
  await button("Subscription").click();
  await button("Premium").click();
  await expect(page.getByText(/30 daily restore points/)).toBeVisible();
  await button("Security").click();
  const pin = page.getByRole("switch", { name: "App PIN preview" });
  const biometric = page.getByRole("switch", {
    name: "Biometric unlock preview",
  });
  await expect(biometric).toBeDisabled();
  await pin.click();
  await biometric.click();
  await expect(biometric).toBeChecked();
  await pin.click();
  await expect(biometric).not.toBeChecked();
  await expect(biometric).toBeDisabled();
  await button("Appearance").click();
  await button("Dark").click();
  await button("Owner account").click();
  await expect(page.getByText("o•••@example.com")).toBeVisible();
  expect(writes).toEqual([]);
  await button("Sign out of this browser").click();
  await expect(page.locator("#email")).toBeVisible();
  await expect(page.locator("html")).not.toHaveClass(/dark/);
});
