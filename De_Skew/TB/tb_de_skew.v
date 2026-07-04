`include "../RTL/de_skew2.v"
module tb_de_skew ();
  reg i_clock;
  reg [3:0] i_stream1;
  reg [3:0] i_stream2;
  wire [7:0] o_stream;
  wire o_aligned;
  de_skew2 uut (
      i_clock,
      i_stream1,
      i_stream2,
      o_stream,
      o_aligned
  );
  always #2 i_clock = ~i_clock;
  initial begin
    i_clock   = 0;
    i_stream1 = 0;
    i_stream2 = 0;
    @(posedge i_clock);
    i_stream1 = 4'hD;
    i_stream2 = 4'hD;
    @(posedge i_clock);
    i_stream1 = 4'hA;
    i_stream2 = 4'h2;
    @(posedge i_clock);
    i_stream1 = 4'h2;
    i_stream2 = 4'h6;
    @(posedge i_clock);
    i_stream1 = 4'hB;
    i_stream2 = 4'hA;
    @(posedge i_clock);
    i_stream1 = 4'hD;
    i_stream2 = 4'hC;
    @(posedge i_clock);
    i_stream1 = 4'hF;
    i_stream2 = 4'h9;
    @(posedge i_clock);
    i_stream1 = 4'h6;
    i_stream2 = 4'hD;
    @(posedge i_clock);
    i_stream1 = 4'h9;
    i_stream2 = 4'hF;
    @(posedge i_clock);
    i_stream1 = 4'hC;
    i_stream2 = 4'h3;
    @(posedge i_clock);
    i_stream1 = 4'h7;
    i_stream2 = 4'h6;
    @(posedge i_clock);
    i_stream1 = 4'h6;
    i_stream2 = 4'hB;
    $monitor("o_stream=%h", o_stream);
  end
endmodule

