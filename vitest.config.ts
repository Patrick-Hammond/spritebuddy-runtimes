import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: [
      'runtimes/*/package/src/**/*.test.ts',
      'runtimes/*/package/test/**/*.test.ts',
      'runtimes/*/tests/**/*.test.ts',
      'schema/**/*.test.ts',
      'playground/**/*.test.ts',
    ],
    // The browser tests share the machine with each other; give slow renders time to land.
    expect: { poll: { timeout: 10_000 } },
    alias: {
      '@spritebuddy/core': new URL('./runtimes/core/package/src/index.ts', import.meta.url)
        .pathname,
    },
    coverage: {
      provider: 'v8',
      include: ['runtimes/*/package/src/**/*.ts'],
      exclude: ['**/*.test.ts', '**/*.test-util.ts'],
      thresholds: { statements: 95, branches: 95, functions: 95, lines: 95 },
    },
  },
});
