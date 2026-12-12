LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_SLSI_VARIANT),insignal)

PLATFORM_DIR := $(TARGET_BOARD_PLATFORM)-insignal

include $(CLEAR_VARS)

BOARD_USE_ANB := true

# Set to false to use Android's OMX header files
BOARD_USE_KHRONOS_OMX_HEADER := false

ifeq ($(BOARD_USE_KHRONOS_OMX_HEADER), false)
ifneq ($(filter 4.0.4 2.3.%,$(PLATFORM_VERSION)),)
# ICS: OpenMAX IL headers live in frameworks/base
ANDROID_MEDIA_INC := $(TOP)/frameworks/base/include/media/stagefright
# <media/hardware/*.h> wrappers for the ICS locations
ANDROID_MEDIA_COMPAT_INC := $(TOP)/hardware/samsung_slsi/openmax/include/ics_compat
else
ANDROID_MEDIA_INC := $(TOP)/frameworks/native/include/media
endif
endif

EXYNOS_OMX_TOP := $(LOCAL_PATH)

EXYNOS_OMX_INC := $(EXYNOS_OMX_TOP)/include
EXYNOS_OMX_COMPONENT := $(EXYNOS_OMX_TOP)/component

EXYNOS_VIDEO_CODEC := \
	hardware/samsung_slsi/$(PLATFORM_DIR)/libcodec/video
EXYNOS_AUDIO_CODEC := \
	hardware/samsung_slsi/$(PLATFORM_DIR)/libcodec/audio

include $(EXYNOS_OMX_TOP)/osal/Android.mk
include $(EXYNOS_OMX_TOP)/core/Android.mk

include $(EXYNOS_OMX_COMPONENT)/common/Android.mk
include $(EXYNOS_OMX_COMPONENT)/video/dec/Android.mk
include $(EXYNOS_OMX_COMPONENT)/video/dec/h264/Android.mk
include $(EXYNOS_OMX_COMPONENT)/video/dec/mpeg4/Android.mk
# ICS's OMX_Video.h has no OMX_VIDEO_CodingVP8 (it decodes VP8 in software)
ifeq ($(TARGET_BOARD_PLATFORM),exynos5)
ifeq ($(filter 4.0.4 2.3.%,$(PLATFORM_VERSION)),)
include $(EXYNOS_OMX_COMPONENT)/video/dec/vp8/Android.mk
endif
endif
# MPEG2 and VC1/WMV need newer V4L2 headers than GB has (and no GB player uses them)
ifeq ($(filter 2.3.%,$(PLATFORM_VERSION)),)
include $(EXYNOS_OMX_COMPONENT)/video/dec/mpeg2/Android.mk
include $(EXYNOS_OMX_COMPONENT)/video/dec/vc1/Android.mk
endif

include $(EXYNOS_OMX_COMPONENT)/video/enc/Android.mk
include $(EXYNOS_OMX_COMPONENT)/video/enc/h264/Android.mk
include $(EXYNOS_OMX_COMPONENT)/video/enc/mpeg4/Android.mk
ifeq ($(BOARD_USE_VP8ENC_SUPPORT), true)
include $(EXYNOS_OMX_COMPONENT)/video/enc/vp8/Android.mk
endif

ifeq ($(BOARD_USE_ALP_AUDIO), true)
include $(EXYNOS_OMX_COMPONENT)/audio/dec/Android.mk
include $(EXYNOS_OMX_COMPONENT)/audio/dec/mp3/Android.mk
endif

ifeq ($(BOARD_USE_WMA_CODEC), true)
include $(EXYNOS_OMX_COMPONENT)/audio/dec/wma/Android.mk
endif

endif
