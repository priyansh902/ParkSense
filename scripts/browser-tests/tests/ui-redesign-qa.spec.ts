import * as fs from 'fs';
import * as path from 'path';
import { expect, test } from '@playwright/test';
import { attachDiagnostics, waitForFlutterReady } from '../utils/browser-helpers';

const OUT_DIR = path.resolve(
  __dirname,
  '..',
  '..',
  '..',
  'docs',
  'screenshots',
  'ui-redesign'
);

async function saveShot(page: import('@playwright/test').Page, name: string) {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  await page.screenshot({ path: path.join(OUT_DIR, name), fullPage: true });
}

test('captures desktop and mobile UI redesign screenshots without console/page errors', async ({
  page,
}) => {
  const diagnostics = attachDiagnostics(page);

  // Desktop 1440x900
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto('/');
  await waitForFlutterReady(page);

  await saveShot(page, '01-dashboard-desktop.png');
  await saveShot(page, '08-disconnected.png');

  // Click Devices in NavigationRail (left rail ~40, 110)
  await page.mouse.click(40, 112);
  await page.waitForTimeout(800);
  await saveShot(page, '09-device-details.png');

  // Click Settings in NavigationRail (left rail ~40, 175)
  await page.mouse.click(40, 175);
  await page.waitForTimeout(800);
  await saveShot(page, '10-settings.png');

  // Mobile 393x852 back on Dashboard
  await page.setViewportSize({ width: 393, height: 852 });
  await page.waitForTimeout(600);
  await page.mouse.click(65, 815); // Dashboard in bottom NavigationBar
  await page.waitForTimeout(800);
  await saveShot(page, '02-dashboard-mobile.png');

  // Check zero horizontal overflow
  const hasOverflow = await page.evaluate(
    () => document.documentElement.scrollWidth > window.innerWidth
  );
  expect(hasOverflow).toBe(false);
  expect(diagnostics.pageErrors).toEqual([]);
  expect(diagnostics.consoleErrors).toEqual([]);
});
