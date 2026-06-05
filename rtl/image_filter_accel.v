module image_filter_accel #(
  parameter PIXEL_W = 8
) (
  input  wire               clk,
  input  wire               rst_n,
  input  wire               in_valid,
  output wire               in_ready,
  input  wire [PIXEL_W-1:0] in_pixel,
  input  wire [1:0]         filter_mode,
  output reg                out_valid,
  input  wire               out_ready,
  output reg  [PIXEL_W-1:0] out_pixel
);
  localparam MODE_PASS    = 2'd0;
  localparam MODE_BLUR    = 2'd1;
  localparam MODE_SHARPEN = 2'd2;
  localparam MODE_EDGE    = 2'd3;

  reg [PIXEL_W-1:0] prev0;
  reg [PIXEL_W-1:0] prev1;
  reg [PIXEL_W-1:0] stage_pixel;
  reg [1:0]         stage_mode;
  reg               stage_valid;

  assign in_ready = !stage_valid || (out_ready && out_valid);

  function [PIXEL_W-1:0] sat8;
    input integer value;
    begin
      if (value < 0) sat8 = 0;
      else if (value > 255) sat8 = 8'hff;
      else sat8 = value[PIXEL_W-1:0];
    end
  endfunction

  function [PIXEL_W-1:0] apply_filter;
    input [PIXEL_W-1:0] a;
    input [PIXEL_W-1:0] b;
    input [PIXEL_W-1:0] c;
    input [1:0] mode;
    integer result;
    begin
      case (mode)
        MODE_BLUR:    result = (a + b + c) / 3;
        MODE_SHARPEN: result = (2 * c) - b;
        MODE_EDGE:    result = (c > b) ? (c - b) : (b - c);
        default:      result = c;
      endcase
      apply_filter = sat8(result);
    end
  endfunction

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      prev0 <= 0;
      prev1 <= 0;
      stage_pixel <= 0;
      stage_mode <= 0;
      stage_valid <= 0;
      out_valid <= 0;
      out_pixel <= 0;
    end else begin
      if (in_valid && in_ready) begin
        stage_pixel <= in_pixel;
        stage_mode <= filter_mode;
        stage_valid <= 1'b1;
        prev1 <= prev0;
        prev0 <= in_pixel;
      end else if (out_ready && out_valid) begin
        stage_valid <= 1'b0;
      end

      if (stage_valid && (!out_valid || out_ready)) begin
        out_pixel <= apply_filter(prev1, prev0, stage_pixel, stage_mode);
        out_valid <= 1'b1;
      end else if (out_ready) begin
        out_valid <= 1'b0;
      end
    end
  end
endmodule

