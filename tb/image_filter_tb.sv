`timescale 1ns/1ps

module image_filter_tb;
  logic clk = 0;
  always #5 clk = ~clk;

  image_stream_if #(8) bus(clk);

  image_filter_accel dut (
    .clk(clk),
    .rst_n(bus.rst_n),
    .in_valid(bus.in_valid),
    .in_ready(bus.in_ready),
    .in_pixel(bus.in_pixel),
    .filter_mode(bus.filter_mode),
    .out_valid(bus.out_valid),
    .out_ready(bus.out_ready),
    .out_pixel(bus.out_pixel)
  );

  int actual_fd;
  int pixel_count;
  int mode;

  covergroup image_cg @(posedge clk);
    cp_mode: coverpoint bus.filter_mode { bins pass = {0}; bins blur = {1}; bins sharpen = {2}; bins edge = {3}; }
    cp_pixel: coverpoint bus.in_pixel { bins low = {[0:31]}; bins mid = {[32:223]}; bins high = {[224:255]}; }
    cp_stall: coverpoint {bus.in_valid, bus.in_ready, bus.out_valid, bus.out_ready};
  endgroup

  image_cg cg = new();

  initial begin
    if (!$value$plusargs("MODE_ID=%d", mode)) mode = 1;
    actual_fd = $fopen("out/rtl_actual.hex", "w");
    bus.rst_n = 0;
    bus.in_valid = 0;
    bus.out_ready = 1;
    bus.in_pixel = 0;
    bus.filter_mode = mode[1:0];
    repeat (4) @(posedge clk);
    bus.rst_n = 1;

    for (pixel_count = 0; pixel_count < 64; pixel_count++) begin
      @(posedge clk);
      bus.in_valid <= 1;
      bus.in_pixel <= pixel_count[7:0] * 3;
      bus.out_ready <= (pixel_count % 7 != 0);
      wait (bus.in_ready);
    end

    @(posedge clk);
    bus.in_valid <= 0;
    bus.out_ready <= 1;
    repeat (20) @(posedge clk);
    $fclose(actual_fd);
    $finish;
  end

  always @(posedge clk) begin
    if (bus.rst_n && bus.out_valid && bus.out_ready) begin
      $fdisplay(actual_fd, "%02x", bus.out_pixel);
    end
  end
endmodule

