import { expect, test } from '@playwright/test';
import { attachDiagnostics, waitForFlutterReady } from '../utils/browser-helpers';
import { captureEvidenceScreenshot } from '../utils/screenshot-helper';

const liveBleEnabled = process.env.PARKSENSE_LIVE_BLE === '1';

test.describe('BLE Reconnection (Real ESP32)', () => {
  test.skip(
    !liveBleEnabled,
    'Requires manual Chrome Web Bluetooth reconnection with real ESP32 (set PARKSENSE_LIVE_BLE=1).'
  );

  test('verifies reconnect state and captures 11-reconnection.png', async ({ page }) => {
    const diagnostics = attachDiagnostics(page);
    await page.goto('/');
    await waitForFlutterReady(page);

    await page.pause();
    await captureEvidenceScreenshot(page, '11-reconnection.png');

    expect(diagnostics.pageErrors).toEqual([]);
    expect(diagnostics.consoleErrors).toEqual([]);
  });
});
