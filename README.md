# RISC-V RV32I Single-Cycle Processor

A fully functional, verified single-cycle RISC-V processor implementing the RV32I base integer instruction set. This repository contains the complete RTL design written in Verilog, alongside a robust testbench and simulation waveforms for verification. 

## 📌 Project Overview
This project models a 32-bit single-cycle architecture. The data path and control units are entirely modular, allowing for easy analysis, modification, and synthesis of individual components. It is designed to execute standard RISC-V machine code and includes pre-configured simulation files to observe instruction execution and register states cycle-by-cycle.

## 🧱 Module Breakdown & Functions

The processor is broken down into modular files, which are all instantiated inside the top-level `architecture.v`.

### 1. Top-Level Integration
* **`architecture.v`**: The top-level wrapper module. It wires together the control path, datapath, memory modules, and branching logic. 

### 2. Instruction Fetch (IF)
* **`PCCounter.v`**: The Program Counter register. It holds the 32-bit memory address of the current instruction being executed and updates on the positive edge of the clock.
* **`Adder.v`**: A dedicated adder that calculates `PC + 4` to point to the next sequential instruction in memory.
* **`InstructionMemory.v`**: Read-only memory that takes the 32-bit address from the PC and outputs the 32-bit instruction (`RD`).

### 3. Decode & Control (ID)
* **`MainController.v`**: The primary control unit. It takes the 7-bit opcode (`RD[6:0]`) and generates all the control signals for the multiplexers, memory read/write enables, register write enables, and branching.
* **`ALUControl.v`**: Takes the `ALUOp` signal from the Main Controller, along with `funct3` (`RD[14:12]`) and `funct7` (`RD[30]`), to determine the exact mathematical/logical operation the ALU should perform.
* **`Registerfile.v`**: A 32x32-bit register array. It reads up to two source registers (`rs1`, `rs2`) simultaneously and writes to a destination register (`rd`) if the `RegWrite` signal is high.
* **`ImmediateGeneration.v`**: Extracts the immediate fields from various instruction formats (I, S, B, U, J) and properly sign-extends them to 32 bits for ALU operations or branch calculations.

### 4. Execution (EX)
* **`ALU.v`**: The Arithmetic Logic Unit. It executes the core operations (ADD, SUB, AND, OR, XOR, shifts, etc.) on the operands provided by the Register File or the Immediate Generator. It also outputs a `Zero` flag used for conditional branching.
* **`MUX.v`**: A standard 32-bit 2-to-1 multiplexer used throughout the datapath (e.g., selecting between Register Data and Immediate for the ALU input).

### 5. Memory & Writeback (MEM/WB)
* **`DataMemory.v`**: Random Access Memory (RAM) for Load and Store instructions. Uses `MemRead` and `MemWrite` control signals.
* **`MUX1.v`**: A larger multiplexer (typically 3-to-1) controlled by the `MemtoReg` signal. It selects what data gets written back into the Register File: ALU output, Data Memory output, or `PC + 4` (for Jump and Link instructions).

### 6. Branching Logic
* **`shift.v`**: Shifts the generated immediate value to the left (usually by 1 bit, effectively multiplying by 2) to align branch target addresses properly.
* **`add.v`**: A dedicated adder that takes the current PC and the shifted immediate value to calculate the exact memory address for a branch or jump target.

---

## 🗺️ Architecture Block Diagram

The following diagram illustrates the formal datapath and control signal routing within `architecture.v`, grouped by standard pipeline stages. Solid lines represent data buses, while dotted lines represent control signals.

```mermaid
graph TD
    %% Formal Styling (Clean Monochrome)
    classDef default fill:#ffffff,stroke:#333333,stroke-width:1px,color:#000000;
    classDef mux fill:#f4f4f4,stroke:#333333,stroke-width:1px,shape:diamond;
    classDef logic fill:#ffffff,stroke:#333333,stroke-width:1px,shape:circle;

    subgraph Instruction Fetch [1. Instruction Fetch]
        PC[PC Counter]
        Adder4[Adder PC + 4]
        IMEM[Instruction Memory]
    end

    subgraph Decode and Control [2. Decode & Control]
        MainCtrl[Main Controller]
        ALUCtrl[ALU Control]
        RegFile[Register File]
        ImmGen[Immediate Generation]
    end

    subgraph Execution [3. Execution]
        MuxA{MUX Asel}:::mux
        MuxB{MUX ALUSrc}:::mux
        ALU[ALU]
        Shift[Shift Left]
        AddBranch[Adder Branch]
    end

    subgraph Memory and Writeback [4. Memory & Writeback]
        DataMem[Data Memory]
        MuxWB{MUX MemtoReg}:::mux
        ANDGate((AND)):::logic
        MuxBranch{MUX Branch}:::mux
        MuxJump{MUX Jump}:::mux
    end

    %% Fetch Stage Routing
    PC -->|Address| IMEM
    PC -->|Current PC| Adder4
    Adder4 -->|PC + 4| MuxWB
    Adder4 -->|PC + 4| MuxBranch
    
    %% Decode Stage Routing
    IMEM -->|Opcode| MainCtrl
    IMEM -->|rs1, rs2, rd| RegFile
    IMEM -->|Instruction| ImmGen
    IMEM -->|funct3, funct7| ALUCtrl

    %% Control Signals
    MainCtrl -.->|ALUOp| ALUCtrl
    MainCtrl -.->|RegWrite| RegFile
    MainCtrl -.->|MemRead, MemWrite| DataMem
    MainCtrl -.->|Asel| MuxA
    MainCtrl -.->|ALUSrc| MuxB
    MainCtrl -.->|MemtoReg| MuxWB
    MainCtrl -.->|Branch| ANDGate
    MainCtrl -.->|Jump| MuxJump

    %% Execution Stage Routing
    RegFile -->|RD1| MuxA
    PC -->|Current PC| MuxA
    MuxA -->|Operand A| ALU

    RegFile -->|RD2| MuxB
    ImmGen -->|ImmediateOut| MuxB
    MuxB -->|Operand B| ALU

    ALUCtrl -->|ALU Control| ALU

    ImmGen -->|ImmediateOut| Shift
    Shift -->|Shifted Imm| AddBranch
    PC -->|Current PC| AddBranch

    %% Memory and Writeback Routing
    ALU -->|ALU Result| DataMem
    RegFile -->|RD2| DataMem
    
    ALU -->|ALU Result| MuxWB
    DataMem -->|Read Data| MuxWB
    MuxWB -->|Write Data| RegFile

    %% Branching and Jump Logic
    ALU -.->|Zero Flag| ANDGate
    ANDGate -->|Branch Target Select| MuxBranch
    
    AddBranch -->|Branch Target Address| MuxBranch
    MuxBranch -->|Next PC Candidate| MuxJump
    
    ALU -->|Jump Target Address| MuxJump
    MuxJump -->|Next PC| PC
