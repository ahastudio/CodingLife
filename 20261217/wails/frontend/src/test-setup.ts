import '@testing-library/jest-dom/vitest';

declare global {
  var context: typeof describe;
}

globalThis.context = describe;
