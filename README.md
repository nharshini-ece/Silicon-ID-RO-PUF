# Silicon-ID: A Zero-Storage Hardware Security Key

A 128-bit zero-storage hardware security key designed and verified in Verilog RTL using **Xilinx Vivado**, targeting the **PYNQ-Z2 FPGA** and leveraging manufacturing process variations via Ring Oscillator Physically Unclonable Functions (RO-PUF).

## Key Architecture & Features
* **RO-PUF Entropy Source:** Differential frequency comparison across identical ring oscillator pairs to extract unique device-specific signatures without non-volatile key storage.
* **Noise Filtering:** 15-run temporal majority voting to mitigate thermal and voltage fluctuations across repeated challenge-response evaluations.
* **RTL Verification:** Functional simulation and timing/utilization analysis in Xilinx Vivado for low-area hardware authentication.

## Tools & Hardware
* **Language:** Verilog HDL
* **EDA Tool:** Xilinx Vivado
* **Target Hardware:** PYNQ-Z2 FPGA
