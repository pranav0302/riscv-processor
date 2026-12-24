#!/bin/bash

set -e

# Get assembly source filename
SOURCE=$1

# Remove .S extension
BASE="${SOURCE%.S}"

echo "Building $SOURCE..."

# Step 1: Assemble
riscv64-unknown-elf-as \
    -march=rv32i \
    -mabi=ilp32 \
    -o "$BASE.o" \
    "$SOURCE"

# Step 2: Link
riscv64-unknown-elf-ld \
    -m elf32lriscv \
    -Ttext=0x0 \
    -e _start \
    -o "$BASE.elf" \
    "$BASE.o"

# Step 3: Extract binary
riscv64-unknown-elf-objcopy \
    -O binary \
    --only-section=.text \
    "$BASE.elf" \
    "$BASE.bin"

# Step 4: Convert binary to HEX
python3 scripts/bin_to_hex.py \
    "$BASE.bin" \
    "$BASE.hex"


# Step 5: Load generated HEX into instruction memory
cp "$BASE.hex" programs/programs.hex

# Step 6: Compile processor
iverilog -g2012 -Wall -o riscv_sim rtl/*.sv tb/riscv_top_tb.sv

# Step 7: Run simulation
vvp riscv_sim

echo "Build and simulation completed!"