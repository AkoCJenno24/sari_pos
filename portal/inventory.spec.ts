import { test, expect, type Page } from "@playwright/test";
import { login } from "./sample-owner";
import { seedCatalog } from "./src/products/catalog";
import { overview, sampleData } from "./src/dashboard/data";
import {
  createLedger,
  adjust,
  stocks,
  preview,
  newLine,
  receive,
  applyMovements,
  payments,
  type Ledger,
} from "./src/inventory/ledger";

const date = new Date("2026-12-18T17:00:00Z"),
  at = date.getTime();
function daily(state: Ledger) {
  const data = sampleData(date);
  applyMovements(data.days, state.moves);
  return overview(data, 1).current;
}
test("purchase valuation, pack conversion, cash movement and atomic validation", () => {
  const original = createLedger(at, [
    { ...seedCatalog()[0], remaining: 4, cost: 1000 },
    ...seedCatalog().slice(1),
  ]);
  const [a, b, c] = stocks(original);
  const line = { ...newLine(a), quantity: "6", cost: "15" };
  expect(preview(a, line)).toMatchObject({
    after: 10,
    average: 1300,
    latest: 1500,
    increased: true,
    price: 1300,
  });
  const lines = [
    {
      ...line,
      quantity: "2",
      unit: "Box" as const,
      factor: "24",
      cost: "240",
      price: "17",
    },
    { ...newLine(b), quantity: "12", cost: "15" },
    { ...newLine(c), unit: "Case" as const, factor: "12", cost: "360" },
  ];
  const before = daily(original);
  for (const method of payments) {
    const next = receive(original, lines, "", method, at);
    expect(next.moves[0].purchase?.total).toBe(102000);
    expect(next.moves[0].purchase).toBe(next.moves[2].purchase);
    expect(next.items[0].remaining).toBe(52);
    expect(next.items[0].price).toBe(1300);
    expect(daily(next)).toEqual({
      ...before,
      drawerMovement: before.drawerMovement - (method === "Cash" ? 102000 : 0),
    });
  }
  expect(() =>
    receive(original, [line, { ...lines[1], quantity: "1.5" }], "", "Cash", at),
  ).toThrow();
  expect(original.items[0].remaining).toBe(4);
  expect(() => receive(original, [line, line], "", "Cash", at)).toThrow();
  expect(() => preview(a, { ...line, cost: "90071992547409.91" })).toThrow();
});

test("centavo conservation and unknown adjustments", () => {
  let state = createLedger(at, [{ ...seedCatalog()[0], remaining: 0 }]);
  const id = state.items[0].id;
  state = receive(
    state,
    [
      {
        ...newLine(stocks(state)[0]),
        quantity: "12",
        total: true,
        cost: "100",
      },
    ],
    "",
    "GCash",
    at,
  );
  const profit = daily(state).profit;
  let losses = 0;
  for (const [kind, quantity] of [
    ["Expired", "3"],
    ["Damaged", "4"],
    ["Missing", "5"],
  ] as const) {
    state = adjust(state, id, kind, quantity, "", at);
    losses -= state.moves[0].value!;
    expect(losses + stocks(state)[0].value!).toBe(10000);
    expect(daily(state).profit).toBe(profit - losses);
  }
  expect(losses).toBe(10000);
  expect(() => adjust(state, id, "Missing", "1", "", at)).toThrow();
  expect(() => adjust(state, id, "Count correction", "0", "", at)).toThrow();
  state = adjust(state, id, "Count correction", "2", "", at);
  expect(stocks(state)[0].value).toBeNull();
  expect(daily(state).profit).toBe(profit - losses);
  expect(daily(adjust(state, id, "Expired", "1", "", at)).unknownLoss).toBe(
    true,
  );
});

