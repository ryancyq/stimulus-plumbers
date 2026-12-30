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

test("clicking a cell puts the caret before it", async ({ page }) => {
  const section = page.locator("#code-default");
  const input = section.getByRole("textbox", { name: "Verification code" });
  const cells = section.locator("[data-input-code-target='cell']");

  await input.fill("482913");
  const cell = await cells.nth(2).boundingBox();
  await page.mouse.click(cell.x + cell.width / 2, cell.y + cell.height / 2);

  await expect(cells.nth(2)).toHaveAttribute("data-caret", "");
});

test.describe("label click", () => {
  test.skip(
    ({ browserName }) => browserName === "firefox",
    "Firefox selects the whole value when its label is clicked.",
  );

  test("clicking the label keeps the caret after the value", async ({
    page,
  }) => {
    const section = page.locator("#code-default");
    const input = section.getByRole("textbox", { name: "Verification code" });
    const cells = section.locator("[data-input-code-target='cell']");

    await input.fill("482");
    await input.blur();
    await section.locator("label").click({ position: { x: 5, y: 5 } });

    await expect(cells.nth(3)).toHaveAttribute("data-caret", "");
  });
});

test.describe("input method composition", () => {
  test.skip(
    ({ browserName }) => browserName !== "chromium",
    "CDP input method events are Chromium-only.",
  );

  test("a composed character replaces the one after the caret in a full code", async ({
    page,
  }) => {
    const input = page
      .locator("#code-default")
      .getByRole("textbox", { name: "Verification code" });
    const cdp = await page.context().newCDPSession(page);

    await input.fill("482913");
    await input.evaluate((element) => element.setSelectionRange(2, 2));
    await cdp.send("Input.imeSetComposition", {
      text: "7",
      selectionStart: 1,
      selectionEnd: 1,
    });
    await cdp.send("Input.insertText", { text: "7" });

    await expect(input).toHaveValue("487913");
  });
});
