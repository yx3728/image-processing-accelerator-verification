# Image Accelerator Coverage Plan

## Functional Coverage

- Filter mode: pass, blur, sharpen, edge
- Image dimension bins: tiny, VGA-like, odd width, non-square
- Pixel range bins: low, mid, high, saturation trigger
- Boundary position: first row, last row, first column, last column
- Pipeline behavior: no stall, input stall, output stall, reset during frame

## Directed Tests

- All-zero image
- All-maximum image
- Horizontal gradient
- Alternating checkerboard pixels
- Reset after a partially transmitted row

## Scoreboard Strategy

Python/OpenCV golden output is emitted as hex vectors. The SystemVerilog testbench writes RTL output vectors, and `compare_pixels.py` reports first mismatches plus aggregate mismatch count.

