# K10 HE Reactive RGB Effects

Six custom QMK RGB Matrix effects for the **Keychron K10 HE (ANSI)**.

Each effect fills the keyboard with a static background colour. Keypresses trigger a per-key flash that fades back to the background over ~600 ms. All six effects work as standalone full-keyboard modes and as per-region effects inside Keychron's `MIXED_RGB` system.

| Effect | Background | Flash |
|---|---|---|
| `REACTIVE_EMBER_BG` | Deep amber | Yellow-white |
| `REACTIVE_OCEAN_BG` | Deep blue | Cyan-white |
| `REACTIVE_SYNTH_BG` | Purple-magenta | Hot pink |
| `REACTIVE_FOREST_BG` | Dark green | Bright lime |
| `REACTIVE_ICE_BG` | Dark cyan | Near-white |
| `REACTIVE_BLOOD_BG` | Dark crimson | Red-orange |

---

## Requirements

- [QMK CLI](https://docs.qmk.fm/newbs_getting_started)
- [Keychron QMK fork](https://github.com/Keychron/qmk_firmware/tree/2025q3) — branch `2025q3`

---

## Installation

### 1. Clone the Keychron QMK fork

If you haven't already:

```bash
qmk setup -H ~/qmk_firmware Keychron/qmk_firmware -b 2025q3
```

Or manually:

```bash
git clone --branch 2025q3 https://github.com/Keychron/qmk_firmware.git ~/qmk_firmware
cd ~/qmk_firmware
make git-submodule
```

### 2. Clone this repo

```bash
git clone https://github.com/YOUR_USERNAME/k10-he-reactive-rgb.git
```

### 3. Copy files into the QMK tree

```bash
cd k10-he-reactive-rgb
cp keyboards/keychron/common/rgb/reactive_bg.h     ~/qmk_firmware/keyboards/keychron/common/rgb/
cp keyboards/keychron/common/rgb/reactive_bg.c     ~/qmk_firmware/keyboards/keychron/common/rgb/
cp keyboards/keychron/common/rgb/rgb_matrix_kb.inc ~/qmk_firmware/keyboards/keychron/common/rgb/
cp keyboards/keychron/common/rgb/rgb.mk            ~/qmk_firmware/keyboards/keychron/common/rgb/
cp keyboards/keychron/common/rgb/mixed_rgb.c       ~/qmk_firmware/keyboards/keychron/common/rgb/
cp keyboards/keychron/common/rgb/keychron_rgb.c    ~/qmk_firmware/keyboards/keychron/common/rgb/
```

The `keymaps/keychron/rules.mk` file is unchanged from stock and included only for reference.

### 4. Compile

```bash
qmk compile -kb keychron/k10_he/ansi -km keychron
```

Output: `~/qmk_firmware/.build/keychron_k10_he_ansi_keychron.bin`

---

## Flashing

1. Unplug the keyboard.
2. Hold **Esc** and plug the USB cable in — the keyboard enters DFU mode (RGB goes dark).
3. Flash:

**QMK Toolbox** (Windows/macOS): Open the `.bin` file → click Flash.

**dfu-util** (Linux):
```bash
dfu-util -a 0 -s 0x08000000:leave -D \
  ~/qmk_firmware/.build/keychron_k10_he_ansi_keychron.bin
```

4. After the first flash, reset EEPROM to activate the new defaults:
   **Hold Fn + J + Z for 5 seconds.**

---

## Using the effects

The six effects appear in the normal RGB mode cycle. Default key bindings (Win layer):

| Keys | Action |
|---|---|
| Fn + Tab | Toggle RGB on/off |
| Fn + Q | Next RGB mode |
| Fn + A | Previous RGB mode |
| Fn + W / S | Brightness up / down |
| Fn + E / D | Speed up / down (affects fade speed) |

After EEPROM reset, **Synthwave** is the default (purple background, hot-pink flash) for region 0, and **Ocean** (blue background, cyan flash) for region 1.

---

## Tuning

Create `keyboards/keychron/k10_he/ansi/keymaps/keychron/config.h` in your QMK tree (or add to an existing one):

```c
#pragma once

/* Fade speed divisor — higher = slower fade. Default 127. Range 1–255. */
/* Adjust with Fn+E / Fn+D at runtime too. */
#define REACTIVE_BG_SPEED 100
```

To change background or flash colours, edit the `#define` palette constants near the top of `keyboards/keychron/common/rgb/rgb_matrix_kb.inc`.

---

## How it works

The fade engine (`reactive_bg.c`) uses QMK's built-in `g_last_hit_tracker` — the same hit-tracking mechanism used by Keychron's existing `per_key_rgb.c`. No separate interrupt or state array is needed. On each render frame, for each LED:

1. The most recent hit timestamp is looked up in `g_last_hit_tracker`.
2. An `offset` value (0 = just pressed, 255 = fully decayed) is computed proportionally to elapsed time and `rgb_matrix_config.speed`.
3. The pixel colour is linearly interpolated between the background RGB and the flash RGB using `scale8()` from QMK's lib8tion.

---

## Files changed vs. stock `2025q3`

| File | Change |
|---|---|
| `common/rgb/reactive_bg.h` | **New** — fade engine header |
| `common/rgb/reactive_bg.c` | **New** — fade engine implementation |
| `common/rgb/rgb_matrix_kb.inc` | **Modified** — registers 6 new effects |
| `common/rgb/rgb.mk` | **Modified** — adds `reactive_bg.c` to `SRC` |
| `common/rgb/mixed_rgb.c` | **Modified** — cosmetic only (comment added) |
| `common/rgb/keychron_rgb.c` | **Modified** — `eeconfig_reset_custom_rgb()` sets new defaults |

---

## Reverting to stock

```bash
cd ~/qmk_firmware
git checkout keyboards/keychron/common/rgb/
qmk compile -kb keychron/k10_he/ansi -km keychron
```

---

## License

GPL-2.0, matching the Keychron QMK fork.
