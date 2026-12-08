# Copyright 2026 NXP
# SPDX-License-Identifier: Apache-2.0
#
# i.MX RT1160 EVK (CM7): graphics code and data placement. Only the 256 KB
# ocram_combined is available, not the OCRAM1/OCRAM2 of the RT1170.

if(CONFIG_CODE_DATA_RELOCATION)
  set(LVGL_SRC ${ZEPHYR_LVGL_MODULE_DIR}/src)

  # Kernel stacks in the uncached DTCM: in SDRAM the VG-Lite D-cache flush corrupts them.
  zephyr_code_relocate(FILES ${ZEPHYR_BASE}/kernel/init.c LOCATION DTCM_NOINIT NOKEEP)

  # Per draw call hot paths in the zero wait state ITCM.
  if(TARGET modules__lvgl)
    file(GLOB lvgl_itcm_sources
      ${LVGL_SRC}/draw/vg_lite/*.c
      ${LVGL_SRC}/draw/sw/blend/*.c
    )
    zephyr_code_relocate(FILES ${lvgl_itcm_sources} LOCATION ITCM_TEXT NOKEEP)
  endif()

  if(TARGET vglite)
    zephyr_code_relocate(LIBRARY vglite LOCATION ITCM_TEXT NOKEEP)
  endif()

  # LVGL core and kernel code in ocram_combined; the whole LVGL library does not fit.
  if(TARGET modules__lvgl)
    file(GLOB lvgl_ocram_sources
      ${LVGL_SRC}/core/*.c
      ${LVGL_SRC}/draw/*.c
      ${LVGL_SRC}/misc/*.c
      ${LVGL_SRC}/stdlib/*.c
      ${LVGL_SRC}/stdlib/builtin/*.c
    )
    zephyr_code_relocate(FILES ${lvgl_ocram_sources} LOCATION OCRAMCOMBINED_TEXT NOKEEP)
  endif()
  if(TARGET kernel)
    zephyr_code_relocate(LIBRARY kernel LOCATION OCRAMCOMBINED_TEXT NOKEEP)
  endif()

  # The benchmark assets do not fit ocram_combined: copy them to SDRAM at boot.
  set(LVGL_DEMOS ${ZEPHYR_LVGL_MODULE_DIR}/demos)
  if(CONFIG_LV_USE_DEMO_BENCHMARK)
    file(GLOB benchmark_assets ${LVGL_DEMOS}/benchmark/assets/*.c)
    zephyr_code_relocate(FILES ${benchmark_assets} LOCATION RAM_RODATA NOKEEP)
  endif()
endif()
