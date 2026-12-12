# GB (2.3): no native buffers/HardwareAPI in stagefright -> stub variant
ifneq ($(filter 2.3.%,$(PLATFORM_VERSION)),)
EXYNOS_OSAL_ANDROID_SRC := Exynos_OSAL_Android_gb.cpp
else
EXYNOS_OSAL_ANDROID_SRC := Exynos_OSAL_Android.cpp
endif

LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)

PLATFORM_DIR := $(TARGET_BOARD_PLATFORM)-insignal

LOCAL_MODULE_TAGS := optional

LOCAL_SRC_FILES := \
	$(EXYNOS_OSAL_ANDROID_SRC) \
	Exynos_OSAL_Event.c \
	Exynos_OSAL_Queue.c \
	Exynos_OSAL_ETC.c \
	Exynos_OSAL_Mutex.c \
	Exynos_OSAL_Thread.c \
	Exynos_OSAL_Memory.c \
	Exynos_OSAL_Semaphore.c \
	Exynos_OSAL_Library.c \
	Exynos_OSAL_Log.c \
	Exynos_OSAL_SharedMemory.c

LOCAL_PRELINK_MODULE := false
LOCAL_MODULE := libExynosOMX_OSAL

LOCAL_CFLAGS :=

ifeq ($(BOARD_USE_ANB_OUTBUF_SHARE), true)
LOCAL_CFLAGS += -DUSE_ANB_OUTBUF_SHARE
endif

ifeq ($(BOARD_USE_DMA_BUF), true)
LOCAL_CFLAGS += -DUSE_DMA_BUF
endif

# ICS HardwareAPI.h has no PrependSPSPPSToIDRFramesParams
ifneq ($(filter 4.0.4 2.3.%,$(PLATFORM_VERSION)),)
LOCAL_CFLAGS += -DEXYNOS_OMX_ICS
endif

ifeq ($(BOARD_USE_IMPROVED_BUFFER), true)
LOCAL_CFLAGS += -DUSE_IMPROVED_BUFFER
endif

ifeq ($(BOARD_USE_CSC_HW), true)
LOCAL_CFLAGS += -DUSE_CSC_HW
endif

ifeq ($(TARGET_BOARD_PLATFORM),exynos3)
LOCAL_CFLAGS += -DUSE_MFC5X_ALIGNMENT
endif

ifeq ($(TARGET_BOARD_PLATFORM),exynos4)
LOCAL_CFLAGS += -DUSE_MFC5X_ALIGNMENT
endif

LOCAL_STATIC_LIBRARIES := liblog libcutils libExynosVideoApi

LOCAL_C_INCLUDES := \
	$(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/usr/include \
	$(EXYNOS_OMX_INC)/exynos \
	$(EXYNOS_OMX_TOP)/osal \
	$(EXYNOS_OMX_COMPONENT)/common \
	$(EXYNOS_OMX_COMPONENT)/video/dec \
	$(EXYNOS_OMX_COMPONENT)/video/enc \
	$(EXYNOS_VIDEO_CODEC)/v4l2/include \
	$(TOP)/hardware/samsung_slsi/exynos/include \
	$(TOP)/hardware/samsung_slsi/$(PLATFORM_DIR)/include \
	$(TOP)/hardware/samsung_slsi/$(TARGET_SOC)/include

LOCAL_ADDITIONAL_DEPENDENCIES += \
	$(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/usr

ifeq ($(BOARD_USE_KHRONOS_OMX_HEADER), true)
LOCAL_CFLAGS += -DUSE_KHRONOS_OMX_HEADER
LOCAL_C_INCLUDES += $(EXYNOS_OMX_INC)/khronos
else
LOCAL_C_INCLUDES += $(ANDROID_MEDIA_INC)/hardware $(ANDROID_MEDIA_COMPAT_INC)
LOCAL_C_INCLUDES += $(ANDROID_MEDIA_INC)/openmax
endif

# chagalllte GB compat: ALOG/RLOG names, no prelink map entries
LOCAL_CFLAGS += -include device/samsung/chagalllte/include/ril_log_compat.h
LOCAL_PRELINK_MODULE := false
include $(BUILD_STATIC_LIBRARY)
