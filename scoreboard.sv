class fifo_scoreboard #(parameter WIDTH=8);
    // Mailboxes from monitor and reference model
    mailbox #(transaction #(WIDTH)) mon_mb;
    mailbox #(transaction #(WIDTH)) ref_mb;

    // Internal queues to store transactions until matched
    transaction #(WIDTH) mon_queue[$];
    transaction #(WIDTH) ref_queue[$];

    // Constructor
    function new(mailbox #(transaction #(WIDTH)) mon_mb,
                 mailbox #(transaction #(WIDTH)) ref_mb);
        this.mon_mb = mon_mb;
        this.ref_mb = ref_mb;
    endfunction

    // Compare two transactions, return 1 if they match (simple example)
    function bit compare_transactions(transaction #(WIDTH) mon_tr,
                                       transaction #(WIDTH) ref_tr);
        return (mon_tr.w_en == ref_tr.w_en) &&
               (mon_tr.r_en == ref_tr.r_en) &&
               (mon_tr.exp_rdata == ref_tr.exp_rdata) &&
               (mon_tr.exp_full == ref_tr.exp_full) &&
               (mon_tr.exp_empty == ref_tr.exp_empty);
    endfunction

    // Main scoreboard run task
    task run();
        transaction #(WIDTH) mon_tr, ref_tr;

        forever begin
            // Try to get new transactions from both mailboxes (non-blocking)
            if (mon_mb.try_get(mon_tr))
                mon_queue.push_back(mon_tr);

            if (ref_mb.try_get(ref_tr))
                ref_queue.push_back(ref_tr);

            // Try to match transactions in order
            while (mon_queue.size() > 0 && ref_queue.size() > 0) begin
                mon_tr = mon_queue[0];
                ref_tr = ref_queue[0];

                if (compare_transactions(mon_tr, ref_tr)) begin
                    $display("Scoreboard MATCH: Transaction correct");
                end else begin
                    $error("Scoreboard MISMATCH! Monitor vs Reference Model differ");
                end

                // Remove matched transactions
                mon_queue.pop_front();
                ref_queue.pop_front();
            end

            // Small delay or wait for event to avoid tight loop
            #1;
        end
    endtask
endclass
