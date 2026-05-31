ifeq ($(OS),Windows_NT)
    VIVADO_DEFAULT := C:/Xilinx/Vivado/2021.1/bin/vivado.bat
    VIVADO       ?= $(if $(wildcard $(VIVADO_DEFAULT)),$(VIVADO_DEFAULT),vivado)
    RMF          := del /q /f
    RMDIR        := rmdir /s /q
    NULL         := 2>nul & exit 0
else
    VIVADO_DEFAULT := /c/Xilinx/Vivado/2021.1/bin/vivado.bat
    VIVADO       ?= $(if $(shell command -v vivado 2>/dev/null),vivado,$(VIVADO_DEFAULT))
    RMF          := rm -f
    RMDIR        := rm -rf
    NULL         := 2>/dev/null
endif

VIVADO_FLAGS := -mode batch -nojournal -nolog

SCRIPTS_DIR  := scripts
BUILD_DIR    := build
PROJ_NAME    := iq_demod_build
PROJ_FILE    := $(BUILD_DIR)/$(PROJ_NAME).xpr
TCL          := $(SCRIPTS_DIR)/build.tcl

RUN_VIVADO    = $(VIVADO) $(VIVADO_FLAGS) -source $(TCL) -tclargs

.PHONY: all project synth impl bitstream sim clean clean-all help

all: bitstream

help:
	@echo Hedefler:
	@echo   make all         -^> proje + bitstream
	@echo   make project     -^> build/ icinde Vivado projesi yarat
	@echo   make synth       -^> sentez
	@echo   make impl        -^> sentez + impl
	@echo   make bitstream   -^> tam akis
	@echo   make sim         -^> xsim ile behavioral simulasyon
	@echo   make clean       -^> gecici dosyalar
	@echo   make clean-all   -^> tam temizlik

project: $(PROJ_FILE)

$(PROJ_FILE):
	$(RUN_VIVADO) project

synth: $(PROJ_FILE)
	$(RUN_VIVADO) synth

impl: $(PROJ_FILE)
	$(RUN_VIVADO) impl

bitstream: $(PROJ_FILE)
	$(RUN_VIVADO) bitstream

sim: $(PROJ_FILE)
	$(RUN_VIVADO) sim

clean:
	@-$(RMDIR) .Xil $(NULL)
	@-$(RMDIR) xsim.dir $(NULL)
	@-$(RMF) vivado*.log vivado*.jou vivado*.backup.log vivado*.backup.jou $(NULL)
	@-$(RMF) xvlog.log xvlog.pb xvhdl.log xvhdl.pb xelab.log xelab.pb $(NULL)
	@-$(RMF) xsim.log xsim.jou $(NULL)
	@-$(RMF) sim_dump.txt xsim_dump.txt $(NULL)
	@-$(RMF) webtalk*.log webtalk*.jou webtalk*.backup.log webtalk*.backup.jou $(NULL)
	@-$(RMF) tight_setup_hold_pins.txt usage_statistics_webtalk.html $(NULL)
	@echo Temizlendi.

clean-all: clean
	@-$(RMDIR) $(BUILD_DIR) $(NULL)
