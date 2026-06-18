//Implementation of Lab 1 requirements
// By Radu Muresan; June 2023
module Reg4(I, Load, Q);
    input [3:0] I;
    output [3:0] Q;
    input Load;
    reg [3:0] Q1;

    always @(posedge Load) begin
        Q1 <= I;
    end
    assign Q = Q1;
endmodule

//hex digit to 7 segments
module Hexto7seg(H, Seven);
    input [3:0] H;
    output [6:0] Seven;
    reg [6:0] store;

    always @(H) begin
        case (H)
            4'b0000: store <= 7'b1000000; //display 0
            4'b0001: store <= 7'b1111001; //display 1
            4'b0010: store <= 7'b0100100; //display 2
            4'b0011: store <= 7'b0110000; //display 3
            4'b0100: store <= 7'b0011001; //display 4
            4'b0101: store <= 7'b0010010; //display 5
            4'b0110: store <= 7'b0000010; //display 6
            4'b0111: store <= 7'b1111000; //display 7
            4'b1000: store <= 7'b0000000; //display 8
            4'b1001: store <= 7'b0010000; //display 9
            4'b1010: store <= 7'b0001000; //display A
            4'b1011: store <= 7'b0000011; //display B
            4'b1100: store <= 7'b1000110; //display C
            4'b1101: store <= 7'b0100001; //display D
            4'b1110: store <= 7'b0000110; //display E
            4'b1111: store <= 7'b0001110; //display F
        endcase
    end
    assign Seven = store;
endmodule

module switchto7seg(I, Load, Q0, Q1, Q2, Q3);
    input [3:0] I;
    output [6:0] Q0;
    output [6:0] Q1;
    output [6:0] Q2;
    output [6:0] Q3;
    input Load;
    wire [3:0] RS0;
    wire [3:0] RS1;
    wire [3:0] RS2;
    wire [3:0] RS3;

    Reg4 Reg4_0(I, Load, RS0);
    Reg4 Reg4_1(RS0, Load, RS1);
    Reg4 Reg4_2(RS1, Load, RS2);
    Reg4 Reg4_3(RS2, Load, RS3);
    Hexto7seg Hexto7seg_0(RS0, Q0);
    Hexto7seg Hexto7seg_1(RS1, Q1);
    Hexto7seg Hexto7seg_2(RS2, Q2);
    Hexto7seg Hexto7seg_3(RS3, Q3);
endmodule