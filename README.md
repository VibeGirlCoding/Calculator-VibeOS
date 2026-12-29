# Calculator for VibeOS

Calculator is a VibeOS module, release version **1.0.0**, tested on a CYD.
It provides basic arithmetic with decimal, percentage, and sign controls.

## Features

- Addition, subtraction, multiplication, and division
- Decimal input and chained calculations
- Sign toggle (`+/-`) and percent (`%`, divides the current value by 100)
- Clear (`AC`) and division-by-zero error display

## Install

Copy this `calculator` folder to the `Modules` directory on the VibeOS
microSD card. The installed path must be `/Modules/calculator`, with
`manifest.json` and `main.lua` directly inside that folder.

Restart VibeOS, or eject and remount the card from Settings, to discover the
module. Then open **Calculator** from the launcher.

## Controls

| Control | Action |
| --- | --- |
| `0`-`9` | Enter a digit |
| `.` | Enter a decimal point |
| `+`, `-`, `*`, `/` | Select an arithmetic operation |
| `=` | Calculate the result |
| `+/-` | Toggle the current value's sign |
| `%` | Divide the current value by 100 |
| `AC` | Clear and reset |

Division by zero displays `Error`. Entering a digit or decimal point starts a
new value after an error.

## Compatibility

The module targets VibeOS module API version 1 and uses the `onStart`,
`onDraw`, and `onTouch(x, y)` callbacks.

## Package contents

- `manifest.json` contains the launcher metadata and entry point.
- `main.lua` implements the calculator interface and behavior.
