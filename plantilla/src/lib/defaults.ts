import { DEFAULT_EXPORT_DPI, DEFAULT_PAGE } from './dimensions';
import type { Settings } from './types';

/** Valores de fábrica. */
export const DEFAULT_SETTINGS: Settings = {
  page: DEFAULT_PAGE,
  exportDpi: DEFAULT_EXPORT_DPI,
  title: '__TITULO__',
  pageBg: '#ffffff',
  textColor: '#111827',
};
