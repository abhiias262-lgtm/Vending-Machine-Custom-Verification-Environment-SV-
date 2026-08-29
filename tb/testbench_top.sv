`timescale 1ns/1ps
module testbench_top;
    controller_if vif();
    
    my_test t;
    
    //---------------------------------------------------
    // Clock Generation
    //---------------------------------------------------
    initial begin
        vif.clk = 0;
        forever #5 vif.clk = ~vif.clk;
    end
    
    //---------------------------------------------------
//     Reset Generation
    //---------------------------------------------------
    initial begin
        vif.rst =1;
        vif.sel_menu=0;
        vif.sel_product=0;
        vif.product_valid=0;
        vif.sel_quantity=0;
        vif.coin_valid=0;
        vif.insert_coin=0;
        vif.confirm_purchase=0;
        vif.confirm_trxn=0;
        vif.cancel=0;
        
        repeat(2) @(posedge vif.clk);
        vif.rst=0;
        end
        
        vending_machine_fsm DUT(
        .clk        (vif.clk),
        .rst        (vif.rst),
        .sel_menu   (vif.sel_menu),
        .sel_product(vif.sel_product),
        .product_valid(vif.product_valid),
        .sel_quantity(vif.sel_quantity),
        .coin_valid (vif.coin_valid),
        .insert_coin(vif.insert_coin),
        .confirm_purchase(vif.confirm_purchase),
        .confirm_trxn(vif.confirm_trxn),
        .cancel     (vif.cancel),
        .dispense_product(vif.dispense_product),
        .change     (vif.change),
        .product_out    (vif.product_out),
        .quantity_out   (vif.quantity_out)
        );
        
        //---------------------------------------------------
        // Test Execution
        //---------------------------------------------------
        initial begin
              t = new(vif);
    
            t.build();
    
            t.run();
    
        end


        
        //---------------------------------------------------
        // Timeout
        //---------------------------------------------------
        initial begin
            #5000;
            $display("------------------------------------");
            $display("Simulation Timeout");
            $display("------------------------------------");
            $finish;
        end
        
endmodule
