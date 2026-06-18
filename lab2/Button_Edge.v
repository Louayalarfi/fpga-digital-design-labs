//==============================================
// Button Edge Detector with Debounce
//==============================================
module Button_Edge(
    input  wire clk,
    input  wire btn_in,
    output reg  btn_pulse
);
    reg [19:0] counter;
    reg btn_sync1, btn_sync2;
    reg btn_stable, btn_prev;

    // Synchronize input to clock domain
    always @(posedge clk) begin
        btn_sync1 <= btn_in;
        btn_sync2 <= btn_sync1;
    end

    // Debounce counter
    always @(posedge clk) begin
        if (btn_sync2 != btn_stable) begin
            counter <= counter + 20'd1;     // sized constant
            if (counter == 20'hFFFFF) begin
                btn_stable <= btn_sync2;
                counter    <= 20'd0;        // sized constant
            end
        end else begin
            counter <= 20'd0;               // sized constant
        end
    end

    // Rising edge detection
    always @(posedge clk) begin
        btn_prev  <= btn_stable;
        btn_pulse <= btn_stable & ~btn_prev;
    end
endmodule
