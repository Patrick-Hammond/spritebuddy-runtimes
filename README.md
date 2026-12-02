# SpriteBuddy runtimes

Play animations exported from [SpriteBuddy](https://github.com/Patrick-Hammond/spritebuddy) in
your game, with per-frame timing, loop, ping-pong and play-once modes, frame offsets and layers
played live instead of baked into the sheet, and frame events (such as `"hit"` when the sword
lands) for your game to listen for.

Every runtime reads one file, the [runtime file](docs/format.md) (`<name>.anims.json`, version
3), plus its sheet image.

| Package                                          | For                     | Status       |
| ------------------------------------------------ | ----------------------- | ------------ |
| [`@spritebuddy/core`](runtimes/core/package)     | any JavaScript engine   | 0.3.0 on npm |
| [`@spritebuddy/pixi`](runtimes/pixi/package)     | PixiJS 5.3+, 6, 7 and 8 | 0.5.0 on npm |
| [`@spritebuddy/phaser`](runtimes/phaser/package) | Phaser 3.60+ and 4      | 0.3.0 on npm |
| [`addons/spritebuddy`](runtimes/godot)           | Godot 4.3+              | 0.3.0        |
| [`@spritebuddy/cocos`](runtimes/cocos/package)   | Cocos Creator 3.8       | 0.5.0 on npm |
| [`spritebuddy` library](runtimes/defold)         | Defold                  | 0.1.0 zip    |
| [`com.spritebuddy.runtime`](runtimes/unity)      | Unity 6                 | 0.1.0        |

## Getting started

1. Make your sheet in [SpriteBuddy](https://github.com/Patrick-Hammond/spritebuddy) and export it
   with **Also write `<name>.anims.json`** ticked. You get `<name>.png` and `<name>.anims.json`.
2. Pick your runtime from the table above and follow its README.
3. Or start from an [example](playground): a plain canvas, PixiJS 8, Phaser 4, Godot 4, Cocos
   Creator 3.8, Defold and Unity 6, all playing the same slime.

## The format

- [docs/format.md](docs/format.md): the runtime file, field by field, and how to draw a frame.
- [schema/](schema): its JSON Schema.
- [schema/fixtures/](schema/fixtures): sample files with golden tables (`*.expected.json`) of which frame
  shows at each time and where every part is drawn. Every runtime, in any language, is tested
  against them.

## Working on this repo

```sh
npm install
npm run check      # format, typecheck, tests with 95% coverage (Pixi and Phaser tests render in Chromium)
npm run build      # builds every package into its dist/
npm run examples   # builds, then serves the examples playground at http://localhost:8080/playground/
npm run examples:site   # puts the playground in site/, ready for any static host
UPDATE_FIXTURES=1 npx vitest run runtimes/core/package/src/golden.test.ts   # after a deliberate change
```

The layout:

- [runtimes/](runtimes): one folder per engine. The npm runtimes ([core](runtimes/core),
  [pixi](runtimes/pixi), [phaser](runtimes/phaser), [cocos](runtimes/cocos)) each have a
  `package/` (what goes to npm: source, tests, README) and an `examples/`.
  [godot](runtimes/godot), [defold](runtimes/defold) and [unity](runtimes/unity) are engine
  projects, with the addon, library or package beside `examples/` and `tests/`.
- [playground/](playground): the browser playground that runs the core, pixi and phaser examples.
- [docs/](docs), [schema/](schema) (with the golden fixtures) and [scripts/](scripts).

Changes are listed in [CHANGELOG.md](CHANGELOG.md).

Licence: ISC.
