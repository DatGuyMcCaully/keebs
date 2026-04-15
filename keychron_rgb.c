/* Copyright 2025 - Reactive-with-background RGB effects for Keychron K10 HE
 *
 * Uses g_last_hit_tracker exactly as per_key_rgb.c does — no extra state,
 * no separate tick function. QMK maintains the hit tracker automatically.
 *
 * Algorithm per LED:
 *   1. Find the most recent hit for this LED index in g_last_hit_tracker.
 *   2. Compute fade = 255 - offset  (offset grows with time since hit).
 *      When offset >= 255 the flash has fully decayed → pure background.
 *   3. Linear blend: colour = lerp(background, flash, fade/255).
 *      Uses scale8() from lib8tion (already used throughout QMK).
 */

#include "reactive_bg.h"
#include "color.h"

bool reactive_bg_render(effect_params_t *params,
                        uint8_t bg_h, uint8_t bg_s,
                        uint8_t flash_r, uint8_t flash_g, uint8_t flash_b) {
    RGB_MATRIX_USE_LIMITS(led_min, led_max);

    /* Global brightness from the user's brightness control */
    uint8_t global_v = rgb_matrix_config.hsv.v;

    /* Pre-compute background RGB (constant across all LEDs this frame) */
    HSV bg_hsv  = {bg_h, bg_s, global_v};
    RGB bg_rgb  = hsv_to_rgb(bg_hsv);

    /* Decay rate — matches QMK reactive effect convention */
    uint16_t max_tick = 65535 / qadd8(rgb_matrix_config.speed, 1);

    for (uint8_t i = led_min; i < led_max; i++) {
        RGB_MATRIX_TEST_LED_FLAGS();

        /* Search hit tracker for most recent hit on this LED */
        uint16_t tick = max_tick;
        for (int8_t j = g_last_hit_tracker.count - 1; j >= 0; j--) {
            if (g_last_hit_tracker.index[j] == i &&
                g_last_hit_tracker.tick[j] < tick) {
                tick = g_last_hit_tracker.tick[j];
                break;
            }
        }

        /* offset: 0 = just pressed (full flash), 255+ = fully decayed (bg) */
        uint16_t offset = scale16by(tick, qadd8(rgb_matrix_config.speed, 1));
        if (offset > 255) offset = 255;

        uint8_t fade = 255 - (uint8_t)offset; /* 255 = flash, 0 = background */

        uint8_t r, g, b;
        if (fade == 0) {
            r = bg_rgb.r;
            g = bg_rgb.g;
            b = bg_rgb.b;
        } else {
            /* Blend background → flash using scale8 (integer lerp, no floats) */
            uint8_t inv = 255 - fade;
            r = scale8(bg_rgb.r, inv) + scale8(flash_r, fade);
            g = scale8(bg_rgb.g, inv) + scale8(flash_g, fade);
            b = scale8(bg_rgb.b, inv) + scale8(flash_b, fade);
        }

        rgb_matrix_set_color(i, r, g, b);
    }

    return rgb_matrix_check_finished_leds(led_max);
}
