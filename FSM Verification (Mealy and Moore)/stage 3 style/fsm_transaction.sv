class fsm_transaction;

    rand bit din;
    rand bit rst;

    bit mealy_out;
    bit moore_out;

    int transaction_id;

    // Reset should be relatively infrequent
    constraint reset_distribution {
        rst dist {
            0 := 95,
            1 := 5
        };
    }

    function void display(string message);

        $display(
            "[%s] ID=%0d RESET=%0b DIN=%0b MEALY=%0b MOORE=%0b",
            message,
            transaction_id,
            rst,
            din,
            mealy_out,
            moore_out
        );

    endfunction

endclass
