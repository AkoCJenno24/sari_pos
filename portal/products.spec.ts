import { login } from "./sample-owner";
import { test, expect } from "@playwright/test";
import {
  seedCatalog,
  validate,
  draftFor,
  stockLabel,
  parseAmount,
  findProducts,
  dashboardStock,
} from "./src/products/catalog";

test("catalog values, identity and stock rules", () => {
  const items = seedCatalog();
  expect(parseAmount("12.30")).toBe(1230);
  for (const bad of ["1.123", "-5", "0", "1e3", "90071992547409.92"])
    expect(parseAmount(bad)).toBeNull();
  const a = items[0];
  expect(
    validate({ ...draftFor(a), name: "  " + a.name.toUpperCase() }, items)
      .errors,
  ).toMatchObject({ name: expect.any(String), barcode: expect.any(String) });
  expect(
    validate({ ...draftFor(a), opening: "8", cost: "1" }, items, a).product,
  ).toEqual(a);
  expect(
    validate({ ...draftFor(a), opening: "0.2", threshold: "-1" }, items).errors,
  ).toMatchObject({
    opening: expect.any(String),
    threshold: expect.any(String),
  });
  expect(stockLabel({ ...a, remaining: a.threshold })).toBe("In stock");
  expect(stockLabel({ ...a, remaining: -1 })).toBe("Out of stock");
  expect(stockLabel({ ...a, remaining: null })).toBe("Untracked");
  expect(dashboardStock(items).some((p) => p.name === "Iced tea")).toBe(false);
  expect(findProducts(items, "Favorites", a.barcode, "Coffee", "name")).toEqual(
    [a],
  );
});

test("responsive views, pagination, favorites and search", async ({ page }) => {
  await login(page);
  const button = (name: string) =>
    page.getByRole("button", { name, exact: true });
  for (const mode of ["Grid", "Table"]) {
    await button(mode + " view").click();
    for (const width of [1440, 1024, 768, 375, 320]) {
      await page.setViewportSize({ width, height: 900 });
      await page.evaluate(() => document.fonts.ready);
      await page.waitForTimeout(250);
      await page.mouse.move(0, 0);
      await page.screenshot({
        path: "test-results/products-" + mode + "-" + width + ".png",
      });
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBe(width);
    }
  }
  await button("Next page").click();
  await button("Grid view").click();
  await expect(page.getByText("Showing 13–24 of 24")).toBeVisible();
  await page.getByLabel("Search products").fill("4800000001000");
  await expect(button("View Instant coffee 3-in-1")).toBeVisible();
  await button("Favorite Instant coffee 3-in-1").click();
  await page.getByRole("tab", { name: /Favorites/ }).click();
  await expect(page.getByText("No matching products")).toBeVisible();
  await button("Clear filters").click();
  await page.getByLabel("Filter category").click();
  await page.getByRole("option", { name: "Coffee" }).click();
  await page.getByLabel("Sort products").click();
  await page.getByRole("option", { name: "Price low to high" }).click();
  await expect(
    page.getByRole("button", { name: /^View / }).first(),
  ).toHaveAccessibleName("View Black coffee");
  await button("Table view").click();
  await expect(page.getByRole("row")).toHaveCount(3);
});

