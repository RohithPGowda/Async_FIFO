class fifo_test #(parameter WIDTH=8, DEPTH=16);
    // Virtual interface handle
    virtual async_fifo_if #(WIDTH) vif;

    // Environment instance
    fifo_env #(WIDTH, DEPTH) env;

    // Constructor
    function new(virtual async_fifo_if #(WIDTH) vif);
        this.vif = vif;
    endfunction

    // Test run task
    task run_test();
        // Create environment and build
        env = new(vif);
        env.build();

        // Start the environment
        env.run();

        // Run simulation for a fixed time or add your own stop condition
        #(10000);

        // You can add any check or report here
        $display("Test completed.");
        $finish;
    endtask
endclass
