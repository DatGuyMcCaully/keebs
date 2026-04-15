/* Copyright 2024 ~ 2025 @ Keychron (https://www.keychron.com)
 * Copyright 2025 - Reactive-with-background additions
 *
 * Replaces: keyboards/keychron/common/rgb/rgb_matrix_kb.inc
 *
 * Adds six REACTIVE_*_BG effects on top of the original
 * PER_KEY_RGB and MIXED_RGB effects.
 */

#include "rgb_matrix_kb_config.h"
#include "reactive_bg.h"

/* -----------------------------------------------------------------------
 * Colour palette for each effect
 *
 * BG_H / BG_S : background hue & saturation
 *               Value (brightness) always comes from global rgb_matrix V
 *               so the user's brightness knob still works.
 *
 * FLASH_R/G/B : RGB of the keypress burst
 * --------------------------------------------------------------------- */

/* Ember  — deep amber, yellow-white flash */
#define EMBER_BG_H    18
#define EMBER_BG_S   220
#define EMBER_FLASH_R 255
#define EMBER_FLASH_G 220
#define EMBER_FLASH_B  60

/* Ocean  — deep blue, cyan-white flash */
#define OCEAN_BG_H   160
#define OCEAN_BG_S   230
#define OCEAN_FLASH_R   0
#define OCEAN_FLASH_G 200
#define OCEAN_FLASH_B 255

/* Synthwave — purple-magenta, hot-pink flash */
#define SYNTH_BG_H   200
#define SYNTH_BG_S   240
#define SYNTH_FLASH_R 255
#define SYNTH_FLASH_G  20
#define SYNTH_FLASH_B 180

/* Forest  — dark green, bright lime flash */
#define FOREST_BG_H   85
#define FOREST_BG_S  220
#define FOREST_FLASH_R  50
#define FOREST_FLASH_G 255
#define FOREST_FLASH_B  50

/* Ice    — dark cyan, near-white flash */
#define ICE_BG_H     128
#define ICE_BG_S     200
#define ICE_FLASH_R  200
#define ICE_FLASH_G  240
#define ICE_FLASH_B  255

/* Blood  — dark crimson, red-orange flash */
#define BLOOD_BG_H     0
#define BLOOD_BG_S   230
#define BLOOD_FLASH_R 255
#define BLOOD_FLASH_G  40
#define BLOOD_FLASH_B   0

/* -----------------------------------------------------------------------
 * Effect registration
 * --------------------------------------------------------------------- */

#if defined(KEYCHRON_RGB_ENABLE) && defined(EECONFIG_SIZE_CUSTOM_RGB)

/* Original Keychron effects */
RGB_MATRIX_EFFECT(PER_KEY_RGB)
RGB_MATRIX_EFFECT(MIXED_RGB)

/* New reactive-with-background effects */
RGB_MATRIX_EFFECT(REACTIVE_EMBER_BG)
RGB_MATRIX_EFFECT(REACTIVE_OCEAN_BG)
RGB_MATRIX_EFFECT(REACTIVE_SYNTH_BG)
RGB_MATRIX_EFFECT(REACTIVE_FOREST_BG)
RGB_MATRIX_EFFECT(REACTIVE_ICE_BG)
RGB_MATRIX_EFFECT(REACTIVE_BLOOD_BG)

/* -----------------------------------------------------------------------
 * Implementations
 * --------------------------------------------------------------------- */
#ifdef RGB_MATRIX_CUSTOM_EFFECT_IMPLS

/* Original Keychron effects — unchanged */
bool PER_KEY_RGB(effect_params_t *params) {
    extern bool per_key_rgb(effect_params_t *params);
    return per_key_rgb(params);
}

bool MIXED_RGB(effect_params_t *params) {
    extern bool mixed_rgb(effect_params_t *params);
    return mixed_rgb(params);
}

/* Reactive effects
 *
 * Each effect reads rgb_matrix_get_hsv() so that when used inside a
 * MIXED_RGB region, the per-slot hue/sat set by mixed_rgb.c is respected.
 * Falls back to the hardcoded palette when saturation is near zero (< 20),
 * which happens when no slot override is active.                          */

bool REACTIVE_EMBER_BG(effect_params_t *params) {
    HSV hsv = rgb_matrix_get_hsv();
    uint8_t h = (hsv.s >= 20) ? hsv.h : EMBER_BG_H;
    uint8_t s = (hsv.s >= 20) ? hsv.s : EMBER_BG_S;
    return reactive_bg_render(params, h, s,
                              EMBER_FLASH_R, EMBER_FLASH_G, EMBER_FLASH_B);
}

bool REACTIVE_OCEAN_BG(effect_params_t *params) {
    HSV hsv = rgb_matrix_get_hsv();
    uint8_t h = (hsv.s >= 20) ? hsv.h : OCEAN_BG_H;
    uint8_t s = (hsv.s >= 20) ? hsv.s : OCEAN_BG_S;
    return reactive_bg_render(params, h, s,
                              OCEAN_FLASH_R, OCEAN_FLASH_G, OCEAN_FLASH_B);
}

bool REACTIVE_SYNTH_BG(effect_params_t *params) {
    HSV hsv = rgb_matrix_get_hsv();
    uint8_t h = (hsv.s >= 20) ? hsv.h : SYNTH_BG_H;
    uint8_t s = (hsv.s >= 20) ? hsv.s : SYNTH_BG_S;
    return reactive_bg_render(params, h, s,
                              SYNTH_FLASH_R, SYNTH_FLASH_G, SYNTH_FLASH_B);
}

bool REACTIVE_FOREST_BG(effect_params_t *params) {
    HSV hsv = rgb_matrix_get_hsv();
    uint8_t h = (hsv.s >= 20) ? hsv.h : FOREST_BG_H;
    uint8_t s = (hsv.s >= 20) ? hsv.s : FOREST_BG_S;
    return reactive_bg_render(params, h, s,
                              FOREST_FLASH_R, FOREST_FLASH_G, FOREST_FLASH_B);
}

bool REACTIVE_ICE_BG(effect_params_t *params) {
    HSV hsv = rgb_matrix_get_hsv();
    uint8_t h = (hsv.s >= 20) ? hsv.h : ICE_BG_H;
    uint8_t s = (hsv.s >= 20) ? hsv.s : ICE_BG_S;
    return reactive_bg_render(params, h, s,
                              ICE_FLASH_R, ICE_FLASH_G, ICE_FLASH_B);
}

bool REACTIVE_BLOOD_BG(effect_params_t *params) {
    HSV hsv = rgb_matrix_get_hsv();
    uint8_t h = (hsv.s >= 20) ? hsv.h : BLOOD_BG_H;
    uint8_t s = (hsv.s >= 20) ? hsv.s : BLOOD_BG_S;
    return reactive_bg_render(params, h, s,
                              BLOOD_FLASH_R, BLOOD_FLASH_G, BLOOD_FLASH_B);
}

#endif /* RGB_MATRIX_CUSTOM_EFFECT_IMPLS */
#endif /* KEYCHRON_RGB_ENABLE && EECONFIG_SIZE_CUSTOM_RGB */
