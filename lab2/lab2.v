//==============================================
// AES Encrypt Module for DE1-SoC
// Matches skeleton: aes_encrypt(ptext8, ld_ptext8, encrypt, digits4, ld_7seg, selector, selectorC, reset, clk, done)
//==============================================
module aes_encrypt(ptext8, ld_ptext8, encrypt, digits4, ld_7seg, selector, selectorC, reset, clk, done);

    // Inputs
    input [7:0] ptext8;      // SW[7:0] - 8-bit byte input
    input ld_ptext8;         // KEY[0] - load byte (active low)
    input encrypt;           // KEY[1] - start encryption (active low)
    input ld_7seg;           // KEY[2] - not used in this version
    input reset;             // KEY[3] - reset (active low)
    input selector;          // SW[8] - 0=plaintext, 1=ciphertext
    input selectorC;         // SW[9] - enables half-word selection mode
    input clk;               // CLOCK_50
    
    // Outputs
    output [27:0] digits4;   // HEX0, HEX1, HEX2, HEX3
    output done;             // LEDR[0]
    
    // Internal registers
    reg [127:0] plaintext;
    reg [127:0] ciphertext;
    reg [3:0] byte_count;
    reg encrypting;
    reg [23:0] delay_counter;
    
    // Wires
    wire ld_pulse;
    wire encrypt_pulse;
    wire reset_sync;
    wire [15:0] display_data;
    wire [127:0] selected_128;
    wire [2:0] half_word_sel;
    
    // Edge detectors for buttons (active low)
    Button_Edge load_edge(.clk(clk), .btn_in(~ld_ptext8), .btn_pulse(ld_pulse));
    Button_Edge encrypt_edge(.clk(clk), .btn_in(~encrypt), .btn_pulse(encrypt_pulse));
    
    // Synchronize reset (active low)
    reg reset_sync1, reset_sync2;
    always @(posedge clk) begin
        reset_sync1 <= ~reset;
        reset_sync2 <= reset_sync1;
    end
    assign reset_sync = reset_sync2;
    
    //------------------------------------------
    // Byte Loading Logic
    // Each KEY[0] press loads 8 bits into the 128-bit register
    //------------------------------------------
    always @(posedge clk) begin
        if (reset_sync) begin
            plaintext <= 128'b0;
            byte_count <= 4'b0;
        end
        else if (ld_pulse) begin
            // Shift left by 8 bits and load new byte
            plaintext <= {plaintext[119:0], ptext8};
            
            if (byte_count == 4'd15)
                byte_count <= 4'd0;
            else
                byte_count <= byte_count + 1;
        end
    end
    
    //------------------------------------------
    // Encryption Logic
    // Loads plaintext, inverts it to create ciphertext
    //------------------------------------------
    always @(posedge clk) begin
        if (reset_sync) begin
            ciphertext <= 128'b0;
            encrypting <= 1'b0;
            delay_counter <= 24'b0;
        end
        else if (encrypt_pulse && !encrypting) begin
            encrypting <= 1'b1;
            delay_counter <= 24'b0;
        end
        else if (encrypting) begin
            delay_counter <= delay_counter + 1;
            // Delay so LED is visible
            if (delay_counter == 24'hFFFFFF) begin
                ciphertext <= ~plaintext;
                encrypting <= 1'b0;
            end
        end
    end
    
    // LED output - lit while encrypting
    assign done = encrypting;
    
    //------------------------------------------
    // Display Multiplexing
    // SW[8]=0: show plaintext, SW[8]=1: show ciphertext
    // SW[9]=1: use SW[2:0] to select which 16-bit half-word to display
    //------------------------------------------
    assign selected_128 = selector ? ciphertext : plaintext;
    
    // When selectorC (SW[9]) is 1, use ptext8[2:0] (SW[2:0]) to select half-word
    assign half_word_sel = selectorC ? ptext8[2:0] : 3'd0;
    
    reg [15:0] display_mux;
    always @(*) begin
        case (half_word_sel)
            3'd0: display_mux = selected_128[15:0];
            3'd1: display_mux = selected_128[31:16];
            3'd2: display_mux = selected_128[47:32];
            3'd3: display_mux = selected_128[63:48];
            3'd4: display_mux = selected_128[79:64];
            3'd5: display_mux = selected_128[95:80];
            3'd6: display_mux = selected_128[111:96];
            3'd7: display_mux = selected_128[127:112];
            default: display_mux = 16'b0;
        endcase
    end
    
    assign display_data = display_mux;
    
    //------------------------------------------
    // 7-Segment Outputs
    //------------------------------------------
    wire [6:0] seg0, seg1, seg2, seg3;
    
    Hexto7seg hex0(.H(display_data[3:0]),   .Seven(seg0));
    Hexto7seg hex1(.H(display_data[7:4]),   .Seven(seg1));
    Hexto7seg hex2(.H(display_data[11:8]),  .Seven(seg2));
    Hexto7seg hex3(.H(display_data[15:12]), .Seven(seg3));
    
    assign digits4 = {seg3, seg2, seg1, seg0};

endmodule