# Soft Drink Factory Quality Control & Packaging System 🏭

This repository contains the digital hardware architecture of an automated soft drink packaging and quality control factory operating in groups of three bottles. The entire system architecture was designed using a modular approach in the Xilinx ISE environment and successfully synthesized using the Verilog hardware description language (HDL).

## 🚀 System Features

* **Combinational Decision Logic:** Continuously processes the output data of 9 sensors (filling, capping, labeling) synchronously to inspect the bottles and detect product faults.
* **Error Memory (Shift Register):** Utilizes a 9-bit Parallel-In Parallel-Out (PIPO) parallel shift-register to track faulty products and follow the reparation period simultaneously on the control conveyor.
* **Automatic Diverter Mechanism:** Detects and repels faulty products from the main conveyor belt with a mechanical diverter arm without interrupting the flow of intact products.
* **Dual-Stage Counter Pipeline:** Packages errorless or successfully repaired products into 12 packs using a mod-4 counter, and boxes them into 16 boxes using a mod-16 counter.
* **Pipeline Draining Logic:** An advanced engineering detail ensuring lossless conduction by automatically stopping external importation after the 64th line enters the main conveyor.
* **Safe Maintenance Mode:** Implements an SR Flip-Flop based hardware lock that safely disables the conveyor motors after the boxing process ends and alerts the operator.

## 📂 Repository Structure

The project is organized into the following clean directory structure:

```text
SoftDrinkingFactory/
├── src/                      # Verilog HDL Source Codes
│   ├── main.v                # Top-level module coordinating sub-modules
│   ├── shift_register_memory.v # 9-bit wide parallel shift register memory
│   ├── system_counters.v     # Entry, row, and pack counters (Mod-4 & Mod-16)
│   └── maintenance_flip_flop.v # SR Flip-Flop based safety interlock logic
├── docs/                     # Documentation and Visual Assets
│   ├── EEE340_Soft_Drink_Factory_Design_Report_220103089.pdf    # Complete academic project report
    └── rtl_schematic.png     # Full top-level RTL schematic diagram
├── .gitignore                # Excludes temporary Xilinx synthesis files
└── README.md                 # Main landing page (Project Documentation)