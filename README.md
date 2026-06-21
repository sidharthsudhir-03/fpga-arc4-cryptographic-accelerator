# FPGA ARC4 Cryptographic Accelerator

Hardware implementation of the ARC4 (RC4) stream cipher and a parallel brute-force key search engine on the Intel DE1-SoC FPGA. The project explores cryptographic hardware acceleration through custom finite-state machines, embedded memory architectures, and parallel decryption engines implemented in SystemVerilog.

---

## Overview

This project implements the complete ARC4 decryption flow in hardware, including state initialization, key scheduling, pseudo-random keystream generation, and ciphertext decryption. The design was extended into a cryptographic cracking engine capable of recovering unknown 24-bit keys through brute-force search.

To improve search throughput, a parallel architecture was developed that instantiates multiple ARC4 cracking cores operating simultaneously on different regions of the key space.

The project was implemented entirely in SystemVerilog and deployed on the Intel DE1-SoC FPGA platform.

---

## System Architecture

### ARC4 Decryption Engine

```text
Ciphertext
     │
     ▼
State Initialization
     │
     ▼
Key Scheduling Algorithm (KSA)
     │
     ▼
Pseudo-Random Generation Algorithm (PRGA)
     │
     ▼
Plaintext
```

The ARC4 core consists of three major hardware blocks:

- State Initialization Engine
- Key Scheduling Algorithm (KSA)
- Pseudo-Random Generation Algorithm (PRGA)

Together these modules implement the complete ARC4 decryption process using a 24-bit encryption key and embedded FPGA memory resources.

---

### Parallel Key Search Architecture

```text
                 Ciphertext
                      │
                      ▼
            Parallel Cracking Engine
           ┌─────────────────────┐
           │                     │
           ▼                     ▼
      ARC4 Core 0           ARC4 Core 1
     Keys 0,2,4...         Keys 1,3,5...
           │                     │
           └──────────┬──────────┘
                      ▼
                Key Detection
                      │
                      ▼
             Recovered Plaintext
```

Multiple cracking engines operate concurrently by partitioning the 24-bit key space across independent hardware accelerators. This parallel architecture reduced complete key-search time from approximately 90 seconds for a single-core implementation to under 40 seconds using a dual-core cracking engine.

---

## Design Components

### State Initialization

Initializes the ARC4 state memory with values ranging from 0 to 255.

Features:

- Dedicated initialization state machine
- Embedded memory support
- Ready-enable control interface

### Key Scheduling Algorithm (KSA)

Performs ARC4 key expansion and state permutation.

Features:

- 24-bit key support
- State memory manipulation
- Hardware-based swap operations
- Sequential key scheduling engine

### Pseudo-Random Generation Algorithm (PRGA)

Generates the ARC4 keystream and decrypts ciphertext.

Features:

- Stream cipher implementation
- Embedded memory accesses
- On-the-fly decryption
- Length-prefixed message handling

### Cryptographic Cracking Engine

Performs exhaustive key search across the ARC4 key space.

Features:

- Hardware brute-force search
- Automatic plaintext validation
- Key recovery detection
- Parallelizable architecture

---

## Key Features

- Hardware implementation of ARC4 stream cipher
- 24-bit key scheduling engine
- Dedicated PRGA decryption datapath
- Embedded memory-based state storage
- Ready-enable hardware microprotocol
- Brute-force cryptographic key search
- Dual-core parallel cracking architecture
- FPGA deployment on Intel DE1-SoC
- Fully synthesizable SystemVerilog design

---

## Implementation Results

The design was successfully synthesized, placed, routed, and deployed on the Intel DE1-SoC FPGA platform.

| Metric             | Value                     |
| ------------------ | ------------------------- |
| FPGA Platform      | Intel DE1-SoC (Cyclone V) |
| Logic Utilization  | 4,926 ALMs (15%)          |
| Registers          | 4,854                     |
| Block Memory Usage | 12,288 bits (<1%)         |
| RAM Blocks         | 6                         |
| DSP Blocks         | 0                         |
| Worst Setup Slack  | 10.533 ns                 |
| Worst Hold Slack   | 0.157 ns                  |
| Timing Closure     | Passed                    |

---

## Verification

The design was verified through simulation and FPGA deployment.

Verification activities included:

- State initialization validation
- KSA correctness verification
- PRGA functionality testing
- Ciphertext decryption verification
- Key recovery validation
- Parallel cracking functionality testing
- FPGA hardware validation

---

## Technologies Used

### FPGA Development

- Intel DE1-SoC FPGA
- Intel Quartus Prime
- ModelSim

### Hardware Design

- SystemVerilog
- RTL Design
- Finite State Machines (FSMs)
- Embedded Memory Architectures

### Computer Architecture

- Parallel Processing
- Hardware Acceleration
- Memory-Mapped Architectures
- Ready-Enable Microprotocol

### Cryptography

- ARC4 Stream Cipher
- Key Scheduling Algorithms
- Pseudo-Random Generation
- Brute-Force Key Search

---

## Repository Structure

```text
fpga-arc4-cryptographic-accelerator/
├── rtl/
├── tb/
├── reports/
├── results/
│   ├── simulation/
│   ├── timing/
│   └── resource_utilization/
├── docs/
│   └── images/
└── README.md
```

---

## Learning Outcomes

- Cryptographic hardware design
- Stream cipher implementation
- Embedded memory design
- FSM-based control architectures
- FPGA verification methodologies
- Parallel hardware acceleration
- Hardware/software security concepts
- Digital system integration
- FPGA implementation and debugging
