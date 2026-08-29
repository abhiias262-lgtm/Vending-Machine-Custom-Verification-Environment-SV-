`timescale 1ns/1ps
//import vending_pkg::*;



module vending_controller_sva #(
    parameter BALANCE_WIDTH = 8,
    parameter TRANSACTION_TIMEOUT = 100,
    parameter MAX_QUANTITY = 3,
    parameter NUM_PRODUCTS = 4,
    localparam QUANTITY_WIDTH=$clog2(MAX_QUANTITY+1),
    localparam PRODUCT_ID_WIDTH = $clog2(NUM_PRODUCTS),
    localparam TIMER_WIDTH=$clog2(TRANSACTION_TIMEOUT+1)
)(
    input logic clk,
    input logic rst,

    input logic cancel,
    input logic confirm_purchase,
    input logic confirm_trxn,
    input logic sel_menu,
    input logic product_valid,
    input logic coin_valid,

    input logic dispense_product,

    input logic [BALANCE_WIDTH-1:0] balance,
    input logic [BALANCE_WIDTH-1:0] total,

    input logic timeout,
    input logic busy,

    input logic [TIMER_WIDTH-1:0] timer_counter,

    input logic [3:0] current_state,

    input logic [PRODUCT_ID_WIDTH-1:0] selected_product,
    input logic [QUANTITY_WIDTH-1:0] selected_quantity
);

    
//fsm_state_t current_state;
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

    
    property p_ignore_menu_when_busy;
        @(posedge clk)
        sel_menu |=> current_state != PRODUCT_SELECT;
    endproperty
    assert property (p_ignore_menu_when_busy)
        else $error("sel_menu was accepted during an active transaction");
    
    property p_idle_to_product;
    @(posedge clk)
        current_state == IDLE && sel_menu |=> current_state == PRODUCT_SELECT;
    endproperty
    assert property(p_idle_to_product)
       else $error("FSM problem idle to product");
    
    
    property p_product_to_quantity;
        @(posedge clk)
        current_state == PRODUCT_SELECT && product_valid |=> current_state == QUANTITY_SELECT;
    endproperty
    assert property (p_product_to_quantity)
       else $error("FSM problem product to quantity");
    
       
    property p_calculate_to_collect;
        @(posedge clk)
        current_state == CALCULATE_TOTAL && confirm_purchase |=> current_state == COLLECT_COIN;
    endproperty
    assert property(p_calculate_to_collect)
       else $error("FSM problem calculate to collect");
    
    
    property p_calculate_to_refund;
        @(posedge clk)
        current_state == CALCULATE_TOTAL && cancel |=> current_state == REFUND;
    endproperty
    assert property(p_calculate_to_refund)
       else $error("FSM problem calculate to refund");
    
    
    property p_collect_to_refund;
        @(posedge clk)
        current_state == COLLECT_COIN && (timeout || cancel) |=> current_state == REFUND;
    endproperty
    assert property (p_collect_to_refund)
      else  $error("FSM problem collect to refund");
    
    
    property p_collect_to_dispense;
        @(posedge clk)
        current_state == COLLECT_COIN && (balance >= total) && confirm_trxn |=> current_state==DISPENSE;
    endproperty
    assert property(p_collect_to_dispense)
       else $error("FSM problem collect to dispense");
    
    
    property p_dispense_to_change;
        @(posedge clk)
        current_state == DISPENSE && balance>total |=> current_state == RETURN_CHANGE;
    endproperty
    assert property (p_dispense_to_change)
      else  $error("FSM problem dispense to change");
    
    
    property p_timer_stable_outside_collect;
        @(posedge clk)
        current_state != COLLECT_COIN |=> timer_counter == 0;
    endproperty
        
    assert property (p_timer_stable_outside_collect)
        else $error("Timer is not zero outside COLLECT_COIN");
    
    
    property p_timer_increments;
        @(posedge clk)
        current_state == COLLECT_COIN &&
        timer_counter < TRANSACTION_TIMEOUT |=> timer_counter == $past(timer_counter) + 1'b1;
    endproperty
            
    assert property (p_timer_increments)
        else $error("Timer did not increment correctly");
    
    
    property p_timeout;
        @(posedge clk)
        current_state == COLLECT_COIN && (timer_counter>=TRANSACTION_TIMEOUT) |-> timeout ==1;
    endproperty
    assert property(p_timeout)
       else $error("timeout not working properly");
    
    
    property p_dispense;
        @(posedge clk)
        disable iff(rst)
    dispense_product |=> !dispense_product;
    endproperty
    assert property (p_dispense)
       else $error("dispense product stays high for more than one clk");
    
    
    property p_product_stable_during_transaction;
        @(posedge clk)
        busy && current_state != PRODUCT_SELECT |=> $stable(selected_product);
    endproperty
    assert property (p_product_stable_during_transaction)
            else $error("Selected product changed during active transaction");
            
            
    property p_quantity_stable_during_transaction;
        @(posedge clk)
        busy && current_state != QUANTITY_SELECT |=> $stable(selected_quantity);
    endproperty      
    assert property (p_quantity_stable_during_transaction)
        else $error("Selected quantity changed during active transaction");
    
    
    property p_balance_changes_only_on_coin;
        @(posedge clk)
        current_state == COLLECT_COIN && !coin_valid |=> $stable(balance);
    endproperty
    assert property(p_balance_changes_only_on_coin)
       else $error("balance changed without coin");
        
        
    property p_no_early_dispense;
        @(posedge clk)
        dispense_product |-> (balance >= total);
    endproperty
    assert property (p_no_early_dispense)
        else $error("Product dispensed without sufficient payment");
    
    
endmodule

    bind vending_machine_fsm vending_controller_sva sva_inst (
.clk              (clk),
.rst              (rst),
.cancel           (cancel),
.confirm_purchase (confirm_purchase),
.confirm_trxn     (confirm_trxn),
.sel_menu         (sel_menu),
.product_valid    (product_valid),
.coin_valid       (coin_valid),

.dispense_product (dispense_product),

.balance          (balance),
.total            (total),
.timeout          (timeout),
.busy             (busy),
.timer_counter    (timer_counter),

.current_state    (current_state),
.selected_product (selected_product),
.selected_quantity(selected_quantity)
);
