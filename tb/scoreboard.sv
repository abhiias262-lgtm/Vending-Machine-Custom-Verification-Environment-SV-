`timescale 1ns/1ps
class scoreboard;

    mailbox #(transaction) gen2scb;
    mailbox #(transaction) mon2scb;

    transaction expected_tr;
    transaction actual_tr;


    function new(mailbox #(transaction) gen2scb,mailbox #(transaction) mon2scb);

        this.gen2scb = gen2scb;
        this.mon2scb = mon2scb;

    endfunction
    
    task run();
    
        forever begin
           
            gen2scb.get(expected_tr);
    
            mon2scb.get(actual_tr);
            $display("------------------------------------------------------------------------------------------------------------------");
            $display("[SCB]  sel_menu=%0b, product_valid=%0b, sel_product=%0d, sel_quantity=%0d, coin_valid=%0d, confirm_purchase=%0b,confirm_trxn=%0b, cancel=%0b, change=%0d, dispense_product=%0b "
            ,actual_tr.sel_menu,actual_tr.product_valid,actual_tr.sel_product,actual_tr.sel_quantity,actual_tr.coin_valid,actual_tr.confirm_purchase,actual_tr.confirm_trxn,actual_tr.cancel,actual_tr.change,actual_tr.dispense_product);
    
            compare_transactions();
    
        end
    
    endtask
    
    task compare_transactions();
    
        bit pass;
        pass = 1'b1;
    
    
        if (expected_tr.expected_dispense!= actual_tr.dispense_product) begin
            $display("EXPECTED DISPENSE=%0b",expected_tr.expected_dispense);
            $display("ACTUAL DISPENSE=%0b",actual_tr.dispense_product);
            $error("[SCB] DISPENSE MISMATCH");
            pass = 1'b0;
    
        end
    
    
        if (expected_tr.expected_product!= actual_tr.product_out) begin
            $display("EXPECTED PRODUCT=%0b",expected_tr.expected_product);
            $display("ACTUAL PRODUCT=%0b",actual_tr.product_out);
            $error("[SCB] PRODUCT MISMATCH");
            pass = 1'b0;
    
        end
    
    
        if (expected_tr.expected_quantity!= actual_tr.quantity_out) begin
            $display("EXPECTED QUANTITY=%0b",expected_tr.expected_quantity);
            $display("ACTUAL QUANTITY=%0b",actual_tr.quantity_out);
            $error("[SCB] QUANTITY MISMATCH");
            pass = 1'b0;
    
        end
    
    
        if (expected_tr.expected_change!= actual_tr.change) begin
            $display("EXPECTED CHANGE=%0b",expected_tr.expected_change);
            $display("ACTUAL CHANGE=%0b",actual_tr.change);
            $error("[SCB] CHANGE MISMATCH");
            pass = 1'b0;
        end
    
    
        if (pass)
            $display("[SCB] TRANSACTION PASS ");
        else
            $display("[SCB] TRANSACTION FAIL ");
    
    endtask
    
    


endclass