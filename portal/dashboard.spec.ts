import { test, expect } from "@playwright/test";
import {
  sampleData,
  overview,
  businessDate,
  change,
} from "./src/dashboard/data";

test("Manila dates, net profit, missing costs and balances", () => {
  const data = sampleData(new Date("2026-12-18T16:00:00Z"));
  expect(data.days[0].date).toBe("2026-12-19");
  expect(businessDate(new Date("2026-12-18T15:59:59Z"))).toBe("2026-12-18");
  data.days[0] = {
    date: "2026-12-19",
    expenses: 15000,
    losses: 2000,
    sales: [
      { receipt: 1, minute: 0, method: "Utang", amount: 30000, cost: 20000 },
      { receipt: 2, minute: 500, method: "GCash", amount: 50000, cost: 30000 },
      { receipt: 3, minute: 700, method: "Cash", amount: 120000, cost: 95000 },
      { receipt: 4, minute: 800, method: "Maya", amount: 10000, cost: null },
    ],
  };
  data.balances = [100, 0, 500];
  data.stock = [
    { name: "Exact", remaining: 4, threshold: 4 },
    { name: "Low", remaining: 2, threshold: 4 },
  ];
  const day = overview(data, 1);
  expect(day.current).toMatchObject({
    sales: 210000,
    profit: 38000,
    missing: 10000,
    count: 4,
  });
  expect(day.outstanding).toBe(600);
  expect(day.customers).toBe(2);
  expect(day.low.map((p) => p.name)).toEqual(["Low"]);
  expect(change(125, 100)).toBe(25);
  expect(change(125, 0)).toBeNull();
  for (const period of [1, 7, 30] as const) {
    const view = overview(data, period);
    expect(view.current.sales).toBe(
      Object.values(view.current.mix).reduce((a, b) => a + b),
    );
    expect(view.current.sales).toBe(
      view.points.reduce((a, b) => a + b.sales, 0),
    );
    expect(view.previous.sales).toBe(
      view.points.reduce((a, b) => a + b.previous, 0),
    );
    expect(view.outstanding).toBe(day.outstanding);
  }
  data.days[0].sales = [];
  expect(overview(data, 1).recent).toEqual([]);
  expect(overview(data, 1).current.profit).toBe(-17000);
});

test("dashboard navigation, filters, chart and store recovery", async ({
  page,
}) => {
  let fail = true;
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
  await page.route("**/rest/v1/stores*", (route) =>
    fail
      ? route.fulfill({ status: 403, json: { message: "test" } })
      : route.fulfill({
          json: [
            {
              store_name: "Juan’s Sari-Sari Store",
              setup_completed_at: "2026-12-01",
            },
          ],
        }),
  );
  await page.goto("/");
  await page.locator("#email").fill("owner@example.com");
  await page.locator("#password").fill("fictional");
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page.getByRole("button", { name: "Try again" })).toBeVisible();
  fail = false;
  await page.getByRole("button", { name: "Try again" }).click();
  await expect(page.getByText("Sample data")).toBeVisible();
  await expect(
    page.getByRole("heading", { name: "Sales overview" }),
  ).toBeVisible();
  await expect(page.getByRole("button", { name: "Customers" })).toBeDisabled();
  const toggle = page.getByRole("button", {
    name: "Toggle Sidebar",
    exact: true,
  });
  await toggle.click();
  await expect(page.locator("[data-state=collapsed]")).toBeVisible();
  await toggle.click();
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 900 });
    await page.evaluate(() => document.fonts.ready);
    await page.waitForTimeout(400); // allow sidebar and responsive chart transitions to settle
    await page.screenshot({
      path: "test-results/overview-" + width + ".png",
      fullPage: true,
    });
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBe(width);
  }
  await toggle.click();
  await expect(page.getByRole("dialog")).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(page.getByRole("dialog")).toBeHidden();
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.locator(".recharts-surface").first().hover();
  await expect(page.locator(".recharts-tooltip-wrapper").first()).toContainText(
    "₱",
  );
  for (const label of ["Today", "Last 30 days"]) {
    await page.getByLabel("Reporting period").click();
    await page.getByRole("option", { name: label }).click();
    await expect(page.getByLabel("Reporting period")).toContainText(label);
  }
  await expect(page.getByText(/in sales missing costs/)).toBeVisible();
});
