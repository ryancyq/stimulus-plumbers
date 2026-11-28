import { test, expect } from "@playwright/test";
import { paste } from "../../support/playwright.js";

test.beforeEach(async ({ page }) => {
  await page.goto("/form/credit_card");
  await page.waitForSelector(
    "#credit-card-default [data-controller~='input-formatter']",
  );
});

test("a pasted card number longer than its formatted length keeps every digit", async ({
  page,
}) => {
  const input = page
    .locator("#credit-card-default")
    .getByRole("textbox", { name: "Card number" });

  await paste(input, "4242 - 4242 - 4242 - 4242");

  await expect(input).toHaveValue("4242 4242 4242 4242");
});
