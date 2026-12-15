# Copyright 2026 NXP
# SPDX-License-Identifier: Apache-2.0
#
# FRDM-IMXRT1152 (CM7): execute the graphics code from on-chip RAM instead
# of in place from the QSPI flash (same split as on the i.MX RT1170 EVK).
#
# - ITCM (zero wait state): the per draw call hot paths, i.e. the LVGL
#   VG-Lite draw unit, the LVGL SW blend routines and the VG-Lite driver.
#   This is the same split as the MCUXpresso SDK LVGL benchmark.
# - OCRAM1: the rest of the application (including the LVGL demos), LVGL
#   and the kernel.
# - OCRAM2 / OCRAM1 (rodata): the demo image assets and font bitmaps.
#
# The relocation is enabled with CONFIG_CODE_DATA_RELOCATION=y in the board
# configuration file. NOKEEP lets the linker drop unused functions, so only
# code that is really linked uses on-chip RAM.

if(CONFIG_CODE_DATA_RELOCATION)
  set(LVGL_SRC ${ZEPHYR_LVGL_MODULE_DIR}/src)

  # Kernel stacks in the uncached DTCM: in external RAM the VG-Lite D-cache flush corrupts them.
  zephyr_code_relocate(FILES ${ZEPHYR_BASE}/kernel/init.c LOCATION DTCM_NOINIT NOKEEP)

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

  foreach(gfx_target app modules__lvgl kernel)
    if(TARGET ${gfx_target})
      zephyr_code_relocate(LIBRARY ${gfx_target} LOCATION OCRAM1_TEXT NOKEEP)
    endif()
  endforeach()

  # Demo assets (image pixels, font glyph bitmaps and kerning tables): the
  # CPU and the GPU read them on every frame, so copy them to on-chip RAM
  # instead of fetching them from the QSPI flash. The benchmark assets fill
  # most of OCRAM2, the widgets demo images go to the free part of OCRAM1.
  # The _32 suffix replaces the default MPU_ALIGN() of relocated rodata
  # (power-of-two size and start, which does not fit) by a 32 byte
  # alignment: the OCRAM banks are covered by static MPU regions anyway.
  set(LVGL_DEMOS ${ZEPHYR_LVGL_MODULE_DIR}/demos)
  if(CONFIG_LV_USE_DEMO_BENCHMARK)
    file(GLOB benchmark_assets ${LVGL_DEMOS}/benchmark/assets/*.c)
    zephyr_code_relocate(FILES ${benchmark_assets} LOCATION OCRAM2_RODATA_32 NOKEEP)
  endif()
  if(CONFIG_LV_USE_DEMO_WIDGETS)
    file(GLOB widgets_assets ${LVGL_DEMOS}/widgets/assets/*.c)
    zephyr_code_relocate(FILES ${widgets_assets} LOCATION OCRAM1_RODATA_32 NOKEEP)
  endif()
endif()

# VG-Lite heap (command buffers, tessellation buffer, gradient images) in the
# DTCM instead of the uncached HyperRAM, when it is reduced to fit with
# CONFIG_VGLITE_CMD_BUF_SIZE=32768, CONFIG_VGLITE_TESS_HEIGHT=128 and
# CONFIG_VG_LITE_K_MEM_POOL_SIZE=0x37000 (2 x 32 KB command buffers, 128.3 KB
# tessellation buffer, 1 KB init buffer and about 26 KB for gradients). The
# Cortex-M7 does not cache the DTCM and the GPU can access it. With the
# default sizes (2 MB) the heap stays in the nocache section in the HyperRAM.
if(CONFIG_VGLITE)
  math(EXPR vglite_heap_size "${CONFIG_VG_LITE_K_MEM_POOL_SIZE}")
  if(vglite_heap_size LESS_EQUAL 225280)
    zephyr_linker_sources(RAM_SECTIONS SORT_KEY a
      ${CMAKE_CURRENT_LIST_DIR}/frdm_imxrt1152_mimxrt1152_vglite.ld)
  endif()
endif()
