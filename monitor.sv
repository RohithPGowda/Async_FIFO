class fifo_monitor #(parameter WIDTH=8);
    // Interface handle
    virtual async_fifo_if #(WIDTH) vif;

    // Mailbox for transactions to scoreboard
    mailbox #(transaction #(WIDTH)) trans_mb;

    // Constructor
    function new(virtual async_fifo_if #(WIDTH) vif);
        this.vif = vif;
        trans_mb = new();
    endfunction

    // Write side monitoring process
    task monitor_write();
        transaction #(WIDTH) tr;
        forever begin
            @(posedge vif.wclk);
            tr = new();

            tr.wrst_n = vif.wrst_n;
            tr.w_en   = vif.w_en;
            tr.wdata  = vif.wdata;
            tr.exp_full = vif.full;

            trans_mb.put(tr);  // enqueue transaction
        end
    endtask

    // Read side monitoring process
    task monitor_read();
        transaction #(WIDTH) tr;
        forever begin
            @(posedge vif.rclk);
            tr = new();

            tr.rrst_n    = vif.rrst_n;
            tr.r_en      = vif.r_en;
            tr.exp_empty = vif.empty;
            tr.exp_rdata = vif.rdata;

            trans_mb.put(tr);  // enqueue transaction
        end
    endtask

    // Start both monitors concurrently
    task run();
        fork
            monitor_write();
            monitor_read();
        join_none
    endtask
endclass
