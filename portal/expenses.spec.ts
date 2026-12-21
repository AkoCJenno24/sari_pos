import { test, expect } from "@playwright/test";
import { login } from "./sample-owner";
import {
  seedExpenses,
  addExpense,
  correctExpense,
  applyExpenses,
  summary,
  type Expense,
} from "./src/expenses/records";
import { sampleData, overview, pesos } from "./src/dashboard/data";
test("expenses affect operating profit, cash only affects drawer, corrections retain originals", () => {
  const now = new Date("2026-12-21T03:00:00Z"),
    at = now.getTime();
  const data = sampleData(now);
  const before = overview(data, 7).current;
  let rows = seedExpenses(now);
  applyExpenses(data.days, rows);
  expect(overview(data, 7).current).toEqual(before);
  for (const raw of ["", "0", "-1", "1.002", "3e4"])
    expect(() => addExpense(rows, raw, "Other", "Cash", "", at)).toThrow();
  expect(() => addExpense(rows, "1", "", "Cash", "", at)).toThrow();
  rows = addExpense(rows, "30", "Transport", "Cash", "", at);
  rows = addExpense(rows, "40", "Utilities", "GCash", "", at);
  applyExpenses(data.days, rows);
  expect(overview(data, 7).current).toEqual({
    ...before,
    expenses: before.expenses + 7000,
    profit: before.profit - 7000,
    drawerMovement: before.drawerMovement - 3000,
  });
  const id = rows[1].id;
  expect(() => correctExpense(rows, id, "", "", at)).toThrow();
  rows = correctExpense(rows, id, "Wrong amount", "", at);
  expect(() => correctExpense(rows, id, "Wrong amount", "", at)).toThrow();
  applyExpenses(data.days, rows);
  expect(overview(data, 7).current.drawerMovement).toBe(before.drawerMovement);
  const entries: Expense[] = addExpense(
    rows.slice(0, 2),
    "10.01",
    "Other",
    "Maya",
    "",
    at,
  );
  expect(summary(entries)).toMatchObject({
    total: 5001,
    digital: 5001,
    cash: 0,
    count: 2,
  });
});
test("responsive expense history, add and cancel, filters, reversal and replacement", async ({
  page,
}) => {
  await login(page, "Expenses");
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 800 });
    await expect(page.getByText("Expense history")).toBeVisible();
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    if (width === 320 || width === 1440)
      await page.screenshot({
        path: "test-results/expenses-" + width + ".png",
      });
  }
  await button("Spending by category").click();
  await page.locator("#category-chart button").first().click();
  await expect(page.getByLabel("Filter category")).not.toHaveValue("");
  await button("Spending by category").click();
  await button("Add expense").click();
  const dialog = page.getByRole("dialog");
  await expect(button("Cash")).toHaveAttribute("aria-pressed", "true");
  const amount = page.getByLabel("Amount (₱)");
  await amount.fill("0.001");
  await expect(button("Save expense")).toBeDisabled();
  await amount.fill("41.25");
  await expect(button("Save expense")).toBeDisabled();
  await dialog.getByText("Utilities").click();
  await button("Maya").click();
  await page.getByLabel("Notes (optional)").fill("Sample light bill");
  await page.screenshot({ path: "test-results/expenses-form.png" });
  await button("Save expense").click();
  await page.getByLabel("Expense period").selectOption("Today");
  await page.getByLabel("Filter payment").selectOption("Maya");
  await page.getByLabel("Search expenses").fill("light");
  const row = page.getByRole("button", { name: /Sample light bill/ });
  await row.click();
  await button("Correct expense").click();
  await expect(button("Confirm correction")).toBeDisabled();
  await button("Wrong amount").click();
  await button("Cancel").click();
  await row.click();
  await button("Correct expense").click();
  await button("Wrong amount").click();
  await page.getByLabel("Correction notes").fill("Receipt checked");
  await button("Confirm correction").click();
  await expect(row).toContainText("Corrected");
  await row.click();
  await expect(dialog).toContainText("Receipt checked");
  await button("Add similar expense").click();
  await amount.fill("12.75");
  await button("Save expense").click();
  await expect(page.getByText(pesos(1275)).first()).toBeVisible();
  await page.reload();
  await expect(page.getByText("Expense history")).toBeVisible();
  await expect(row).toHaveCount(0);
});
test("dashboard reflects cash spending across navigation", async ({ page }) => {
  await login(page, "Expenses");
  await page.getByText("Add expense").click();
  await page.getByLabel("Amount (₱)").fill("30");
  await page.getByRole("dialog").getByText("Rent").click();
  await page.getByText("Save expense").click();
  await page.getByRole("button", { name: "Dashboard", exact: true }).click();
  const before = overview(sampleData(new Date()), 7).current;
  await expect(
    page.getByText(pesos(before.expenses + 3000), { exact: true }),
  ).toBeVisible();
  await expect(
    page.getByText("Cash movement " + pesos(before.drawerMovement - 3000)),
  ).toBeVisible();
  await page.getByRole("button", { name: "Expenses", exact: true }).click();
  await expect(
    page.getByRole("button", { name: /Rent.*30.00/ }).first(),
  ).toBeVisible();
});
