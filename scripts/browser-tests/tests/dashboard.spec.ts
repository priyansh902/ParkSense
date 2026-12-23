import { expect, test } from '@playwright/test';
import { attachDiagnostics, waitForFlutterReady } from '../utils/browser-helpers';
import { captureEvidenceScreenshot } from '../utils/screenshot-helper';

const liveBleEnabled = process.env.PARKSENSE_LIVE_BLE === '1';

test.describe('Live Dashboard (Real ESP32 BLE)', () => {
  test.skip(
    !liveBleEnabled,
    'Requires manual Chrome Web Bluetooth device selection with real ESP32 (set PARKSENSE_LIVE_BLE=1).'
  );

  test('captures live connected dashboard and zone states', async ({ page }) => {
    const diagnostics = attachDiagnostics(page);
    await page.goto('/');
    await waitForFlutterReady(page);

    // Pause for manual user selection of "ParkSense" in Chrome's Web Bluetooth chooser.
    await page.pause();
    await captureEvidenceScreenshot(page, '03-ble-connected.png');

    expect(diagnostics.pageErrors).toEqual([]);
    expect(diagnostics.consoleErrors).toEqual([]);
  });
});
