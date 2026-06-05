# Image Processing Accelerator Verification

Verification project for a streaming RTL image filtering accelerator. The environment combines SystemVerilog testbenches, SVA protocol checks, and a Python/OpenCV golden model for pixel-accurate comparison across image sizes and filter configurations.

## Highlights

- Verilog RTL model for a streaming convolution-style image filter block
- SystemVerilog interface and testbench for valid/ready image streams
- SVA checks for reset, handshake stability, output latency, and invalid input sequences
- Python/OpenCV golden model for blur, sharpen, and edge-style filter expectations
- Directed and randomized test generation for boundary pixels, saturation, padding, and stalls

## Project Layout

```text
.
├── rtl/image_filter_accel.v
├── tb/image_stream_if.sv
├── tb/image_filter_tb.sv
├── scripts/golden_model.py
├── scripts/compare_pixels.py
├── verif/coverage_plan.md
└── Makefile
```

## Quick Start

Generate software reference vectors:

```bash
python scripts/golden_model.py --width 8 --height 8 --mode blur --out out
```

Dry-run simulation command:

```bash
make test SIM=dryrun MODE=blur WIDTH=8 HEIGHT=8
```

Run with a simulator after adapting `SIM` to your toolchain:

```bash
make test SIM=iverilog MODE=sharpen
```

## Verification Scope

- Boundary pixels and zero-padding behavior
- Saturation for high-intensity convolution results
- Valid/ready stalls on both input and output streams
- Reset while a frame is partially processed
- Filter mode coverage across blur, sharpen, edge, and passthrough

