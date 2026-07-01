class transaction #(parameter WIDTH=8);
    // Write domain inputs (rand)
    rand logic        wrst_n;
    rand logic        w_en;
    rand logic [WIDTH-1:0] wdata;

    // Read domain inputs (rand)
    rand logic        rrst_n;
    rand logic        r_en;

    // Expected outputs (non-rand)
    logic             exp_full;
    logic             exp_empty;
    logic [WIDTH-1:0] exp_rdata;

    // Reset constraints (1% reset probability)
    constraint reset_c {
        wrst_n dist { 0 := 1, 1 := 99 };
        rrst_n dist { 0 := 1, 1 := 99 };
    }

    // Valid data constraints
    constraint valid_wdata {
        if (w_en) wdata != '0;  // Prevent all-0 writes
    }
endclass
