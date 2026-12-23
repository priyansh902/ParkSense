import { expect, test } from '@playwright/test';
import { attachDiagnostics, waitForFlutterReady } from '../utils/browser-helpers';

test('application launches in Chrome secure context with Web Bluetooth support', async ({
  page,
}) => {
  const diagnostics = attachDiagnostics(page);

  await page.goto('/');
  await waitForFlutterReady(page);

  await expect(page).toHaveTitle(/ParkSense/i);

  const webBleCapabilities = await page.evaluate(() => ({
    isSecureContext: window.isSecureContext,
    hasNavigatorBluetooth: typeof navigator.bluetooth !== 'undefined',
  }));

  expect(webBleCapabilities.isSecureContext).toBe(true);
  expect(webBleCapabilities.hasNavigatorBluetooth).toBe(true);
  expect(diagnostics.pageErrors).toEqual([]);
  expect(diagnostics.consoleErrors).toEqual([]);
});
