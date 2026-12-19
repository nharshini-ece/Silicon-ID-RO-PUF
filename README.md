# Silicon-ID: A Zero-Storage Hardware Security Key

A 128-bit zero-storage hardware security key implemented in Verilog RTL on a **PYNQ-Z2 FPGA**, leveraging manufacturing process variations via Ring Oscillator Physically Unclonable Functions (RO-PUF).

## Key Architecture & Features
* **RO-PUF Entropy Source:** Differential frequency comparison across identical ring oscillator pairs to extract unique device-specific signatures without non-volatile key storage.
* **Noise Filtering:** 15-run temporal majority voting to mitigate thermal and voltage fluctuations across repeated challenge-response evaluations.
* **Host Communication Bridge:** Custom UART transceiver (`TX`/`RX`) featuring a 2-flip-flop synchronizer and baud-rate generator bridged to a Python host script for 128-bit authentication verification.

## Tools & Hardware
* **Language:** Verilog HDL, Python
* **EDA Tool:** Xilinx Vivado
* **Target Hardware:** PYNQ-Z2 FPGA
