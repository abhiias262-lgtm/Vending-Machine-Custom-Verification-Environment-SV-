`timescale 1ns/1ps
interface controller_if #(
    parameter BALANCE_WIDTH = 8,
    parameter MAX_QUANTITY = 3,
    parameter NUM_PRODUCTS = 4,
    parameter COIN_TYPE=3);
    
    
    
//    localparam COIN_WIDTH=$clog2(COIN_TYPE);
//    localparam QUANTITY_WIDTH=$clog2(MAX_QUANTITY+1);
//    localparam PRODUCT_ID_WIDTH = $clog2(NUM_PRODUCTS);
    
    localparam COIN_WIDTH = 2;          // $clog2(3) = 2
    localparam QUANTITY_WIDTH = 2;      // $clog2(4) = 2
    localparam PRODUCT_ID_WIDTH = 2;    // $clog2(4) = 2
    

    
    logic clk;
    logic rst;
    logic sel_menu;
    logic [PRODUCT_ID_WIDTH-1:0] sel_product;
    logic product_valid;
    logic [QUANTITY_WIDTH-1:0] sel_quantity;
    logic coin_valid;
    logic [COIN_WIDTH-1:0] insert_coin;
    logic confirm_purchase;
    logic confirm_trxn;
    logic cancel;
    logic dispense_product;
    logic [BALANCE_WIDTH-1:0]    change;
    logic [PRODUCT_ID_WIDTH-1:0] product_out;
    logic [QUANTITY_WIDTH-1:0]   quantity_out;
    logic busy;
    

endinterface 