
module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 3
)(
    input  logic                  wr_clk,
    input  logic                  rd_clk,
    input  logic                  rst_n,

    input  logic                  wr_en,
    input  logic                  rd_en,

    input  logic [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout,

    output logic                  full,
    output logic                  empty
);

    localparam DEPTH = 1 << ADDR_WIDTH;

    // FIFO memory
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Binary and Gray pointers
    logic [ADDR_WIDTH:0] wbin, rbin;
    logic [ADDR_WIDTH:0] wgray, rgray;

    // Synchronized Gray pointers
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] rgray_sync1;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] rgray_sync2;

    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] wgray_sync1;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] wgray_sync2;

    // Next pointer calculations
    logic [ADDR_WIDTH:0] wbin_next, rbin_next;
    logic [ADDR_WIDTH:0] wgray_next, rgray_next;

    logic full_next, empty_next;

    // Binary to Gray conversion
    function automatic logic [ADDR_WIDTH:0]
        bin2gray(input logic [ADDR_WIDTH:0] binary);

        return (binary >> 1) ^ binary;

    endfunction

    // Next pointer calculations
    always_comb begin

        wbin_next = wbin + (wr_en && !full);
        rbin_next = rbin + (rd_en && !empty);

        wgray_next = bin2gray(wbin_next);
        rgray_next = bin2gray(rbin_next);

        // Full detection
        full_next =
            (wgray_next ==
            {~rgray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
              rgray_sync2[ADDR_WIDTH-2:0]});

        // Empty detection
        empty_next = (rgray_next == wgray_sync2);

    end

    // Write clock domain
    always_ff @(posedge wr_clk or negedge rst_n) begin

        if (!rst_n) begin

            wbin  <= '0;
            wgray <= '0;
            full  <= 1'b0;

        end
        else begin

            if (wr_en && !full)
                mem[wbin[ADDR_WIDTH-1:0]] <= din;

            wbin  <= wbin_next;
            wgray <= wgray_next;
            full  <= full_next;

        end

    end

    // Read clock domain
    always_ff @(posedge rd_clk or negedge rst_n) begin

        if (!rst_n) begin

            rbin  <= '0;
            rgray <= '0;
            dout  <= '0;
            empty <= 1'b1;

        end
        else begin

            if (rd_en && !empty)
                dout <= mem[rbin[ADDR_WIDTH-1:0]];

            rbin  <= rbin_next;
            rgray <= rgray_next;
            empty <= empty_next;

        end

    end

    // Synchronize read pointer into write domain
    always_ff @(posedge wr_clk or negedge rst_n) begin

        if (!rst_n) begin

            rgray_sync1 <= '0;
            rgray_sync2 <= '0;

        end
        else begin

            rgray_sync1 <= rgray;
            rgray_sync2 <= rgray_sync1;

        end

    end

    // Synchronize write pointer into read domain
    always_ff @(posedge rd_clk or negedge rst_n) begin

        if (!rst_n) begin

            wgray_sync1 <= '0;
            wgray_sync2 <= '0;

        end
        else begin

            wgray_sync1 <= wgray;
            wgray_sync2 <= wgray_sync1;

        end

    end

endmodule
