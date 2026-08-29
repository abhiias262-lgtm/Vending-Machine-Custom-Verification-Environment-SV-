`timescale 1ns/1ps


typedef enum {
    COIN_5,
    COIN_10,
    COIN_20,
    COIN_INVALID
} coin_type_e;

    
typedef enum {
    EXACT_PAYMENT,
    OVERPAYMENT,
    CANCEL_TRANSACTION,
    TIMEOUT_TRANSACTION,
    INVALID_COIN,
    INVALID_QUANTITY
} scenario_e;

class transaction#(
    parameter BALANCE_WIDTH = 8,
    parameter MAX_QUANTITY = 3,
    parameter NUM_PRODUCTS = 4,
    parameter COIN_TYPE=3,
    localparam COIN_WIDTH=$clog2(COIN_TYPE),
    localparam QUANTITY_WIDTH=$clog2(MAX_QUANTITY+1),
    localparam PRODUCT_ID_WIDTH = $clog2(NUM_PRODUCTS)
    );
    
    bit sel_menu;
    rand bit [PRODUCT_ID_WIDTH-1:0] sel_product;
    rand bit [QUANTITY_WIDTH-1:0] sel_quantity;
    bit  [COIN_WIDTH-1:0]       insert_coin;
    bit cancel;
    bit confirm_purchase;
    bit confirm_trxn;
    bit coin_valid;
    bit product_valid;

    rand scenario_e scenario;

    coin_type_e coin_sequence[$];
    
    bit dispense_product;
    bit [BALANCE_WIDTH-1:0] change;
    bit [PRODUCT_ID_WIDTH-1:0] product_out;
    bit [QUANTITY_WIDTH-1:0]   quantity_out;

    // Expected results
    bit [BALANCE_WIDTH-1:0] expected_total;
    bit [BALANCE_WIDTH-1:0] expected_change;
    bit  expected_dispense;
    bit [PRODUCT_ID_WIDTH-1:0]expected_product;
    bit [QUANTITY_WIDTH-1:0] expected_quantity;
    
//    constraint c_quantity {
//        if (scenario == INVALID_QUANTITY)
//            sel_quantity == 0;
//        else
//            sel_quantity inside {[1:MAX_QUANTITY]};
//    }
    constraint c_qty_matches_scenario {
    scenario == INVALID_QUANTITY -> sel_quantity == 0;
    scenario != INVALID_QUANTITY -> sel_quantity inside {[1:MAX_QUANTITY]};
}


endclass