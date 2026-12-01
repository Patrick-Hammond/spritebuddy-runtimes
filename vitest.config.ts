import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: [
      'examples/{core,pixi,phaser,cocos}/src/**/*.test.ts',
      'examples/{core,pixi,phaser,cocos}/test/**/*.test.ts',
      'schema/**/*.test.ts',
      'examples/**/*.test.ts',
      'examples/unity/*.test.ts',
    ],
    // The browser tests share the machine with each other; give slow renders time to land.
    expect: { poll: { timeout: 10_000 } },
    alias: {
      '@spritebuddy/core': new URL('./examples/core/src/index.ts', import.meta.url).pathname,
    },
    coverage: {
      provider: 'v8',
      include: ['examples/{core,pixi,phaser,cocos}/src/**/*.ts'],
      exclude: ['**/*.test.ts', '**/*.test-util.ts'],
      thresholds: { statements: 95, branches: 95, functions: 95, lines: 95 },
    },
  },
});
