`timescale 1ns/1ps
class generator;
    transaction tr;
    int remaining;
    int price [4] = '{10, 10, 20, 25};


    
    mailbox #(transaction) gen2drv;     //this is typed mailbox 
    mailbox #(transaction) gen2scb;
    function new(mailbox #(transaction)gen2drv, mailbox #(transaction)gen2scb);
        this.gen2drv = gen2drv;
        this.gen2scb = gen2scb;
    endfunction
    
    function automatic int coin_value(coin_type_e coin);
        case (coin)
            COIN_5:
                return 5;
            COIN_10:
                return 10;
            COIN_20:
                return 20;
            COIN_INVALID:
                return 0;
            default:
                return 0;
        endcase
    endfunction
        
        
    function automatic int calculate_coin_total();
            int total=0;
            foreach (tr.coin_sequence[i]) begin
                total += coin_value(tr.coin_sequence[i]);
            end
            return total;
   endfunction
    

    
    task run();
        repeat(10) begin
            tr=new();
            tr.scenario = scenario_e'($urandom_range(0,5));
            
            assert(tr.randomize(sel_product,sel_quantity))
            else
                $error("Transaction randomization failed");
                 
                
            tr.expected_total = price[tr.sel_product] * tr.sel_quantity;
            
            case (tr.scenario)
          //-------------------------- exact payment --------------------------
            EXACT_PAYMENT:
                    generate_exact_payment();
            //--------------------- overpayment -------------------------------
            OVERPAYMENT:
                    generate_overpayment();
            //---------------------- cancel transaction -----------------------
            CANCEL_TRANSACTION: 
                    generate_cancel();
            //------------------------- timeout ------------------------------- 
            TIMEOUT_TRANSACTION: 
                    generate_timeout();
            //------------------------ invalid coin ---------------------------
            INVALID_COIN:
                    generate_invalid_coin();
            //------------------------ invalid quantity -----------------------
            INVALID_QUANTITY:
                    generate_invalid_quantity();
            
            default : ;
            endcase
            $display("[GEN] sel_product=%0d, sel_quantity=%0d, ",tr.sel_product,tr.sel_quantity);
            
            gen2drv.put(tr);
            gen2scb.put(tr);
       end
    endtask
    
//----------------------------------exact payment -----------------------------
    task generate_exact_payment();
            $display("[GEN] EXACT PAYMENT CASE");
            tr.coin_sequence.delete();
            remaining = tr.expected_total;
                while (remaining > 0) begin
        
                if (remaining >= 20) begin
                    tr.coin_sequence.push_back(COIN_20);
                    remaining = remaining - 20;
                end
       
                else if (remaining >= 10) begin
                    tr.coin_sequence.push_back(COIN_10);
                    remaining = remaining - 10;
                end
        
                else begin
                    tr.coin_sequence.push_back(COIN_5);
                    remaining = remaining - 5;
                end
        
                end
            tr.expected_dispense = 1;
            tr.expected_change = 0;

    endtask
    
//-------------------------------- over payment -------------------------------
    task generate_overpayment();
              $display("[GEN] OVERPAYMENT CASE");
                tr.coin_sequence.delete();
                remaining = tr.expected_total;
                    while (remaining > 0) begin
           
                    if (remaining >= 20) begin
                        tr.coin_sequence.push_back(COIN_20);
                        remaining = remaining - 20;
                    end
            
                    else if (remaining >= 10) begin
                        tr.coin_sequence.push_back(COIN_10);
                        remaining = remaining - 10;
                    end
            
                    else begin
                        tr.coin_sequence.push_back(COIN_5);
                        remaining = remaining - 5;
                    end
            
                    end
                tr.coin_sequence.push_back(COIN_10);
                tr.expected_dispense = 1;
                tr.expected_change = calculate_coin_total() - tr.expected_total;
            
    endtask
//-------------------------------- cancel -------------------------------------
    task generate_cancel();
        $display("[GEN] CANCEL CASE");
        tr.coin_sequence.delete();
    
        // Partial payment
        if (tr.expected_total > 5)
            tr.coin_sequence.push_back(COIN_5);
    
        tr.expected_dispense = 0;
    
        tr.expected_change = calculate_coin_total();
    endtask
    
//------------------------------ timeout --------------------------------------
    task generate_timeout();
            $display("[GEN] TIMEOUT CASE");
            tr.coin_sequence.delete();
                    
        // Insert insufficient payment
            if (tr.expected_total >= 10)
                 tr.coin_sequence.push_back(COIN_5);
                    
            tr.expected_dispense = 0;
            tr.expected_change = calculate_coin_total();
    endtask
//------------------------ invalid coin ---------------------------------------
    task generate_invalid_coin();
            $display("[GEN] INVALID COIN CASE");
            tr.coin_sequence.delete();
            tr.coin_sequence.push_back(COIN_INVALID);
            tr.expected_dispense =0;
            
            tr.expected_change=0;
    endtask
//--------------------------- invalid quantity --------------------------------
    task generate_invalid_quantity();
        $display("[GEN] INVALID QUANTITY CASE");
       
   
        tr.coin_sequence.delete();
    
        tr.expected_total = 0;
        tr.expected_dispense = 0;
        tr.expected_change = 0;
    endtask
    
endclass
