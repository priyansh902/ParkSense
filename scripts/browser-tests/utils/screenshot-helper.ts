import * as path from 'path';
import * as fs from 'fs';
import { Page } from '@playwright/test';

const SCREENSHOT_DIR = path.resolve(
  __dirname,
  '..',
  '..',
  '..',
  'docs',
  'screenshots',
  'step-5.3'
);

export async function captureEvidenceScreenshot(
  page: Page,
  filename: string
): Promise<string> {
  fs.mkdirSync(SCREENSHOT_DIR, { recursive: true });
  const targetPath = path.join(SCREENSHOT_DIR, filename);
  await page.screenshot({ path: targetPath, fullPage: true });
  return targetPath;
}
