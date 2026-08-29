`timescale 1ns / 1ps
//import vending_pkg::*;
module vending_machine_fsm#(
    parameter BALANCE_WIDTH = 8,
    parameter MAX_QUANTITY = 3,
    parameter TRANSACTION_TIMEOUT = 100,
    parameter NUM_PRODUCTS = 4,
    parameter COIN_TYPE=3,
    localparam COIN_WIDTH=$clog2(COIN_TYPE),
    localparam QUANTITY_WIDTH=$clog2(MAX_QUANTITY+1),
    localparam PRODUCT_ID_WIDTH = $clog2(NUM_PRODUCTS),
    localparam TIMER_WIDTH=$clog2(TRANSACTION_TIMEOUT+1)
)(
    input logic                         clk,
    input logic                         rst,
    input logic                         cancel,
    
    input logic                         confirm_purchase,  //after inserting full amount confirm purchase
    input logic                         confirm_trxn,
    
    input logic                         sel_menu,
    
    input logic  [PRODUCT_ID_WIDTH-1:0] sel_product,
    input logic                         product_valid,
    
    input logic  [QUANTITY_WIDTH-1:0]   sel_quantity,    
    
    input logic                         coin_valid,
    input logic  [COIN_WIDTH-1:0]       insert_coin,
    
    output logic                        dispense_product,
    output logic [BALANCE_WIDTH-1:0]    change,
    output logic [PRODUCT_ID_WIDTH-1:0] product_out,
    output logic [QUANTITY_WIDTH-1:0]   quantity_out,
    output logic busy
    );
    

    
    logic [BALANCE_WIDTH-1:0]   total;
    logic [BALANCE_WIDTH-1:0]   price;
    
    logic [BALANCE_WIDTH-1:0]   coin_amount;//doubt in width
    logic [TIMER_WIDTH-1:0]     timer_counter;
    
    logic [PRODUCT_ID_WIDTH-1:0]selected_product;
    logic [QUANTITY_WIDTH-1:0]  selected_quantity;
    
    logic [BALANCE_WIDTH-1:0]   balance;
    
    
    logic load_quantity;
    logic load_product;
    logic clear_transaction;

            
        typedef enum logic [3:0] {
        IDLE,
        PRODUCT_SELECT,
        QUANTITY_SELECT,
        CALCULATE_TOTAL,
        COLLECT_COIN,
        DISPENSE,
        RETURN_CHANGE,
        REFUND
    } fsm_state_t;
    
    fsm_state_t current_state,next_state;
    
        assign busy = (current_state != IDLE);
    

    
    
//=================== state transition ====================    
        always_ff @(posedge clk) begin
        if(rst)begin
            current_state<=IDLE;
        end
        else 
            current_state<=next_state;
        end

//================= price decoder =========================
    always_comb begin
        price=0;
            case(selected_product)
                2'b00:price=8'd10;
                2'b01:price=8'd10;
                2'b10:price=8'd20;
                2'b11:price=8'd25;
                default : price=0;
            endcase
    end
    
    //================ coin decoder =======================
    always_comb begin
        coin_amount=0;
            case(insert_coin)
                2'b00:coin_amount=8'd5;
                2'b01:coin_amount=8'd10;
                2'b10:coin_amount=8'd20;
                default:coin_amount=0;
            endcase
    end
    
    //================= total amount ======================
    always_comb begin                                       //as we have limited product and quantity this is better optimization for hardware
        case (selected_quantity)
            2'd1: total = price;
            2'd2: total = price << 1;
            2'd3: total = (price << 1) + price;
            default: total = '0;
        endcase
    end
    
    //=====================================================
    always_ff @(posedge clk) begin
        if (rst)
            selected_product <= '0;
        else if (clear_transaction)
            selected_product <= '0;
        else if (load_product)
            selected_product <= sel_product;
    end
    
    //=====================================================
    always_ff @(posedge clk) begin
        if (rst)
            selected_quantity <= '0;
        else if (clear_transaction)
            selected_quantity <= '0;
        else if (load_quantity)
            selected_quantity <= sel_quantity;
    end
    
    //===================== timer =========================
    always_ff @(posedge clk) begin
        if (rst)
            timer_counter <= '0;
        else if (current_state == COLLECT_COIN) begin
            if (timer_counter < TRANSACTION_TIMEOUT)
                timer_counter <= timer_counter + 1'b1;
            else
                timer_counter <= timer_counter;
        end
        else
            timer_counter <= '0;
    end
    
    wire timeout = (timer_counter >= TRANSACTION_TIMEOUT);
    
    //================ balance calculation ================
    always_ff @(posedge clk )begin
    if(rst)
        balance <= '0;
    else if(current_state==REFUND || current_state==RETURN_CHANGE)
        balance <= 0;
    else if (current_state == DISPENSE && balance == total)
            balance <= '0;
    else if(current_state==COLLECT_COIN && coin_valid)
        balance <= balance + coin_amount;
    end    
    
    //================= decode dispense product ===========
    always_comb begin

    product_out = '0;
    quantity_out = '0;

    if(current_state == DISPENSE) begin
        product_out = selected_product;
        quantity_out = selected_quantity;
    end

    end
    
    //=====================================================
    always_comb begin
        clear_transaction = 1'b0;
    
        case (current_state)
            RETURN_CHANGE,
            REFUND: begin
                clear_transaction = 1'b1;
            end
    
            default: begin
                clear_transaction = 1'b0;
            end
        endcase
    end
    
    //=====================================================
    //                      FSM
    //=====================================================
    
    always_comb begin
        change=0;
        load_product = 0;
        load_quantity = 0;
        dispense_product = 0;


   
        next_state = current_state;
        
        case(current_state)
        
        IDLE:begin
            if(sel_menu)begin
                next_state = PRODUCT_SELECT;
                end
            else 
                next_state = IDLE;
        end
        
        PRODUCT_SELECT:begin
            if(cancel)begin
                next_state = REFUND;
                end
            else if(product_valid)begin
                load_product = 1;
                next_state = QUANTITY_SELECT;
            end
            else next_state = PRODUCT_SELECT;
        end
        
        QUANTITY_SELECT:begin
            if(cancel)begin
                next_state = REFUND;
   
                end
            else if(sel_quantity<=MAX_QUANTITY && sel_quantity >0)begin
                load_quantity = 1;
                next_state = CALCULATE_TOTAL;
                end
            else    
                next_state = QUANTITY_SELECT;
        end
        
        CALCULATE_TOTAL:begin
            if(cancel)begin
                next_state = REFUND;
               
                end
            else if(confirm_purchase)
                next_state = COLLECT_COIN;
            else
                next_state = CALCULATE_TOTAL;
        end
        
        COLLECT_COIN:begin

            if(cancel || timeout)begin
                next_state = REFUND;
                end
            else if((balance >= total) && confirm_trxn)
                next_state = DISPENSE;
            else
                next_state = COLLECT_COIN;
        end
        
        DISPENSE:begin
            dispense_product = 1;
            if(balance>total)
                next_state = RETURN_CHANGE;
            else begin
                next_state = IDLE;
            end
        end
        
        RETURN_CHANGE:begin
            change = balance-total;
            next_state = IDLE;
        end
        
        REFUND:begin
            change = balance;
            next_state = IDLE;
        end
        
        default: next_state = IDLE;
        endcase
        end
        
  
endmodule
