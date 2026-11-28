import { test, expect } from "@playwright/test";
import { paste } from "../../support/playwright.js";

test.beforeEach(async ({ page }) => {
  await page.goto("/form/code");
  await page.waitForSelector("#code-default [data-controller~='input-code']");
});

test("a pasted code with spaces keeps every digit", async ({ page }) => {
  const input = page
    .locator("#code-default")
    .getByRole("textbox", { name: "Verification code" });

  await paste(input, "482 913");

  await expect(input).toHaveValue("482913");
});
