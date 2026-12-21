import { test, expect } from "@playwright/test";
import { login } from "./sample-owner";
import { rangeFor, buildReports, csvPreview } from "./src/reports/model";
import { sessionData } from "./src/dashboard/session";
import { seedAccounts, collection } from "./src/customers/accounts";
import { seedExpenses, addExpense } from "./src/expenses/records";
import { createLedger } from "./src/inventory/ledger";
import { overview, businessDate, pesos } from "./src/dashboard/data";

function fixture(iso = "2027-01-14T16:01:00Z") {
  const now = new Date(iso);
  return {
    snapshot: now.getTime(),
    accounts: seedAccounts(now),
    expenses: seedExpenses(now),
    ledger: createLedger(now.getTime()),
  };
}
test("Manila presets, free calendar cutoff and full two-month coverage", () => {
  const input = fixture(),
    today = "2027-01-15";
  expect(rangeFor(today, "This week").start).toBe("2027-01-11");
  expect(rangeFor(today, "Last month")).toEqual({
    start: "2026-12-01",
    end: "2026-12-31",
  });
  const result = buildReports(input, { start: "2026-11-30", end: today })!;
  expect(result.clamped).toBe(true);
  expect(result.reports[0].rows).toHaveLength(46);
  expect(csvPreview(result.reports[0], result.start)).not.toContain(
    "2026-11-30",
  );
  expect(
    buildReports(input, { start: "2026-11-29", end: "2026-11-30" }),
  ).toBeNull();
  expect(buildReports(input, { start: today, end: "2027-01-14" })).toBeNull();
  expect(
    buildReports(fixture("2027-08-31T03:00Z"), {
      start: "2027-07-01",
      end: "2027-08-31",
    })!.reports[0].rows,
  ).toHaveLength(62);
});
test("session collections, expenses, product sales and profit reconcile with Dashboard", () => {
  const input = fixture();
  input.accounts[0].history.unshift(
    collection(27500, 5000, "Cash", input.snapshot),
  );
  input.expenses = addExpense(
    input.expenses,
    "40.25",
    "Utilities",
    "GCash",
    "",
    input.snapshot,
  );
  const sample = sessionData(input);
  for (const n of [1, 7, 30] as const) {
    const { current, outstanding } = overview(sample, n);
    const { reports } = buildReports(
      input,
      rangeFor(sample.days[0].date, n === 1 ? "Today" : "Last " + n + " days"),
    )!;
    expect(reports.map((r) => r.total).slice(0, 7)).toEqual([
      current.sales,
      current.profit,
      current.sales,
      current.expenses,
      outstanding,
      current.drawerMovement,
      current.sales,
    ]);
    for (const index of [0, 3, 4, 5, 6, 7])
      expect(reports[index].rows.reduce((s, r) => s + (r[1] ?? 0), 0)).toBe(
        reports[index].total,
      );
    if (n === 30)
      expect(csvPreview(reports[1], "period")).toContain(
        pesos(current.missing),
      );
  }
});
test("all eight responsive reports and both export previews", async ({
  page,
}) => {
  await login(page, "Reports");
  const nav = page.getByRole("navigation", { name: "Report types" });
  const details = page.getByRole("region", { name: "Report details" });
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 850 });
    await expect(details).toBeVisible();
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    if (width === 1440 || width === 320)
      await page.screenshot({ path: "test-results/reports-" + width + ".png" });
  }
  await expect(nav.getByRole("button")).toHaveCount(8);
  for (const b of await nav.getByRole("button").all()) {
    await b.click();
    await expect(details.getByRole("heading")).toHaveText(
      (await b.innerText()).trim(),
    );
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(320);
  }
  await nav.getByText("Profit & loss").click();
  await page.getByLabel("Report period").selectOption("Last 30 days");
  await expect(details).toContainText("sales missing costs");
  await button("Export preview").click();
  const dialog = page.getByRole("dialog");
  await expect(dialog).toContainText("sales missing costs");
  await page.screenshot({
    path: "test-results/reports-preview.png",
    animations: "disabled",
  });
  await button("CSV").click();
  await expect(dialog.locator("pre")).toContainText("sales missing costs");
  await page.keyboard.press("Escape");
  await page.getByLabel("Report period").selectOption("Custom");
  await page.getByLabel("Start date").fill("");
  await expect(button("Export preview")).toBeDisabled();
  await page.getByLabel("Start date").fill(businessDate(new Date()));
  await expect(details).toBeVisible();
  await expect(details).not.toContainText("sales missing costs");
});
