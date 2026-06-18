//======================================================
// Lab 2 Top Wrapper WITH FSM
// - Instantiates aes_encrypt (Lab1 logic)
// - Instantiates simple_counter for blink timing
// - Implements a 4-state FSM:
//      S0: IDLE
//      S1: BUSY (encrypting)
//      S2: DONE (blink LED)
//      S3: WAIT_RELEASE
// - LEDs indicate each state
//======================================================

module lab2_top (
    input        CLOCK_50,
    input  [9:0] SW,
    input  [3:0] KEY,
    output [9:0] LEDR,
    output [6:0] HEX0,
    output [6:0] HEX1,
    output [6:0] HEX2,
    output [6:0] HEX3,
    output [6:0] HEX4,
    output [6:0] HEX5
);

    //--------------------------------------------------
    // AES MODULE
    //--------------------------------------------------
    wire [27:0] digits4;
    wire busy;   // aes "done" output is actually encrypting

    aes_encrypt u_aes (
        .ptext8     (SW[7:0]),
        .ld_ptext8  (KEY[0]),
        .encrypt    (KEY[1]),
        .digits4    (digits4),
        .ld_7seg    (KEY[2]),
        .selector   (SW[8]),
        .selectorC  (SW[9]),
        .reset      (KEY[3]),
        .clk        (CLOCK_50),
        .done       (busy)
    );

    //--------------------------------------------------
    // HEX Displays
    //--------------------------------------------------
    assign HEX0 = digits4[6:0];
    assign HEX1 = digits4[13:7];
    assign HEX2 = digits4[20:14];
    assign HEX3 = digits4[27:21];

    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    //--------------------------------------------------
    // Counter (for blinking)
    //--------------------------------------------------
    wire [31:0] ctr;

    simple_counter u_ctr (
        .CLOCK_50   (CLOCK_50),
        .counter_out(ctr)
    );

    // Blink speed control
    wire blink = ctr[22];

    //--------------------------------------------------
    // Detect Encrypt Button Press (KEY1 active-low)
    //--------------------------------------------------
    reg key1_sync1, key1_sync2, key1_prev;

    always @(posedge CLOCK_50) begin
        key1_sync1 <= KEY[1];
        key1_sync2 <= key1_sync1;
        key1_prev  <= key1_sync2;
    end

    wire encrypt_press    = (key1_prev == 1'b1) && (key1_sync2 == 1'b0);
    wire encrypt_released = (key1_sync2 == 1'b1);

    //--------------------------------------------------
    // Reset (KEY3 active-low)
    //--------------------------------------------------
    wire rst = (KEY[3] == 1'b0);

    //--------------------------------------------------
    // FSM STATES
    //--------------------------------------------------
    localparam S0_IDLE         = 2'd0;
    localparam S1_BUSY         = 2'd1;
    localparam S2_DONE         = 2'd2;
    localparam S3_WAIT_RELEASE = 2'd3;

    reg [1:0] state;
    reg seen_busy;
    reg [3:0] done_counter;
    reg blink_prev;

    localparam DONE_TIME = 4'd10;

    always @(posedge CLOCK_50) begin
        if (rst) begin
            state         <= S0_IDLE;
            seen_busy     <= 1'b0;
            done_counter  <= 4'd0;
            blink_prev    <= 1'b0;
        end
        else begin

            blink_prev <= blink;

            case(state)

                //----------------------------------
                // S0 — IDLE
                //----------------------------------
                S0_IDLE: begin
                    seen_busy    <= 1'b0;
                    done_counter <= 4'd0;

                    if(encrypt_press)
                        state <= S1_BUSY;
                end

                //----------------------------------
                // S1 — BUSY
                //----------------------------------
                S1_BUSY: begin

                    if(busy)
                        seen_busy <= 1'b1;

                    if(seen_busy && !busy)
                        state <= S2_DONE;
                end

                //----------------------------------
                // S2 — DONE (Blink)
                //----------------------------------
                S2_DONE: begin

                    if(!blink_prev && blink) begin
                        if(done_counter == DONE_TIME)
                            state <= S3_WAIT_RELEASE;
                        else
                            done_counter <= done_counter + 1'b1;
                    end
                end

                //----------------------------------
                // S3 — WAIT_RELEASE
                //----------------------------------
                S3_WAIT_RELEASE: begin

                    if(encrypt_released)
                        state <= S0_IDLE;
                end

            endcase
        end
    end

    //--------------------------------------------------
    // LED OUTPUTS
    //--------------------------------------------------

    // Blink LED
    assign LEDR[0] = (state == S2_DONE) ? blink : 1'b0;

    // Busy indicator
    assign LEDR[1] = busy;

    // STATE LEDs
    assign LEDR[2] = (state == S0_IDLE);         // IDLE
    assign LEDR[3] = (state == S1_BUSY);         // BUSY
    assign LEDR[4] = (state == S2_DONE);         // DONE
    assign LEDR[5] = (state == S3_WAIT_RELEASE); // WAIT RELEASE

    // Turn off unused LEDs
    assign LEDR[9:6] = 4'b0000;

endmodule
