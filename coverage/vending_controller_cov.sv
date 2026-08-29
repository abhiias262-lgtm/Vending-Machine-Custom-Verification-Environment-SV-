`timescale 1ns/1ps
//import vending_pkg::*;
module vending_controller_cov#(
    parameter BALANCE_WIDTH = 8,
    parameter TRANSACTION_TIMEOUT = 100,
    parameter MAX_QUANTITY = 3,
    parameter NUM_PRODUCTS = 4,
    parameter COIN_TYPE=3,
    localparam COIN_WIDTH=$clog2(COIN_TYPE),
    localparam QUANTITY_WIDTH=$clog2(MAX_QUANTITY+1),
    localparam PRODUCT_ID_WIDTH = $clog2(NUM_PRODUCTS),
    localparam TIMER_WIDTH=$clog2(TRANSACTION_TIMEOUT+1)
)(
    input logic clk,
    input logic rst,
    input logic cancel,

    input logic dispense_product,
    input logic  [COIN_WIDTH-1:0]   insert_coin,
    input logic [BALANCE_WIDTH-1:0] balance,
    input logic [BALANCE_WIDTH-1:0] total,

    input logic [3:0] current_state,

    input logic [PRODUCT_ID_WIDTH-1:0] selected_product,
    input logic [QUANTITY_WIDTH-1:0] selected_quantity
);

//    fsm_state_t current_state;
    typedef enum logic [3:0] {
    IDLE,
    PRODUCT_SELECT,
    QUANTITY_SELECT,
    CALCULATE_TOTAL,
    COLLECT_COIN,
    DISPENSE,
    RETURN_CHANGE,
    REFUND
    } fsm_state;

    covergroup cg_fsm @(posedge clk);

    cp_state : coverpoint current_state {
        bins idle             = {IDLE};
        bins product_select   = {PRODUCT_SELECT};
        bins quantity_select  = {QUANTITY_SELECT};
        bins calculate_total  = {CALCULATE_TOTAL};
        bins collect_coin     = {COLLECT_COIN};
        bins dispense         = {DISPENSE};
        bins return_change    = {RETURN_CHANGE};
        bins refund           = {REFUND};
    }

    
    
    cp_product : coverpoint selected_product {
        bins product_0 = {2'b00};
        bins product_1 = {2'b01};
        bins product_2 = {2'b10};
        bins product_3 = {2'b11};
    }
    
    cp_quantity : coverpoint selected_quantity {
        bins qty_1 = {2'd1};
        bins qty_2 = {2'd2};
        bins qty_3 = {2'd3};
    }
    
    cp_coin : coverpoint insert_coin {
        bins coin_5  = {2'b00};
        bins coin_10 = {2'b01};
        bins coin_20 = {2'b10};
        bins invalid = {2'b11};
    }
    
    cp_payment : coverpoint (balance < total ? 2'd0 :
                             balance == total ? 2'd1 :
                             2'd2) {
    
        bins insufficient = {0};
        bins exact        = {1};
        bins excess       = {2};
    }
    
    
    cp_outcome : coverpoint current_state {
        bins successful_dispense = {DISPENSE};
        bins refund_transaction  = {REFUND};
        bins change_returned     = {RETURN_CHANGE};
    }
    
    cp_cancel : coverpoint cancel {
        bins not_cancelled = {0};
        bins cancelled     = {1};
    }
    
    cross cp_cancel, cp_state;
    
  
    endgroup

    cg_fsm cov_inst =new();
endmodule

bind vending_machine_fsm vending_controller_cov cov_inst (
    .clk               (clk),
    .rst               (rst),
    .cancel            (cancel),
    .dispense_product  (dispense_product),

    .insert_coin       (insert_coin),

    .balance           (balance),
    .total             (total),

    .current_state     (current_state),
    .selected_product  (selected_product),
    .selected_quantity (selected_quantity)
);
