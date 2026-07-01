class fifo_driver #(parameter WIDTH=8, DEPTH=16);

    // Virtual interface handle
    virtual async_fifo_if #(WIDTH) vif;

    // Reference model instance
    fifo_ref_model #(WIDTH, DEPTH) ref_model;

    // Constructor
    function new(virtual async_fifo_if #(WIDTH) vif);
        this.vif = vif;
        this.ref_model = new();
    endfunction

    // Task to drive write interface
    task drive_write(transaction #(WIDTH) tr);
        @(posedge vif.wclk);
        vif.wrst_n <= tr.wrst_n;
        vif.w_en   <= tr.w_en;
        vif.wdata  <= tr.wdata;

        // Update reference model with write
        ref_model.write(tr.w_en, tr.wdata);
    endtask

    // Task to drive read interface
    task drive_read(transaction #(WIDTH) tr);
        @(posedge vif.rclk);
        vif.rrst_n <= tr.rrst_n;
        vif.r_en   <= tr.r_en;

        // Update reference model with read
        ref_model.read(tr.r_en);
    endtask

    // Run driver: generate and drive transactions continuously
    task run();
        transaction #(WIDTH) tr;

        forever begin
            tr = new();
            if (!tr.randomize()) $fatal("Randomization failed in driver");

            drive_write(tr);
            drive_read(tr);

            // Optional delay (to avoid tight loop)
            @(posedge vif.wclk);
        end
    endtask

    // Provide reference model mailbox to scoreboard
    function mailbox #(transaction #(WIDTH)) get_ref_mb();
        return ref_model.trans_mb;
    endfunction
endclass

endclass
