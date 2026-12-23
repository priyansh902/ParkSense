import { Page } from '@playwright/test';

export interface ConsoleDiagnostics {
  consoleErrors: string[];
  pageErrors: string[];
}

export function attachDiagnostics(page: Page): ConsoleDiagnostics {
  const diagnostics: ConsoleDiagnostics = {
    consoleErrors: [],
    pageErrors: [],
  };

  page.on('console', (msg) => {
    if (msg.type() === 'error') {
      diagnostics.consoleErrors.push(msg.text());
    }
  });

  page.on('pageerror', (err) => {
    diagnostics.pageErrors.push(err.message);
  });

  return diagnostics;
}

export async function waitForFlutterReady(page: Page): Promise<void> {
  await page.waitForSelector('flutter-view, flt-glass-pane, canvas', {
    timeout: 30_000,
  });
  // Allow initial frame and semantics tree to settle.
  await page.waitForTimeout(2000);
}