async function choose(page: Page, label: string, value: string) {
  await page.getByLabel(label, { exact: true }).click();
  await page.getByRole("option", { name: value, exact: true }).click();
}
test("inventory views, filters, paging and mobile tracking", async ({
  page,
}) => {
  await login(page, "Inventory");
  for (const width of [1440, 1024, 768, 375, 320]) {
    await page.setViewportSize({ width, height: 900 });
    await page.waitForTimeout(250);
    await page.screenshot({ path: "test-results/inventory-" + width + ".png" });
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBe(width);
  }
  await page.getByRole("button", { name: "Product", exact: true }).click();
  await expect(page.getByRole("row").nth(1)).toContainText("Beef noodles");
  await page.getByLabel("Search inventory").fill("4800000001000");
  await expect(page.getByText("Showing 1–1 of 1")).toBeVisible();
  await page.getByLabel("Search inventory").clear();
  await page.getByRole("button", { name: "Next page" }).click();
  await expect(page.getByText("Showing 13–24 of 24")).toBeVisible();
  await page
    .getByRole("button", { name: /Low stock/ })
    .first()
    .click();
  await expect(page.getByText("Showing 1–5 of 5")).toBeVisible();
  await choose(page, "Stock status", "Untracked");
  await page.getByRole("button", { name: "Actions for Milk crackers" }).click();
  await page.getByRole("menuitem", { name: "Enable tracking" }).click();
  await page.getByLabel("Opening quantity").fill("8");
  await page
    .getByRole("dialog")
    .getByRole("button", { name: "Enable tracking" })
    .click();
  await expect(page.getByText("Showing 1–1 of 1")).toBeVisible();
  await page.getByRole("tab", { name: "Movement history" }).click();
  await expect(page.getByRole("row").nth(1)).toContainText("Milk crackers");
  await expect(page.getByText("Tracking enabled", { exact: true })).toBeHidden({
    timeout: 7000,
  });
  await page.screenshot({ path: "test-results/movements.png" });
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(
    320,
  );
  await page.reload();
  await expect(page.getByText("2 untracked")).toBeVisible();
});
test("multi-product review, warning, history and product synchronization", async ({
  page,
}) => {
  await login(page, "Inventory");
  await page
    .getByRole("button", { name: "Receive stock", exact: true })
    .click();
  const dialog = page.getByRole("dialog");
  await dialog.getByLabel("Supplier").fill("Test supplier");
  await choose(page, "Payment method", "Maya");
  const find = dialog.getByLabel("Find product");
  await find.fill("coffee");
  await page.getByRole("option", { name: /Instant coffee/ }).click();
  await choose(page, "Unit", "Box");
  await dialog.getByLabel("Pieces per box").fill("24");
  await dialog.getByLabel("Quantity").fill("2");
  await dialog.getByLabel("Cost (₱)").fill("240");
  await find.fill("4800000001001");
  await page.getByRole("option", { name: /Bottled water/ }).click();
  await dialog.getByLabel("Cost (₱)").last().fill("10");
  await page.screenshot({ path: "test-results/receive.png" });
  await dialog.getByRole("button", { name: "Review purchase" }).click();
  await expect(dialog.getByText("Supplier cost increased")).toBeVisible();
  await page.setViewportSize({ width: 320, height: 700 });
  await dialog.getByLabel("New selling price").fill("17");
  await page.screenshot({ path: "test-results/review.png" });
  await expect(dialog).toHaveCSS("width", "320px");
  expect(await dialog.evaluate((el) => el.scrollWidth <= el.clientWidth)).toBe(
    true,
  );
  await page.setViewportSize({ width: 1440, height: 900 });
  await dialog.getByRole("button", { name: "Confirm purchase" }).click();
  await page
    .getByRole("button", { name: "Instant coffee 3-in-1", exact: true })
    .click();
  await page.getByRole("row").nth(1).click();
  await expect(dialog.getByText("Test supplier")).toBeVisible();
  await expect(dialog.getByText("₱490.00")).toBeVisible();
  await page.keyboard.press("Escape");
  await page.getByRole("button", { name: "Products", exact: true }).click();
  await page
    .getByRole("button", { name: "View Instant coffee 3-in-1" })
    .click();
  await expect(dialog.getByText("₱17.00")).toBeVisible();
  await expect(dialog.getByText("50", { exact: true })).toBeVisible();
});
test("loss validation, cancel and history filters", async ({ page }) => {
  await login(page, "Inventory");
  await page.getByRole("button", { name: "Adjust stock" }).click();
  await page.getByLabel("Find product").fill("soap");
  await page.getByRole("option", { name: /Laundry soap/ }).click();
  await choose(page, "Reason", "Damaged");
  await page.getByLabel("Pieces lost").fill("5");
  await expect(page.getByRole("alert")).toContainText("exceeds");
  await page.getByLabel("Pieces lost").fill("2");
  await page.getByLabel("Notes").fill("Wet packaging");
  await expect(page.getByText("Inventory loss ₱36.00")).toBeVisible();
  await page.getByRole("button", { name: "Confirm adjustment" }).click();
  await page.getByRole("tab", { name: "Movement history" }).click();
  await choose(page, "Movement type", "Damaged");
  await expect(page.getByText("Showing 1–1 of 1")).toBeVisible();
  await page.getByLabel("To", { exact: true }).fill("2020-01-01");
  await expect(page.getByText(/No movements/)).toBeVisible();
  await page.getByRole("tab", { name: "Stock overview" }).click();
  await page.getByLabel("Actions for Laundry soap").click();
  await page.getByRole("menuitem", { name: "Receive stock" }).click();
  await page.getByLabel("Cost (₱)").fill("25");
  await page.getByRole("button", { name: "Cancel" }).click();
  await page.getByRole("button", { name: "Discard" }).click();
  await expect(
    page.getByRole("row").filter({ hasText: "Laundry soap" }),
  ).toContainText("1Min");
});
