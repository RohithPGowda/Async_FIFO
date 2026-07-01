class fifo_env #(parameter WIDTH=8, DEPTH=16);
    // Interface handle
    virtual async_fifo_if #(WIDTH) vif;

    // Components
    fifo_driver #(WIDTH, DEPTH)   driver;
    fifo_monitor #(WIDTH)         monitor;
    fifo_scoreboard #(WIDTH)      scoreboard;

    // Constructor
    function new(virtual async_fifo_if #(WIDTH) vif);
        this.vif = vif;
    endfunction

    // Build phase: create components
    function void build();
        driver    = new(vif);
        monitor   = new(vif);
        scoreboard = new(monitor.get_mon_mb(), driver.get_ref_mb());
    endfunction

    // Run phase: start the main processes
    task run();
        fork
            driver.run();
            monitor.run();
            scoreboard.run();
        join_none
    endtask
endclass
