module counter(reset, clock, PC, j_True, j_offset);    // Module for clock and reset

    input reset, clock, j_True;  // Inputs clock and reset
    input signed [7:0] j_offset; // 8 bit jump offset value, signed to supposed forward and backward jumps
    output reg [7:0] PC;    // Output 7 bit PC

    always@(posedge clock, posedge reset)    // Whenever edge is detected in clock or reset, execute this
    begin
        if (reset == 1)    // Set PC to 0 if reset is 1
        begin
            PC <= 0;
        end
        else
        begin
            if (j_True == 0)    // If jump is not detected, increment PC by 1    // If jump is detected, add PC by offset
            begin
                PC <= PC + 1;
            end
            else
            PC <= PC + j_offset;    // If jump is detected, add PC by offset
            end
        end

endmodule