// Used by .github/workflows/screenshots.yml: signs in as the demo user and photographs each page.
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const sizes = [['desktop', { width: 1280, height: 900 }, 1], ['phone', { width: 390, height: 844 }, 2]];
  for (const [tag, viewport, scale] of sizes) {
    const page = await browser.newPage({ viewport, deviceScaleFactor: scale });
    await page.goto('http://localhost:3000/users/sign_in');
    await page.screenshot({ path: `${tag}-0-signin.png`, fullPage: true });
    await page.fill('#user_email', 'casey@example.com');
    await page.fill('#user_password', 'password');
    await page.click('input[type=submit]');
    await page.waitForURL('http://localhost:3000/');

    const pages = [['1-home', '/'], ['2-fridge', '/pantry_items'], ['3-recipes', '/recipes'], ['5-ingredients', '/ingredients'], ['6-history', '/cooks'], ['7-profile', '/profile']];
    for (const [name, path] of pages) {
      await page.goto('http://localhost:3000' + path);
      await page.screenshot({ path: `${tag}-${name}.png`, fullPage: true });
    }

    await page.goto('http://localhost:3000/recipes');
    await page.click('.recipe-card >> nth=0');
    await page.screenshot({ path: `${tag}-4-recipe.png`, fullPage: true });

    if (tag === 'desktop') {
      await page.click('text=I cooked this');
      await page.screenshot({ path: `${tag}-8-after-cook.png` });
    }
    await page.close();
  }
  await browser.close();
})();
