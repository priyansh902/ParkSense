import { expect, test } from '@playwright/test';
import { attachDiagnostics, waitForFlutterReady } from '../utils/browser-helpers';
import { captureEvidenceScreenshot } from '../utils/screenshot-helper';

const liveBleEnabled = process.env.PARKSENSE_LIVE_BLE === '1';

test.describe('BLE Disconnection (Real ESP32)', () => {
  test.skip(
    !liveBleEnabled,
    'Requires manual Chrome Web Bluetooth connection with real ESP32 (set PARKSENSE_LIVE_BLE=1).'
  );

  test('verifies disconnect state and captures 10-disconnection.png', async ({ page }) => {
    const diagnostics = attachDiagnostics(page);
    await page.goto('/');
    await waitForFlutterReady(page);

    await page.pause();
    await captureEvidenceScreenshot(page, '10-disconnection.png');

    expect(diagnostics.pageErrors).toEqual([]);
    expect(diagnostics.consoleErrors).toEqual([]);
  });
});
