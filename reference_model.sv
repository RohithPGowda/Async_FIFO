class fifo_ref_model #(parameter WIDTH=8, DEPTH=16);
    // Internal memory storage
    logic [WIDTH-1:0] mem [0:DEPTH-1];

    int unsigned wptr = 0;
    int unsigned rptr = 0;
    int unsigned count = 0;

    // Full and empty flags
    logic full = 0;
    logic empty = 1;

    // Output read data
    logic [WIDTH-1:0] rdata = '0;

    // Mailbox for scoreboard transactions
    mailbox #(transaction #(WIDTH)) trans_mb;

    // Constructor
    function new();
        trans_mb = new();
    endfunction

    // Write operation: mimic write side of FIFO
    task write(logic w_en, logic [WIDTH-1:0] wdata);
        if (w_en && !full) begin
            mem[wptr] = wdata;
            wptr = (wptr + 1) % DEPTH;
            count++;
            empty = 0;
            full = (count == DEPTH);
        end

        // Send transaction to scoreboard: write side
        transaction #(WIDTH) tr = new();
        tr.w_en = w_en;
        tr.wdata = wdata;
        tr.exp_full = full;
        trans_mb.put(tr);
    endtask

    // Read operation: mimic read side of FIFO
    task read(logic r_en);
        logic [WIDTH-1:0] read_data;

        if (r_en && !empty) begin
            read_data = mem[rptr];
            rptr = (rptr + 1) % DEPTH;
            count--;
            full = 0;
            empty = (count == 0);
        end else begin
            read_data = '0;
        end
        rdata = read_data;

        // Send transaction to scoreboard: read side
        transaction #(WIDTH) tr = new();
        tr.r_en = r_en;
        tr.exp_empty = empty;
        tr.exp_rdata = rdata;
        trans_mb.put(tr);
    endtask
endclass