test("create, image, cost, edit and shared dashboard stock", async ({
  page,
}) => {
  await login(page);
  const dialog = page.getByRole("dialog");
  await page.getByRole("button", { name: "Add product" }).click();
  await dialog.getByLabel("Product name").fill("Mango juice");
  await dialog.getByLabel("Selling price").fill("32.50");
  await dialog.getByLabel("Unit cost").fill("25");
  await expect(dialog.getByText("₱7.50")).toBeVisible();
  await dialog.locator("input[type=file]").setInputFiles({
    name: "sample.png",
    mimeType: "image/png",
    buffer: await page.screenshot(),
  });
  await expect(dialog.locator("img")).toBeVisible();
  await dialog.getByRole("button", { name: "Remove image" }).click();
  await dialog.getByRole("switch", { name: "Track stock" }).click();
  await dialog.getByLabel("Low-stock threshold").fill("10");
  await page.waitForTimeout(250);
  await page.screenshot({ path: "test-results/product-form.png" });
  await dialog.getByRole("button", { name: "Add product" }).click();
  await expect(dialog.getByText(/Enter a whole number/)).toBeVisible();
  await dialog.getByLabel("Opening quantity").fill("2");
  await dialog.getByRole("button", { name: "Add product" }).click();
  await page.getByRole("button", { name: "View Mango juice" }).click();
  await dialog.getByRole("button", { name: "Edit product" }).click();
  await expect(dialog.getByLabel("On hand")).not.toBeEditable();
  await dialog.getByLabel("Product name").fill("Mango nectar");
  await dialog.getByRole("button", { name: "Save changes" }).click();
  await page.getByRole("button", { name: "Dashboard", exact: true }).click();
  await expect(page.getByText("Mango nectar", { exact: true })).toBeVisible();
  await page.goBack();
  await expect(
    page.getByRole("button", { name: "View Mango nectar" }),
  ).toBeVisible();
  await page.reload();
  await expect(page.getByText("Showing 1–12 of 24")).toBeVisible();
});

test("product history, archive, restore, delete confirmation and sign out", async ({
  page,
}) => {
  await login(page);
  const action = (name: string) =>
    page.getByRole("button", { name: "Actions for " + name }).click();
  const item = (name: string) =>
    page.getByRole("menuitem", { name, exact: true });
  await action("Laundry soap");
  await expect(item("Archive")).toBeDisabled();
  await expect(item("Delete")).toBeDisabled();
  await page.keyboard.press("Escape");
  await expect(page.getByRole("menu")).toBeHidden();
  await action("Pancit canton");
  await item("Archive").click();
  await page
    .getByRole("alertdialog")
    .getByText("Archive", { exact: true })
    .click();
  await page.getByRole("tab", { name: /Archived/ }).click();
  await action("Pancit canton");
  await item("Restore").click();
  await page.getByRole("tab", { name: /All products/ }).click();
  await action("Milk crackers");
  await item("Delete").click();
  await page
    .getByRole("alertdialog")
    .getByText("Delete", { exact: true })
    .click();
  await expect(page.getByText("Showing 1–12 of 23")).toBeVisible();
  await page.getByLabel("Owner menu").click();
  await item("Sign out").click();
  await expect(page.getByText("Welcome back")).toBeVisible();
  await page.locator("#email").fill("owner@example.com");
  await page.locator("#password").fill("fictional");
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page.getByText("Showing 1–12 of 24")).toBeVisible();
});

test("phone editor guards duplicate entries and unsaved edits", async ({
  page,
}) => {
  await page.setViewportSize({ width: 320, height: 640 });
  await login(page);
  await page.getByRole("button", { name: "Add product" }).click();
  const form = page.getByRole("dialog");
  await form.getByLabel("Product name").fill(" Laundry soap ");
  await form.getByLabel("Selling price").fill("1.234");
  await form.getByLabel("Barcode").fill("4800000001000");
  await form.getByRole("button", { name: "Add product" }).click();
  await expect(form.getByRole("alert")).toHaveCount(3);
  await expect(form).toHaveCSS("width", "320px");
  await form.getByRole("button", { name: "Cancel" }).click();
  await page
    .getByRole("alertdialog")
    .getByRole("button", { name: "Cancel" })
    .click();
  await expect(form.getByLabel("Barcode")).toHaveValue("4800000001000");
  await form.getByRole("button", { name: "Cancel" }).click();
  await page
    .getByRole("alertdialog")
    .getByRole("button", { name: "Discard" })
    .click();
  await expect(form).toBeHidden();
  await page.getByRole("button", { name: "Toggle Sidebar" }).click();
  await page.getByRole("button", { name: "Dashboard", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Dashboard" })).toBeVisible();
});
