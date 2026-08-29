`timescale 1ns / 1ps

package vending_pkg;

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
    
//    typedef enum {
//        COIN_5,
//        COIN_10,
//        COIN_20,
//        COIN_INVALID
//    } coin_type_e;
    
        
//    typedef enum {
//        EXACT_PAYMENT,
//        OVERPAYMENT,
//        CANCEL_TRANSACTION,
//        TIMEOUT_TRANSACTION,
//        INVALID_COIN,
//        INVALID_QUANTITY
//    } scenario_e;

endpackage