import { test, expect } from "@playwright/test";

test.describe("modal form", () => {
  test("keeps the route directly navigable", async ({ page }) => {
    await page.goto("/components/modal/form");

    const section = page.locator("#modal-form");
    await expect(section).toBeVisible();
    await expect(
      section.getByRole("heading", { name: "Edit profile", level: 1 }),
    ).toBeVisible();
    await expect(section.locator("form#modal-form-fields")).toBeVisible();
    await expect(section.getByRole("button", { name: "Save" })).toBeVisible();

    await section.getByRole("button", { name: "Save" }).click();
    await expect(section.locator("form#modal-form-fields")).toBeVisible();
  });
});
