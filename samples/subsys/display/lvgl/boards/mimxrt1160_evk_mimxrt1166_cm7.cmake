# Copyright 2026 NXP
# SPDX-License-Identifier: Apache-2.0
#
# i.MX RT1160 EVK (CM7): DTCM and ITCM placement as in samples/modules/lvgl/demos.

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
endif()
