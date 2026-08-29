`timescale 1ns/1ps
class my_test;

    environment env;

    virtual controller_if vif;

    function new(virtual controller_if vif);

        this.vif = vif;

    endfunction

    task build();

        env = new(vif);

        env.build();

    endtask

    task run();

        env.run();

    endtask

endclass

