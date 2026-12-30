module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 3
)(
    input  wire                  wr_clk,
    input  wire                  rd_clk,
    input  wire                  rst_n,

    input  wire                  wr_en,
    input  wire                  rd_en,

    input  wire [DATA_WIDTH-1:0] din,
    output reg  [DATA_WIDTH-1:0] dout,

    output reg                   full,
    output reg                   empty
);

    // FIFO depth = 2^ADDR_WIDTH
    localparam DEPTH = (1 << ADDR_WIDTH);

    // FIFO memory
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Binary pointers: one extra bit for wrap detection
    reg [ADDR_WIDTH:0] wbin, rbin;

    // Gray-code pointers
    reg [ADDR_WIDTH:0] wgray, rgray;

    // Synchronizer registers
    reg [ADDR_WIDTH:0] rgray_sync1, rgray_sync2;
    reg [ADDR_WIDTH:0] wgray_sync1, wgray_sync2;

    // Next pointer values
    wire [ADDR_WIDTH:0] wbin_next;
    wire [ADDR_WIDTH:0] rbin_next;

    wire [ADDR_WIDTH:0] wgray_next;
    wire [ADDR_WIDTH:0] rgray_next;

    // ------------------------------------------------
    // Binary to Gray conversion
    // ------------------------------------------------

    assign wbin_next =
        wbin + ((wr_en && !full) ? 1'b1 : 1'b0);

    assign rbin_next =
        rbin + ((rd_en && !empty) ? 1'b1 : 1'b0);

    assign wgray_next = (wbin_next >> 1) ^ wbin_next;
    assign rgray_next = (rbin_next >> 1) ^ rbin_next;

    // ------------------------------------------------
    // Write clock domain
    // ------------------------------------------------

    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n) begin
            wbin  <= 0;
            wgray <= 0;
            full  <= 0;
        end
        else begin
            if (wr_en && !full) begin
                mem[wbin[ADDR_WIDTH-1:0]] <= din;
            end

            wbin  <= wbin_next;
            wgray <= wgray_next;

            // Full detection
            full <= (wgray_next ==
                    {~rgray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
                      rgray_sync2[ADDR_WIDTH-2:0]});
        end
    end

    // ------------------------------------------------
    // Read clock domain
    // ------------------------------------------------

    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n) begin
            rbin  <= 0;
            rgray <= 0;
            dout  <= 0;
            empty <= 1;
        end
        else begin
            if (rd_en && !empty) begin
                dout <= mem[rbin[ADDR_WIDTH-1:0]];
            end

            rbin  <= rbin_next;
            rgray <= rgray_next;

            // Empty detection
            empty <= (rgray_next == wgray_sync2);
        end
    end

    // ------------------------------------------------
    // Synchronize read pointer into write domain
    // ------------------------------------------------

    always @(posedge wr_clk or negedge rst_n) begin
        if (!rst_n) begin
            rgray_sync1 <= 0;
            rgray_sync2 <= 0;
        end
        else begin
            rgray_sync1 <= rgray;
            rgray_sync2 <= rgray_sync1;
        end
    end

    // ------------------------------------------------
    // Synchronize write pointer into read domain
    // ------------------------------------------------

    always @(posedge rd_clk or negedge rst_n) begin
        if (!rst_n) begin
            wgray_sync1 <= 0;
            wgray_sync2 <= 0;
        end
        else begin
            wgray_sync1 <= wgray;
            wgray_sync2 <= wgray_sync1;
        end
    end

endmodule
