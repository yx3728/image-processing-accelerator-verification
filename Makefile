SIM ?= dryrun
MODE ?= blur
WIDTH ?= 8
HEIGHT ?= 8
FILES := rtl/image_filter_accel.v tb/image_stream_if.sv tb/image_filter_tb.sv

.PHONY: vectors test compare clean

vectors:
	python scripts/golden_model.py --width $(WIDTH) --height $(HEIGHT) --mode $(MODE) --out out

test: vectors
	@mkdir -p logs work
ifeq ($(SIM),dryrun)
	@echo "[dryrun] simulate mode=$(MODE) width=$(WIDTH) height=$(HEIGHT)"
	@echo "[dryrun] files: $(FILES)"
else ifeq ($(SIM),iverilog)
	iverilog -g2012 -o work/image_filter_tb $(FILES)
	vvp work/image_filter_tb +MODE=$(MODE) +WIDTH=$(WIDTH) +HEIGHT=$(HEIGHT)
else
	$(error Unsupported SIM=$(SIM). Use dryrun or iverilog.)
endif

compare:
	python scripts/compare_pixels.py --expected out/expected.hex --actual out/rtl_actual.hex

clean:
	rm -rf work logs out vectors *.vcd *.fst

