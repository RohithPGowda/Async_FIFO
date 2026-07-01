class fifo_driver #(parameter WIDTH=8, DEPTH=16);
    // Interface handle
    virtual async_fifo_if #(WIDTH) vif;

    // Reference model instance
    fifo_ref_model #(WIDTH, DEPTH) ref_model;

    // Constructor
    function new(virtual async_fifo_if #(WIDTH) vif);
        this.vif = vif;
        ref_model = new();
    endfunction

    // Task to drive writes and update reference model
    task drive_write(transaction #(WIDTH) tr);
        @(posedge vif.wclk);
        vif.wrst_n <= tr.wrst_n;
        vif.w_en   <= tr.w_en;
        vif.wdata  <= tr.wdata;

        // Update reference model write side
        ref_model.write(tr.w_en, tr.wdata);
    endtask

    // Task to drive reads and update reference model
    task drive_read(transaction #(WIDTH) tr);
        @(posedge vif.rclk);
        vif.rrst_n <= tr.rrst_n;
        vif.r_en   <= tr.r_en;

        // Update reference model read side
        ref_model.read(tr.r_en);
    endtask

    // Main driving process (forked in testbench)
    task run();
        transaction #(WIDTH) tr = new();

        forever begin
            if (!tr.randomize()) $error("Failed to randomize transaction");

            drive_write(tr);
            drive_read(tr);

            // Wait one cycle on write clock (adjust as needed)
            @(posedge vif.wclk);
        end
    endtask

    // Access mailbox for scoreboard
    function mailbox #(transaction #(WIDTH)) get_ref_mb();
        return ref_model.trans_mb;
    endfunction
endclass
