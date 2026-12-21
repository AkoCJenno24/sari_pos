import { test, expect } from "@playwright/test";
import { login } from "./sample-owner";
import { analytics, averageSale } from "./src/analytics/model";
import { sessionData } from "./src/dashboard/session";
import { overview, businessDate } from "./src/dashboard/data";
import { seedAccounts } from "./src/customers/accounts";
import { createLedger } from "./src/inventory/ledger";
import { seedExpenses, addExpense } from "./src/expenses/records";
import { buildReports, rangeFor } from "./src/reports/model";
test("hourly, daily, payments and product totals agree with Reports and Dashboard", () => {
  const now = new Date("2026-12-21T04:00:00Z"),
    snapshot = now.getTime();
  const input = {
    snapshot,
    accounts: seedAccounts(now),
    ledger: createLedger(snapshot),
    expenses: addExpense(
      seedExpenses(now),
      "30.15",
      "Rent",
      "Cash",
      "",
      snapshot,
    ),
  };
  const data = sessionData(input);
  for (const period of [1, 7, 30] as const) {
    const a = analytics(data, period);
    const reports = buildReports(
      input,
      rangeFor(
        businessDate(now),
        period === 1 ? "Today" : "Last " + period + " days",
      ),
    )!.reports;
    expect(a.current).toEqual(overview(data, period).current);
    expect(a.daily.reduce((s, d) => s + d.profit, 0)).toBe(reports[1].total);
    expect(a.daily.reduce((s, d) => s + d.previousProfit, 0)).toBe(
      a.previous.profit,
    );
    expect(a.hours.reduce((s, h) => s + h.count, 0)).toBe(a.current.count);
    expect(a.hours.reduce((s, h) => s + h.sales, 0)).toBe(reports[0].total);
    expect(a.peak.count).toBe(Math.max(...a.hours.map((h) => h.count)));
    expect(a.mix.reduce((s, m) => s + m.share, 0)).toBeCloseTo(1);
    expect(a.products.reduce((s, p) => s + p.value, 0)).toBe(reports[6].total);
    expect(a.current.missing > 0).toBe(period === 30);
    expect(averageSale(a.current)).toBe(
      Math.round(a.current.sales / a.current.count),
    );
  }
  data.days[0].sales = [];
  const empty = analytics(data, 1);
  expect(averageSale(empty.current)).toBe(0);
  expect(empty.mix.every((m) => m.share === 0)).toBe(true);
});
test("responsive charts, profit warning, hour selector, product sorting and shared period", async ({
  page,
}) => {
  await login(page, "Analytics");
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  const bars = page.locator(".recharts-bar-rectangle path");
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 880 });
    await page.mouse.move(0, 0);
    await expect(bars.first()).toBeVisible();
    await expect
      .poll(() =>
        page.locator(".recharts-wrapper").evaluate((el) => el.clientWidth),
      )
      .toBeLessThanOrEqual(width - 64);
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    if (width === 1440 || width === 320)
      await page.screenshot({
        path: "test-results/analytics-" + width + ".png",
        fullPage: true,
        animations: "disabled",
      });
  }
  await button("Profit").click();
  await expect(page.getByLabel("Daily operating profit")).toBeVisible();
  await page.getByLabel("Analytics period").selectOption("30");
  await expect(page.getByText(/Profit is incomplete/)).toBeVisible();
  await page.getByLabel("Inspect selling hour").selectOption("8");
  await expect(page.getByRole("button", { name: /^8am,/ })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await button("Revenue").click();
  await expect(button("Revenue")).toHaveAttribute("aria-pressed", "true");
  await page.getByText(/View all .* products/).click();
  await button("Show top 5").click();
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.getByLabel("Analytics period").selectOption("1");
  await expect(page.getByText(/Profit is incomplete/)).toHaveCount(0);
  await bars.first().hover();
  await expect(page.locator(".recharts-tooltip-wrapper")).toBeVisible();
  await button("Dashboard").click();
  await expect(page.getByLabel("Reporting period")).toContainText("Today");
});
