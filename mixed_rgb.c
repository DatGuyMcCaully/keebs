/* Copyright 2025 - Reactive-with-background RGB effects for Keychron K10 HE
 *
 * Uses QMK's built-in g_last_hit_tracker (same approach as per_key_rgb.c).
 * No separate state array needed — QMK already tracks recent keypresses
 * with timestamps and LED indices.
 */

#pragma once

#include "quantum.h"

/* -----------------------------------------------------------------------
 * Tuning — override in your keymap's config.h if desired
 * --------------------------------------------------------------------- */

/* How long the flash takes to decay to zero (controls speed divisor).
 * Higher = slower fade. Maps directly to the speed field logic used by
 * QMK reactive effects: offset = scale16by(tick, speed+1). */
#ifndef REACTIVE_BG_SPEED
#    define REACTIVE_BG_SPEED 127
#endif

/* Core renderer — call from each effect implementation.
 *
 * bg_h, bg_s  : background colour in HSV (V comes from global brightness)
 * flash_r/g/b : RGB colour of the keypress flash
 */
bool reactive_bg_render(effect_params_t *params,
                        uint8_t bg_h, uint8_t bg_s,
                        uint8_t flash_r, uint8_t flash_g, uint8_t flash_b);
