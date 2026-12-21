import { test, expect } from "@playwright/test";
import { login } from "./sample-owner";
import { gross, historyRows, totals } from "./src/sales/history";
import { sampleData, overview, pesos } from "./src/dashboard/data";

test("every original basket and adjustment reconciles with dashboard net sales", () => {
  const now = new Date("2026-12-21T16:00:00Z");
  const rows = historyRows(now.getTime(), 60);
  expect(rows[0].date).toBe("2026-12-22");
  expect(new Set(rows.map((r) => r.receipt)).size).toBe(rows.length);
  for (const r of rows) {
    expect(gross(r) - r.adjustments.reduce((n, a) => n + a.amount, 0)).toBe(
      r.net,
    );
  }
  for (const period of [1, 7, 30] as const) {
    const t = totals(historyRows(now.getTime(), period));
    expect(t.net).toBe(overview(sampleData(now), period).current.sales);
    expect(t.original - t.refunds - t.voids).toBe(t.net);
    expect(t.refunds).toBe(period === 1 ? 1300 : 5200);
    expect(t.voids).toBe(period === 1 ? 0 : 15000);
  }
});
test("responsive sales, paging, return and void details, combined filters", async ({
  page,
}) => {
  await login(page, "Sales");
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 800 });
    await expect(page.getByText("Transaction history")).toBeVisible();
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    if (width === 1440 || width === 320)
      await page.screenshot({ path: "test-results/sales-" + width + ".png" });
  }
  await page.getByLabel("Next page").click();
  await expect(page.getByText(/Page 2 of/)).toBeVisible();
  const search = page.getByLabel("Search receipts");
  await search.fill("coffee");
  await page.getByLabel("Payment method").selectOption("Cash");
  const status = page.getByLabel("Sale status");
  await status.selectOption("Returned");
  await page.getByText("#3198").click();
  const dialog = page.getByRole("dialog");
  await expect(dialog).toContainText("2 damaged coffees");
  await expect(dialog).toContainText(pesos(3900));
  await page.screenshot({
    path: "test-results/sales-receipt.png",
    animations: "disabled",
  });
  await page.keyboard.press("Escape");
  await status.selectOption("Voided");
  await page.getByText("Clear filters").click();
  await search.fill("#3199");
  await page.getByText("#3199").click();
  await expect(dialog).toContainText("Wrong quantity entered");
  await page.keyboard.press("Escape");
  await search.fill("3217");
  await page.getByText("#3217").click();
  await expect(dialog).toContainText("Partial return");
  await expect(dialog).toContainText("1 coffee returned to stock");
});
test("dashboard link carries its sales period and receipt totals", async ({
  page,
}) => {
  await login(page, "Sales");
  await page.getByRole("button", { name: "Dashboard", exact: true }).click();
  await page.getByLabel("Reporting period").click();
  await page.getByRole("option", { name: "Today" }).click();
  await page.getByRole("button", { name: /View sales/ }).click();
  await expect(page.getByLabel("Sales period")).toHaveValue("1");
  await expect(
    page.getByText(pesos(overview(sampleData(new Date()), 1).current.sales), {
      exact: true,
    }),
  ).toBeVisible();
  await page.getByLabel("Payment method").selectOption("Utang");
  await expect(
    page.getByRole("button", { name: /Utang.*On credit/ }),
  ).toHaveCount(2);
});
