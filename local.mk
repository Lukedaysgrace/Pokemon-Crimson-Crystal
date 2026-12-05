RGBDS := $(HOME)/opt/rgbds-0.5.2/bin/

ifeq ($(OS),Windows_NT)
ifneq ($(wildcard .tmpbuild/rgbds-win64-0.5.2/rgbasm.exe),)
RGBDS := .tmpbuild/rgbds-win64-0.5.2/
endif
endif
