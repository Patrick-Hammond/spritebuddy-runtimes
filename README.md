# SpriteBuddy runtimes

Play animations exported from [SpriteBuddy](https://github.com/Patrick-Hammond/spritebuddy) in
your game, with per-frame timing, loop, ping-pong and play-once modes, frame offsets and layers
played live instead of baked into the sheet, and frame events (such as `"hit"` when the sword
lands) for your game to listen for.

Every runtime reads one file, the [runtime file](docs/format.md) (`<name>.anims.json`, version
3), plus its sheet image.

| Package                                     | For                     | Status       |
| ------------------------------------------- | ----------------------- | ------------ |
| [`@spritebuddy/core`](examples/core)        | any JavaScript engine   | 0.3.0 on npm |
| [`@spritebuddy/pixi`](examples/pixi)        | PixiJS 5.3+, 6, 7 and 8 | 0.3.0 on npm |
| [`@spritebuddy/phaser`](examples/phaser)    | Phaser 3.60+ and 4      | unreleased   |
| [`addons/spritebuddy`](examples/godot)      | Godot 4.3+              | 0.3.0        |
| [`@spritebuddy/cocos`](examples/cocos)      | Cocos Creator 3.8       | unreleased   |
| [`spritebuddy` library](examples/defold)    | Defold                  | unreleased   |
| [`com.spritebuddy.runtime`](examples/unity) | Unity 6                 | 0.1.0        |

## Getting started

1. Make your sheet in [SpriteBuddy](https://github.com/Patrick-Hammond/spritebuddy) and export it
   with **Also write `<name>.anims.json`** ticked. You get `<name>.png` and `<name>.anims.json`.
2. Pick your runtime from the table above and follow its README.
3. Or start from an [example](examples): a plain canvas, PixiJS 8, Phaser 4, Godot 4, Cocos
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
npm run examples   # builds, then serves the examples playground at http://localhost:8080/examples/
npm run examples:site   # puts the playground in site/, ready for any static host
UPDATE_FIXTURES=1 npx vitest run examples/core/src/golden.test.ts   # after a deliberate change
```

The top level is kept small: [docs](docs) (the format), [schema](schema) (its JSON Schema and the
golden fixtures), [scripts](scripts) (build helpers) and [examples](examples). Each engine has its
own folder in `examples/`, holding its runtime, tests and sample project:
[core](examples/core) (shared by the JavaScript runtimes), [pixi](examples/pixi),
[phaser](examples/phaser), [cocos](examples/cocos), [godot](examples/godot),
[defold](examples/defold) and [unity](examples/unity). The browser playground sits beside them in
`examples/`.

Changes are listed in [CHANGELOG.md](CHANGELOG.md).

Licence: ISC.
