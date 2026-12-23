import { expect, test } from '@playwright/test';
import { attachDiagnostics, waitForFlutterReady } from '../utils/browser-helpers';
import { captureEvidenceScreenshot } from '../utils/screenshot-helper';

test('connection screen renders cleanly and captures 01-connection-screen.png', async ({
  page,
}) => {
  const diagnostics = attachDiagnostics(page);

  await page.goto('/');
  await waitForFlutterReady(page);

  const screenshotPath = await captureEvidenceScreenshot(
    page,
    '01-connection-screen.png'
  );
  expect(screenshotPath).toContain('01-connection-screen.png');
  expect(diagnostics.pageErrors).toEqual([]);
  expect(diagnostics.consoleErrors).toEqual([]);
});
