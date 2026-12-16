# Simple Speedometer

A minimalist, native-style vehicle speedometer HUD for GTA VI (`1.0.2.1`) using VISE's Luau engine. Zero gameplay or story modifications.

## Features

- Appears **only while inside a vehicle** (automatically hides on foot)
- Smoothly interpolated speed readout in **KM/H** or **MPH**
- 16-segment GTA VI–inspired speed bar (white → cyan → coral-pink at high speed)
- Subtle translucent backing with drop shadows for readability on bright roads
- Persistent unit & visibility preferences via `vise.storage`
- Supports live hot-reload via `vise-luau.asi`

## Hotkeys

| Key | Action |
| --- | --- |
| `F12` | Toggle speedometer on / off |
| `Shift + F12` | Switch `KM/H` ↔ `MPH` |

## Installation

1. Make sure [VISE](https://github.com/letilav0/VISE) is installed with `plugins/vise-luau.asi`.
2. Copy [`speedometer.luau`](speedometer.luau) into `<runner>/scripts/speedometer.luau`.
3. *(Optional)* Copy `C:\Windows\Fonts\bahnschrift.ttf` into `<runner>/scripts/fonts/bahnschrift.ttf` for large geometric digits (falls back cleanly to the default overlay font if omitted).
4. Adjust `right_x` and `bottom_y` near line 87 if your display uses a different resolution or DPI scaling.
