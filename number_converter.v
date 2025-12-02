module number_converter(
    input [3:0] sw,           // 4-bit input from switches
    input btnU,               // Up button - Binary display
    input btnL,               // Left button - Octal display
    input btnR,               // Right button - Hexadecimal display
    input btnD,               // Down button - Decimal display
    input btnC,               // Center button - Refresh/Reset
    input clk,                // 100MHz clock
    output reg [6:0] seg,     // 7-segment display segments (CA-CG)
    output reg [3:0] an       // 7-segment display anodes (AN3-AN0)
);

    // Display mode encoding
    localparam MODE_BINARY = 2'b00;
    localparam MODE_OCTAL = 2'b01;
    localparam MODE_DECIMAL = 2'b10;
    localparam MODE_HEX = 2'b11;
    
    reg [1:0] display_mode;
    reg [3:0] digit [3:0];    // Four digits to display
    
    // Button synchronization and edge detection
    reg [4:0] btn_sync1, btn_sync2, btn_edge;
    wire btn_c_pulse, btn_u_pulse, btn_l_pulse, btn_r_pulse, btn_d_pulse;
    
    // Refresh counter for multiplexing displays (using upper bits for ~1ms refresh)
    reg [18:0] refresh_counter;
    wire [1:0] digit_select = refresh_counter[18:17];
    
    // Button edge detection (detect rising edge)
    always @(posedge clk) begin
        btn_sync1 <= {btnU, btnL, btnR, btnD, btnC};
        btn_sync2 <= btn_sync1;
        btn_edge <= btn_sync1 & ~btn_sync2;  // Rising edge detection
    end
    
    assign btn_u_pulse = btn_edge[4];
    assign btn_l_pulse = btn_edge[3];
    assign btn_r_pulse = btn_edge[2];
    assign btn_d_pulse = btn_edge[1];
    assign btn_c_pulse = btn_edge[0];
    
    // Mode selection based on button presses
    always @(posedge clk) begin
        if (btn_c_pulse) begin
            display_mode <= MODE_BINARY;  // Reset to binary
        end else if (btn_u_pulse) begin
            display_mode <= MODE_BINARY;
        end else if (btn_l_pulse) begin
            display_mode <= MODE_OCTAL;
        end else if (btn_r_pulse) begin
            display_mode <= MODE_HEX;
        end else if (btn_d_pulse) begin
            display_mode <= MODE_DECIMAL;
        end
    end
    
    // Number system conversion logic
    always @(*) begin
        // Default: all digits show zero
        digit[0] = 4'd0;
        digit[1] = 4'd0;
        digit[2] = 4'd0;
        digit[3] = 4'd0;
        
        case (display_mode)
            MODE_BINARY: begin
                // Display each bit separately (rightmost is LSB)
                digit[0] = {3'b0, sw[0]};  // Display bit 0
                digit[1] = {3'b0, sw[1]};  // Display bit 1
                digit[2] = {3'b0, sw[2]};  // Display bit 2
                digit[3] = {3'b0, sw[3]};  // Display bit 3
            end
            
            MODE_OCTAL: begin
                // Convert to octal: 4-bit binary (0-15) = octal (0-17 base 8 = 00-21)
                // Split as: upper 1 bit, lower 3 bits
                digit[0] = sw[2:0];        // Lower 3 bits (0-7)
                digit[1] = {3'b0, sw[3]};  // Upper 1 bit (0 or 1)
                digit[2] = 4'd0;           // Zero
                digit[3] = 4'd0;           // Zero
            end
            
            MODE_DECIMAL: begin
                // Convert to decimal (0-15)
                if (sw < 10) begin
                    digit[0] = sw;         // Units place
                    digit[1] = 4'd0;       // Zero (no tens)
                end else begin
                    digit[0] = sw - 10;    // Units place (0-5)
                    digit[1] = 4'd1;       // Tens place (always 1 for 10-15)
                end
                digit[2] = 4'd0;           // Zero
                digit[3] = 4'd0;           // Zero
            end
            
            MODE_HEX: begin
                // Hexadecimal: direct 4-bit to hex digit (0-F)
                digit[0] = sw;             // Single hex digit
                digit[1] = 4'd0;           // Zero
                digit[2] = 4'd0;           // Zero
                digit[3] = 4'd0;           // Zero
            end
        endcase
    end
    
    // Refresh counter for display multiplexing
    always @(posedge clk) begin
        refresh_counter <= refresh_counter + 1;
    end
    
    // 7-segment decoder function
    // Basys 3 uses ACTIVE LOW (common anode with PNP transistors)
    // Segment order: CA CB CC CD CE CF CG (bits 6 5 4 3 2 1 0)
    //     A
    //   F   B
    //     G
    //   E   C
    //     D
    function [6:0] hex_to_7seg;
        input [3:0] hex;
        begin
            case (hex)
                4'h0: hex_to_7seg = 7'b0000001;  // 0
                4'h1: hex_to_7seg = 7'b1001111;  // 1
                4'h2: hex_to_7seg = 7'b0010010;  // 2
                4'h3: hex_to_7seg = 7'b0000110;  // 3
                4'h4: hex_to_7seg = 7'b1001100;  // 4
                4'h5: hex_to_7seg = 7'b0100100;  // 5
                4'h6: hex_to_7seg = 7'b0100000;  // 6
                4'h7: hex_to_7seg = 7'b0001111;  // 7
                4'h8: hex_to_7seg = 7'b0000000;  // 8
                4'h9: hex_to_7seg = 7'b0000100;  // 9
                4'hA: hex_to_7seg = 7'b0001000;  // A
                4'hB: hex_to_7seg = 7'b1100000;  // b
                4'hC: hex_to_7seg = 7'b0110001;  // C
                4'hD: hex_to_7seg = 7'b1000010;  // d
                4'hE: hex_to_7seg = 7'b0110000;  // E
                4'hF: hex_to_7seg = 7'b0111000;  // F
                default: hex_to_7seg = 7'b1111111;  // All segments off (blank)
            endcase
        end
    endfunction
    
    // Display multiplexing - cycle through 4 digits
    // Basys 3: Anodes are ACTIVE LOW
    always @(*) begin
        case (digit_select)
            2'b00: begin
                an = 4'b1110;                    // Enable AN0 (rightmost)
                seg = hex_to_7seg(digit[0]);
            end
            2'b01: begin
                an = 4'b1101;                    // Enable AN1
                seg = hex_to_7seg(digit[1]);
            end
            2'b10: begin
                an = 4'b1011;                    // Enable AN2
                seg = hex_to_7seg(digit[2]);
            end
            2'b11: begin
                an = 4'b0111;                    // Enable AN3 (leftmost)
                seg = hex_to_7seg(digit[3]);
            end
            default: begin
                an = 4'b1111;                    // All displays off
                seg = 7'b1111111;
            end
        endcase
    end

endmodule
