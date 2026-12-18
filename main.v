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


module ReadOnlyMemory(PC, instruction);  // Initialize module for ROM

    input [7:0] PC; // Input 8 bit PC
    output reg [23:0] instruction;  // Output 24 bit read instruction

    reg [23:0] ROM [255:0];  // ROM with width 24 bits and depth 256 bits

    initial // Initializing test values for ROM
    begin
        ROM[0] = 24'b00000_001_010_011_00000_00_0_00;   // add R1, R2, R3
        ROM[1] = 24'b00001_001_010_011_00000_00_0_00;   // sub R1, R2, R3
        ROM[2] = 24'b00101_001_010_011_00000_00_0_00;   // and R1, R2, R3
        ROM[3] = 24'b00100_001_010_011_00000_00_0_00;   // or R1, R2, R3
    end

    always @(*) // Assign ROM value at PC to instruction
    begin
        instruction = ROM[PC];
    end

endmodule

module InstructionRegister(instruction, clock, IR_write, instruction_out);  
// Initialize IR module, we use this to temporarily hold the instruction value 
// while the processor is decoding another instruction, so meanwhile PC can increment and load another instruction value

    input [23:0] instruction;   // Input the 24 bit instruction from ROM
    input clock, IR_write;  // Input clock and IR_write as action signals
    output [23:0] instruction_out;  // Output the instruction for the decoder

    reg [23:0] IR;  // 24 bit IR register which stores the instruction till CU overwrites it

    always @(posedge clock) // Every clock cycle check if CU flagged IR_write as 1, if so, store input instruction in IR
    begin
        if (IR_write == 1)
        begin
            IR <= instruction;
        end
    end

    assign instruction_out = IR;    // Output the insturction which is used by the decoder when it is ready

endmodule