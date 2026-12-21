import { test, expect } from "@playwright/test";
import { login } from "./sample-owner";
import {
  seedAccounts,
  collection,
  applyAccounts,
  balance,
} from "./src/customers/accounts";
import { sampleData, overview, pesos } from "./src/dashboard/data";

test("cash change and digital excess never create sales or negative balances", () => {
  const now = new Date("2026-12-21T03:00Z");
  for (const method of ["Cash", "GCash", "Maya"] as const) {
    const data = sampleData(now),
      accounts = seedAccounts(now),
      a = accounts[0];
    const before = overview(data, 1);
    const entry = collection(balance(a), 30001, method, now.getTime());
    expect(entry.extra).toBe(2501);
    a.history.unshift(entry);
    applyAccounts(data, accounts);
    expect(overview(data, 1)).toMatchObject({
      outstanding: before.outstanding - 27500,
      customers: 11,
      current: {
        ...before.current,
        drawerMovement:
          before.current.drawerMovement + (method === "Cash" ? 27500 : 0),
      },
    });
  }
});
test("directory, partial collection, digital refund and reset", async ({
  page,
}) => {
  await login(page, "Customers");
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 700 });
    await expect(page.getByText("Lina Cruz")).toBeVisible();
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    if (width === 1440 || width === 320)
      await page.screenshot({
        path: "test-results/customers-" + width + ".png",
      });
  }
  await page.getByLabel("Search customers").fill("lina");
  await page.getByText("Lina Cruz").click();
  await button("Record payment").click();
  const amount = page.getByLabel("Amount received");
  await amount.fill("25.001");
  await expect(button("Confirm payment")).toBeDisabled();
  await amount.fill("25.01");
  await button("Confirm payment").click();
  await expect(
    page.getByRole("dialog").getByText(pesos(24999), { exact: true }),
  ).toBeVisible();
  await button("Record payment").click();
  await button("Maya").click();
  await amount.fill("250");
  await button("Confirm payment").click();
  await button("Mark refund settled").click();
  await expect(page.getByText(/Refund settled/)).toBeVisible();
  await page.keyboard.press("Escape");
  await button("Settled").click();
  await expect(page.getByText("Lina Cruz")).toBeVisible();
  await page.setViewportSize({ width: 1280, height: 800 });
  await button("Dashboard").click();
  await expect(page.getByText("11 customers with balances")).toBeVisible();
  await page.reload();
  await expect(page.getByText("12 customers with balances")).toBeVisible();
});
test("fictional nicknames, duplicates and edits", async ({ page }) => {
  await login(page, "Customers");
  await page.getByText("Add customer").click();
  const nickname = page.getByLabel("Nickname");
  await nickname.fill(" lina  CRUZ ");
  await expect(page.getByText("Save customer")).toBeDisabled();
  await nickname.fill("Demo");
  await page.getByText("Save customer").click();
  await page.getByText("Edit customer").click();
  await nickname.fill("Demo Two");
  await page.getByText("Save customer").click();
  await expect(page.getByRole("heading", { name: "Demo Two" })).toBeVisible();
});
