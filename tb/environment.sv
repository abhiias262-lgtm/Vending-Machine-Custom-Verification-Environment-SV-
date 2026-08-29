`timescale 1ns/1ps
class environment;

    generator gen;

    driver drv;

    monitor mon;

    scoreboard scb;

    mailbox #(transaction)gen2drv;

    mailbox #(transaction)mon2scb;
    
    mailbox #(transaction)gen2scb;
    
    

    virtual controller_if vif;

    function new(virtual controller_if vif);
        this.vif = vif;
    endfunction

    task build();

        gen2drv = new();

        mon2scb = new();
        
        gen2scb = new();

        gen = new(gen2drv,gen2scb);

        drv = new(gen2drv,vif);

        mon = new(mon2scb,vif);

        scb = new(mon2scb,gen2scb);

    endtask

    task run();
         $display("ENV START");
        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
        join_none
//        disable fork;
    endtask
endclass
