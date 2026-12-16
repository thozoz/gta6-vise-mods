# GTA VI VISE Mods

A collection of lightweight, story-safe Quality of Life (QoL) `.luau` mods for **Grand Theft Auto VI (1.0.2.1)** built on [VISE (VI Script Extender)](https://github.com/letilav0/VISE).

## Mods

| Mod | Description | Hotkeys |
| --- | --- | --- |
| [Simple Speedometer](mods/simple-speedometer/) | Minimalist GTA VI–style vehicle speedometer HUD (KM/H & MPH, segmented speed bar, auto-hides on foot) | `F12` Toggle · `Shift+F12` KM/H ↔ MPH |

## Requirements

- **VODKA** (or any VISE-compatible runner)
- **[VISE](https://github.com/letilav0/VISE)** with `vise-luau.asi` enabled (`enable_luau_watch = true` in `vise.ini`)

## Quick Install

1. Copy the desired `.luau` file into your runner's `scripts/` folder (e.g. `vodka\scripts\`).
2. *(Optional for sharper digits in Simple Speedometer)* Copy `C:\Windows\Fonts\bahnschrift.ttf` to `scripts\fonts\bahnschrift.ttf` (falls back to the default overlay font if omitted).
3. Launch the game — or save while running for automatic hot-reload.

## License

MIT
