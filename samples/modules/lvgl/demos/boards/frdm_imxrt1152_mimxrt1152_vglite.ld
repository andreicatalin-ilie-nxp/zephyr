/*
 * Copyright 2026 NXP
 *
 * SPDX-License-Identifier: Apache-2.0
 */

/*
 * VG-Lite heap in the DTCM (see frdm_imxrt1152_mimxrt1152.cmake).
 *
 * vg_lite_hal.c declares the heap __nocache, so it cannot be moved with
 * CONFIG_VGLITE_HEAP_USE_CUSTOM_SECTION (section attribute conflict). This
 * output section takes only the .nocache input sections of vg_lite_hal.c.
 * It is added to RAM_SECTIONS with sort key "a", so it comes before the
 * generic nocache section and the linker places these input sections here.
 */
SECTION_PROLOGUE(.vglite_heap_dtcm, (NOLOAD), ALIGN(64))
{
	*vg_lite_hal.c.obj(.nocache)
	*vg_lite_hal.c.obj(".nocache.*")
} GROUP_LINK_IN(DTCM)
