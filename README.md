# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview
In this assignment, I wrote a NASM x86-64 program (`register_analyzer.asm`) and tested it in the SASM debugger. The goal was to practice working with CPU registers of different sizes, see how memory addressing works with arrays, check processor flags after arithmetic operations, and test bitwise operations (`AND`, `OR`, `XOR`, `NOT`).

## B. Register Organization

### General-Purpose Registers
In x86-64, registers like `RAX`, `RBX`, `RCX`, and `RDX` are 64-bit, and smaller registers are just parts of them:
- 64-bit: `RAX`, `RBX`, `RCX`, `RDX`
- 32-bit: `EAX`, `EBX`, `ECX`, `EDX`
- 16-bit: `AX`, `BX`, `CX`, `DX`
- 8-bit: `AH`/`AL`, `BH`/`BL`, `CH`/`CL`, `DH`/`DL`

When I changed `AL` (to `0x55`) or `AX` (to `0x1122`), only those lower bits inside `RAX` changed — the rest of the number stayed the same. But when I wrote `0xAABBCCDD` into `EAX`, the upper 32 bits of `RAX` got cleared to `0` (`0x00000000AABBCCDD`). In x86-64, writing to a 32-bit register always resets the upper half to zero.

Screenshots from SASM:
![Register Assignment](screenshots/<img width="1920" height="1080" alt="2026-12-22_10-31-20" src="https://github.com/user-attachments/assets/bd6f5eb0-d622-407e-84c0-48a103755226" />
)
![Initial RAX](screenshots/<img width="1920" height="1080" alt="2026-12-22_10-32-04" src="https://github.com/user-attachments/assets/f6755368-db7d-4c21-b88e-995b537dd221" />
)
![RAX after AL](screenshots/<img width="1920" height="1080" alt="2026-12-22_10-32-19" src="https://github.com/user-attachments/assets/0ab9f498-7ca9-4a29-9c3b-8d5275fc435e" />
)
![RAX after AX](screenshots/<img width="1920" height="1080" alt="2026-12-22_10-32-35" src="https://github.com/user-attachments/assets/815e26a7-0c82-4906-a7b9-de772ed37c57" />
)
![RAX after EAX modification](screenshots/<img width="1920" height="1080" alt="2026-12-22_10-32-52" src="https://github.com/user-attachments/assets/6bd7f98f-355e-4027-b25b-519d0dac567a" />
)

### Special-Purpose Registers
- **RIP** — points to the next instruction that the CPU will execute (changes every step).
- **RFLAGS** — stores processor flags (`ZF`, `CF`, `SF`, `OF`, etc.).
- **RSP** — points to the top of the stack.
- **RBP** — base pointer for the stack frame.
- **CS, DS, SS, ES** — segment registers (code, data, stack, extra). In this program I only observed them and did not modify them.

## C. Addressing Modes
I used several ways to access data in the `numbers` array (`10, 20, 30, 40, 50`):
- **Register addressing:** `mov rax, rbx` — copies a value from one register to another.
- **Immediate addressing:** `mov rcx, 100`, `mov rdx, 0x1234` — puts a constant directly into a register.
- **Direct memory addressing:** `mov rax, [numbers]` — loads the first element (`10`) by label.
- **Register indirect addressing:** `lea rbx, [numbers]` then `mov rax, [rbx]` — saves the array address in `RBX` and reads the value from that address.
- **Based-indexed addressing:** `mov rax, [rbx + rcx*8]` (with `rcx = 2`) — gets `numbers[2]` (`30`).
- **Displacement addressing:** `[rbx + 8]`, `[rbx + 16]`, `[rbx + 32]` — gets `numbers[1]` (`20`), `numbers[2]` (`30`), and `numbers[4]` (`50`).

Since each element is a 64-bit integer (`dq`), one element takes **8 bytes**. So the address is calculated as `base + index * 8 + displacement`.

Screenshot of the Memory window in SASM:
![Memory Addressing Results](screenshots/<img width="1920" height="1080" alt="2026-12-22_11-11-05" src="https://github.com/user-attachments/assets/5430a3ef-238a-4c0d-8958-fc28f2225bdf" />
)

## D. Processor Flags
I placed breakpoints right after each arithmetic instruction (before any instruction could change the flags) and checked `EFLAGS` in SASM:

| Operation | Result | ZF | CF | SF | OF |
| --- | --- | --- | --- | --- | --- |
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

- **ZF (Zero Flag)** became `1` after `25 - 25` because the result is `0`.
- **CF (Carry Flag)** became `1` after `3 - 5` because in unsigned subtraction we had to borrow.
- **SF (Sign Flag)** became `1` when the highest bit of the result was `1` (`0xFFFE` and `0x80`).
- **OF (Overflow Flag)** became `1` after `127 + 1` in 8-bit `AL`, because `127` is the max positive signed 8-bit number, so adding `1` wrapped it into `-128` (`0x80`).

The difference between `CF` and `OF`: `CF` is for *unsigned* numbers (carry or borrow), while `OF` is for *signed* numbers (overflow when the sign goes wrong).

Screenshots of flags in SASM:
![Zero Flag](screenshots/<img width="1920" height="1080" alt="2026-12-22_11-11-05" src="https://github.com/user-attachments/assets/1fb02ce6-ae80-478b-ab26-c7131909426a" />
)
![Carry and Sign Flags](screenshots/<img width="1920" height="1080" alt="2026-12-22_11-11-36" src="https://github.com/user-attachments/assets/efceffc6-e985-4e3b-83b4-228e87040878" />
)
![Overflow Flag](screenshots/<img width="1920" height="1080" alt="2026-12-22_11-11-43" src="https://github.com/user-attachments/assets/bb631e00-4159-4385-8d1c-3d26362190d7" />
)

## E. Bitwise Operations
For this part I used `bit_a = 0x3C` (`0011 1100`) and `bit_b = 0x0F` (`0000 1111`) in the 8-bit register `AL`:

| Operation | Operand A | Operand B | Result |
| --- | --- | --- | --- |
| AND | 0x3C (`0011 1100`) | 0x0F (`0000 1111`) | 0x0C (`0000 1100`) |
| OR | 0x3C (`0011 1100`) | 0x0F (`0000 1111`) | 0x3F (`0011 1111`) |
| XOR | 0x3C (`0011 1100`) | 0x0F (`0000 1111`) | 0x33 (`0011 0011`) |
| NOT | 0x3C (`0011 1100`) | — | 0xC3 (`1100 0011`) |

- **AND** keeps a bit as `1` only if both bits are `1`.
- **OR** sets a bit to `1` if at least one bit is `1`.
- **XOR** sets a bit to `1` if the bits are different.
- **NOT** flips every bit (`0` to `1`, `1` to `0`). Unlike the other operations, `NOT` does not change processor flags.

## F. Instructions to Compile and Run
1. Open **SASM** (set to **NASM** and **x64** mode).
2. Open `src/register_analyzer.asm`.
3. Press **F9** (Build and Run) to run it, or **F5** (Debug) to stop at breakpoints.
4. Check registers and flags in the **Registers** panel and variables in the **Memory** panel.

## G. Reflection
While doing this assignment, I understood much better how x86-64 registers are connected and why writing to `EAX` clears the upper part of `RAX`. Working with arrays in memory also made sense once I saw how `base + index * 8` actually calculates addresses.

Using the SASM debugger was a bit confusing at first (especially figuring out which variable sizes to select in the Memory window and where to put breakpoints for flags), but seeing `ZF`, `CF`, `SF`, and `OF` change in real time made everything much clearer. Bitwise operations also turned out to be pretty straightforward when looking at them in binary.
