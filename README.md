# 4-bit Number Base Converter using Verilog on Basys3 FPGA

This project implements a **4-bit Number Base Converter** on the **Basys3 FPGA board** using **Verilog HDL**.  
A 4-bit input is taken from switches and converted into **Binary, Octal, Decimal, and Hexadecimal** formats, which are displayed on the Basys3 **4-digit 7-segment display** using multiplexing.

---

## 🚀 Features
- Converts a 4-bit input (0–15) to:
  - **Binary**
  - **Octal**
  - **Decimal**
  - **Hexadecimal**
- On-board button control for selecting modes
- Debounce + edge detection for stable button input
- Smooth 1ms multiplexing on 7-segment displays
- Active-low segment/anode configuration (Basys3 standard)

---

## 🖥️ Mode Selection

| Button | Mode | Description |
|--------|------|-------------|
| **btnU** | Binary | Shows each bit separately on 4 digits |
| **btnL** | Octal | Converts binary → octal (0–17) |
| **btnR** | Hexadecimal | Displays hex value (0–F) |
| **btnD** | Decimal | Converts to decimal (00–15) |
| **btnC** | Reset | Resets mode to Binary |

---

## 📌 Input/Output Description

### **Inputs**
- `sw[3:0]` — 4-bit input number  
- `btnU, btnL, btnR, btnD, btnC` — mode selection  
- `clk` — 100 MHz Basys3 system clock  

### **Outputs**
- `seg[6:0]` — active-low segment outputs  
- `an[3:0]` — active-low 7-segment display anodes  

---

## ⚙️ Working Principle

### ✔️ Button Edge Detection  
All buttons are synchronized with the system clock and rising edges are detected to refine switching.

### ✔️ Conversion Logic  
- Binary mode shows 4 individual bits  
- Octal mode converts binary (0–15) to octal (00–17)  
- Decimal mode outputs 00–15 using two digits  
- Hex mode outputs 0–F using one digit  

### ✔️ 7-Segment Multiplexing  
The 4 digits are refreshed using a 19-bit counter to achieve flicker-free display.

### ✔️ Segment Decoder  
Maps `0–F` to the appropriate active-low 7-segment pattern.

---

## 🔧 Basys3 Pin Constraints (XDC)

The constraints file includes pin mapping for:
- Switches  
- Buttons  
- Segments CA–CG  
- Anodes AN0–AN3  
- Clock (W5)

All I/O are configured using `LVCMOS33` standard.

---

## ▶️ How to Use (Vivado Instructions)

1. Create a new Vivado project  
2. Select board: **Basys3**  
3. Add:
   - `number_converter.v`
   - `constraints.xdc`
4. Run:
   - **Synthesis**
   - **Implementation**
   - **Generate Bitstream**
5. Program the FPGA  
6. Flip switches & press buttons to see conversion on the 7-seg display

---
