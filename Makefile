# The mac32 recompiler and runtime come from Recomp-Framework, a git submodule at ./framework.
FW        = $(if $(RT32_FRAMEWORK),$(RT32_FRAMEWORK),$(CURDIR)/framework)
override NATIVE_METAL := 1
ifeq ($(wildcard $(FW)/mac32/runtime/metal_native.m),)
$(error This port requires the native Metal framework. Set RT32_FRAMEWORK to the patched checkout)
endif
GAME_BIN  = orig.bin
TEXT_LO   = 2cd0
TEXT_HI   = 13ec120
GEN_DIR   = gen2
HLE       = game/hle.txt
APP_NAME  = BioShock3
GAME_SRC  = game/game32.c
# The framework keeps these off by default; this port was built and tested with them on.
# x86 store ordering for guest loads and stores (rt.h).
EXTRA_CFLAGS += -DRT_TSO=1
# Movie audio through FFmpeg, as before: on when pkg-config finds it, otherwise the movies play silent and black.
# scripts/bundle.sh copies FFmpeg's dylibs into the app.
FFMPEG ?= $(if $(shell pkg-config --exists libavcodec libavformat libavutil 2>/dev/null && echo y),1,0)
include $(FW)/mac32/mac32.mk
# Link stages in parallel and wait for Metal functions at first pipeline use.
$(BUILD)/m32/metal_native.o: CFLAGS += -DRT32_METAL_PARALLEL_SHADERS -DRT32_METAL_BATCH
# Keep guest window coordinates separate from the internal rendering resolution.
$(BUILD)/m32/cf.o $(BUILD)/m32/host.o: CFLAGS += -DRT32_METAL_WINDOW_INPUT
$(BUILD)/m32/metal_native.o: CFLAGS += -DRT32_METAL_TEXTURE_LEVELS
$(BUILD)/m32/metal_native.o $(BUILD)/m32/cf.o $(BUILD)/m32/host.o: Makefile
