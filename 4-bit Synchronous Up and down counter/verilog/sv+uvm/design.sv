module sync_updown_counter #(parameter N = 4) (
  input  logic         clk,
  input  logic         rst_n,
  input  logic         load,
  input  logic         up_down,
  input  logic         enable,
  input  logic [N-1:0] data_in,
  output logic [N-1:0] count,
  output logic         tc,
  output logic         z
);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)      count <= '0;
    else if (load)   count <= data_in;
    else if (enable) count <= up_down ? count + 1'b1 : count - 1'b1;
  end

  assign tc = (up_down  && (count == {N{1'b1}})) || (!up_down && (count == '0));
  assign z  = (count == '0);

endmodule
