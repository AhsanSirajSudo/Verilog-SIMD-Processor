module counter(reset, clock, PC, j_True, j_offset);    // Module for clock and reset

// This sets the inital value of PC to 0 through reset, after that, it checks whether a j-Type instruction is executed
// If yes, we add the address offset to PC, if no, we increment PC by 1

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

// We use this Memory to store our instructions, whenever PC changes, we assign the instruction value to ROM at that address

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

// Initialize IR module. It temporarily stores the current instruction
// while the processor decodes and executes it. The PC and ROM can
// prepare the next instruction without changing the instruction in IR.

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