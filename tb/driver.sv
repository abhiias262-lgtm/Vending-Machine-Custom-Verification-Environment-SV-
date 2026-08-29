`timescale 1ns/1ps
class driver;
    transaction tr;
    mailbox #(transaction) gen2drv;
    virtual controller_if vif;

   
    
    function new(mailbox #(transaction) gen2drv,virtual controller_if vif);
        this.gen2drv=gen2drv;
        this.vif = vif;
    endfunction
    
    
    task run();
    reset_signal();
    forever begin 
        gen2drv.get(tr);

        drive_transaction(tr);
        $display("------------------------------------------------------------------------------------------------------------------");
        $display("[DRV]  sel_menu=%0b, product_valid=%0b, sel_product=%0d, sel_quantity=%0d, coin_valid=%0d, confirm_purchase=%0b,confirm_trxn=%0b, cancel=%0b, change=%0d, dispense_product=%0b "
        ,vif.sel_menu,vif.product_valid,vif.sel_product,vif.sel_quantity,vif.coin_valid,vif.confirm_purchase,
        vif.confirm_trxn,vif.cancel,vif.change,vif.dispense_product);
    end
    
    
    endtask
    
    
    task drive_transaction(transaction tr);
    
        drive_menu();
        drive_product(tr.sel_product);
        drive_quantity(tr.sel_quantity);
        case (tr.scenario)
               EXACT_PAYMENT,OVERPAYMENT: begin
                   drive_confirm_purchase();
                   drive_coins(tr.coin_sequence);
                   drive_final_confirmation();
               end
               CANCEL_TRANSACTION: begin
       
                   drive_confirm_purchase();
                   drive_coins(tr.coin_sequence);
                   drive_cancel();
       
               end
               TIMEOUT_TRANSACTION: begin
       
                   drive_confirm_purchase();
                   drive_coins(tr.coin_sequence);
                   wait_for_idle();

                   
       
               end
               INVALID_COIN: begin
       
                   drive_confirm_purchase();
                   drive_coins(tr.coin_sequence);
                   
                   drive_cancel();//
                   // Don't blindly confirm until we define
                   // expected invalid-coin behavior.
               end
               
               INVALID_QUANTITY: begin
                        drive_cancel();
                           // DUT must reject quantity in QUANTITY_SELECT.
                           // Don't proceed as if it were valid.
                       end
               
                   endcase
                   
                   wait_for_idle();
               
               endtask
               
               
    task wait_for_idle();
           wait (vif.busy == 1'b1);
           wait (vif.busy == 1'b0);
    endtask
    
    task reset_signal();
        vif.sel_menu <=0;
        vif.sel_product <=0;
        vif.product_valid <=0;
        vif.sel_quantity <=0;
        vif.confirm_purchase <=0;
        vif.confirm_trxn <=0;
        vif.cancel <=0;
        vif.coin_valid <=0;
        vif.insert_coin <=0;
        
    endtask
    
    task drive_cancel();
    
        @(posedge vif.clk);
        vif.cancel <= 1'b1;
    
        @(posedge vif.clk);
        vif.cancel <= 1'b0;
    
    endtask
   
   
    task drive_menu();
        @(posedge vif.clk);
        vif.sel_menu <= 1'b1;
        
        @(posedge vif.clk);
         vif.sel_menu <= 1'b0;
    endtask
    
    task drive_product(input logic [1:0] product);
        @(posedge vif.clk);
        vif.sel_product <= product;
        vif.product_valid <= 1'b1;
        
        @(posedge vif.clk);
        vif.product_valid <= 1'b0;
    endtask
    
   task drive_quantity(input logic [1:0] quantity);
    
        @(posedge vif.clk);
        vif.sel_quantity <= quantity;
    endtask
    
    
    task drive_confirm_purchase();
        @(posedge vif.clk);
        vif.confirm_purchase <= 1'b1;
        @(posedge vif.clk);
        vif.confirm_purchase <= 1'b0;
    endtask
    
    function automatic logic [1:0] encode_coin(coin_type_e coin);
        case(coin)
            COIN_5:
                return 2'b00;
            COIN_10:
                return 2'b01;
            COIN_20:
                return 2'b10;
            COIN_INVALID:
                return 2'b11;
            default:
                return 2'b11;
        endcase
    endfunction
    
    task drive_coins(input coin_type_e coins[$]);
    
        foreach(coins[i]) begin
    
            @(posedge vif.clk);
    
            vif.insert_coin <= encode_coin(coins[i]);
            $display("[DRV] COIN INSERTED =%0b",encode_coin(coins[i]));
            vif.coin_valid  <= 1'b1;
    
            @(posedge vif.clk);
            vif.coin_valid <= 1'b0;
        end
    endtask
    
    task drive_final_confirmation();
        @(posedge vif.clk);
        vif.confirm_trxn <= 1'b1;
        @(posedge vif.clk);
        vif.confirm_trxn <= 1'b0;
        
    endtask
    
    

endclass 













