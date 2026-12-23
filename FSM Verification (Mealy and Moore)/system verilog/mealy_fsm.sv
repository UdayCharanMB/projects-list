
module mealy_fsm (
    input  logic clk,
    input  logic rst,
    input  logic din,
    output logic mealy_out
);

    // FSM state declaration
    typedef enum logic [1:0] {
        S0 = 2'b00,
        S1 = 2'b01,
        S2 = 2'b10,
        S3 = 2'b11
    } state_t;

    state_t current_state, next_state;

    // Sequential state register
    always_ff @(posedge clk) begin
        if (rst)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // Combinational next-state and output logic
    always_comb begin

        next_state = current_state;
        mealy_out  = 1'b0;

        case (current_state)

            S0: begin
                if (din)
                    next_state = S1;
                else
                    next_state = S0;
            end

            S1: begin
                if (din)
                    next_state = S1;
                else
                    next_state = S2;
            end

            S2: begin
                if (din)
                    next_state = S3;
                else
                    next_state = S0;
            end

            S3: begin
                if (din) begin
                    mealy_out = 1'b1;
                    next_state = S1;
                end
                else begin
                    next_state = S2;
                end
            end

            default: begin
                next_state = S0;
                mealy_out = 1'b0;
            end

        endcase

    end

endmodule
