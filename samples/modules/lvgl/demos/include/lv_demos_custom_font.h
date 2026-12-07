/*
 * Copyright 2026 NXP
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#ifndef LV_DEMOS_CUSTOM_FONT_H_
#define LV_DEMOS_CUSTOM_FONT_H_

/* Use the aligned benchmark font as default font, so the GPU can read all glyphs in place. */
#ifdef CONFIG_LV_DEMO_BENCHMARK_ALIGNED_FONTS
#define LV_FONT_CUSTOM_DECLARE LV_FONT_DECLARE(lv_font_benchmark_montserrat_14_aligned)
#undef LV_FONT_DEFAULT
#define LV_FONT_DEFAULT        (&lv_font_benchmark_montserrat_14_aligned)
#endif

#endif /* LV_DEMOS_CUSTOM_FONT_H_ */
