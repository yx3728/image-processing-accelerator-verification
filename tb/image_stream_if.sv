interface image_stream_if #(parameter int PIXEL_W = 8) (input logic clk);
  logic rst_n;
  logic in_valid;
  logic in_ready;
  logic [PIXEL_W-1:0] in_pixel;
  logic [1:0] filter_mode;
  logic out_valid;
  logic out_ready;
  logic [PIXEL_W-1:0] out_pixel;

  property input_stable_when_stalled;
    @(posedge clk) disable iff (!rst_n)
      in_valid && !in_ready |=> $stable(in_pixel) && $stable(filter_mode);
  endproperty

  property output_stable_when_stalled;
    @(posedge clk) disable iff (!rst_n)
      out_valid && !out_ready |=> $stable(out_pixel);
  endproperty

  property reset_drops_valid;
    @(posedge clk) !rst_n |=> !out_valid;
  endproperty

  a_input_stable_when_stalled: assert property(input_stable_when_stalled);
  a_output_stable_when_stalled: assert property(output_stable_when_stalled);
  a_reset_drops_valid: assert property(reset_drops_valid);
endinterface

