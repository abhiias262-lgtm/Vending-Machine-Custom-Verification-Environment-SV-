`timescale 1ns/1ps
class monitor;
    transaction tr;
    mailbox #(transaction) mon2scb;
    virtual controller_if vif;
    
        function new(mailbox #(transaction) mon2scb,virtual controller_if vif);
            this.mon2scb = mon2scb;
            this.vif = vif;
        endfunction
        
    task run();
        forever begin
        @(posedge vif.clk)
        if(vif.sel_menu)begin
            tr=new();
            observe_transaction();
            mon2scb.put(tr);
            $display("------------------------------------------------------------------------------------------------------------------");
            $display("[MON]  sel_menu=%0b, sel_product=%0d, sel_quantity=%0d, coin_valid=%0d, confirm_purchase=%0b,confirm_trxn=%0b, cancel=%0b, change=%0d, dispense_product=%0b "
            ,tr.sel_menu,tr.sel_product,tr.sel_quantity,tr.coin_valid,tr.confirm_purchase,tr.confirm_trxn,tr.cancel,tr.change,tr.dispense_product);
            end
         end   
    endtask
    
    task observe_transaction;
        bit transaction_done;
        bit busy_prev;
        transaction_done=0;
        busy_prev = 1'b1;
        // We just saw sel_menu accepted, so the DUT is about to (or has
        // already) gone busy=1. Seed busy_prev=1 so we don't falsely
        // conclude "done" on the very first sample before busy rises.
        while(!transaction_done)begin
            @(posedge vif.clk)
            observe_product(vif.product_valid,vif.sel_product);
            observe_quantity(vif.sel_quantity);
            observe_coins(vif.coin_valid,vif.insert_coin);
            if (vif.cancel)
                            tr.cancel = 1;
            if (vif.confirm_purchase)
                            tr.confirm_purchase = 1;
            if (vif.confirm_trxn)
                            tr.confirm_trxn = 1;
                                
            observe_DUT_result();
//            if (vif.dispense_product && vif.change != 0)
//                  transaction_done=1'b1;
//            else
//                    transaction_done=1'b0;
//            end
            if (busy_prev && !vif.busy)
                  transaction_done=1'b1;
            busy_prev = vif.busy;
            end
            
    endtask


    
    task observe_product(input logic valid,input logic [1:0] product);
        if(valid)
            tr.sel_product = product;
    endtask
    
    task observe_quantity(input logic [1:0]quantity);
        if(quantity < 4 && quantity >0)
            tr.sel_quantity = quantity;
    endtask
    
    function automatic coin_type_e code_coin(input logic [1:0] coin);
        case(coin)
           2'b00:
                return COIN_5;
           2'b01:
                return COIN_10;
           2'b10:
                return COIN_20;
           2'b11:
                return COIN_INVALID;
           default:
                return COIN_INVALID;
        endcase
    endfunction
    
    task observe_coins(input logic coin_valid,input logic [1:0] coin );
    
        if(coin_valid)
            tr.coin_sequence.push_back(code_coin(coin));
      
    endtask
    
    task observe_DUT_result;
        tr.dispense_product = vif.dispense_product;
        tr.change = vif.change;
        tr.product_out = vif.product_out;
        tr.quantity_out = vif.quantity_out;
        
    endtask


    


endclass 