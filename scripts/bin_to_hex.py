import sys

input_file = sys.argv[1]
output_file = sys.argv[2]

with open(input_file,"rb") as f:
    binary_data = f.read()

if len(binary_data) % 4 !=0:
    raise ValueError("Binary size is not a multiple of 4 bytes")

with open(output_file,"w") as f:
    for i in range(0,len(binary_data),4):
        instruction_bytes=binary_data[i:i+4]

        instruction=int.from_bytes(instruction_bytes,byteorder="little")
        f.write(f"{instruction:08x}\n")

print(f"successfully converted {len(binary_data)//4} instructions!")