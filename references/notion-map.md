# Notion map ("DES Assignment" page and its sub-pages)

Fetch these with the Notion tools when the exact current text is needed. Page URL form: `https://app.notion.com/p/<id without dashes>`.

| Page | ID | Contents |
|---|---|---|
| DES Assignment (parent) | 40683847-c0d7-801f-b98d-e417060e4d9b | the assignment PDF `A1-DES-20261008.pdf` and the sub-pages below |
| DES Explained: Step by Step + Live Example | 40683847-c0d7-81ae-8fd2-d043ec77dced | first, single-page explanation with the worked example (superseded by 00 to 13, can be deleted) |
| 00 Roadmap: how DES changes the text | 40683847-c0d7-8165-a668-cb633f89eacf | overview, flow, reading rule for tables, size after each step |
| 01 Key Step 1: PC1 | 40683847-c0d7-8114-b6c8-f7a21bb2a879 | PC1 table, key bit grid, split into C0 and D0 |
| 02 Key Step 2: Left circular shifts | 40683847-c0d7-814a-965c-d3f918a6ba59 | shift table, C and D for 16 rounds |
| 03 Key Step 3: PC2 and the 16 subkeys | 40683847-c0d7-81d1-baf1-f6bc8c657765 | PC2 table, K1 build, all 16 subkeys |
| 04 Data Step 1: Initial Permutation | 40683847-c0d7-81df-a6c3-d7f3ede3732d | IP table, bit grids, L0 and R0 |
| 05 Round Step 1: Expansion E | 40683847-c0d7-81ac-91ea-db14076b8865 | E table, neighbour-bit picture |
| 06 Round Step 2: XOR with the subkey | 40683847-c0d7-81eb-90a5-eef6f4fadfa0 | XOR rule and round 1 values |
| 07 Round Step 3: S-boxes | 40683847-c0d7-8175-814a-d53367617e5b | lookup rule, round 1 lookups, S1 to S8 tables |
| 08 Round Step 4: Permutation P | 40683847-c0d7-8155-8a56-f255121c2d4a | P table, F(R0, K1) |
| 09 Round Step 5: XOR with L and swap | 40683847-c0d7-81e1-b810-d9c1650ed834 | Feistel step formula and picture |
| 10 The 16 rounds (full trace) | 40683847-c0d7-81b2-b589-e7def477df3f | subkey, F, L and R for all 16 rounds |
| 11 Final step: swap halves and IP-1 | 40683847-c0d7-817b-a19e-f5c2ffe455d4 | final swap, IP-1 table, ciphertext |
| 12 Decryption | 40683847-c0d7-8145-8d2c-db116851449e | reversed keys, all 16 states |
| 13 Avalanche effect | 40683847-c0d7-817a-8244-e25c93db7d7b | lecture table and a live bit-flip experiment |
| Team Split: who builds what (3 persons) | 40883847-c0d7-8149-9930-c02089a51254 | roles, contract, detailed Person 3 section |
| Diagrams: workflow, connections, architecture | 40983847-c0d7-816e-a0c2-f2399378a43a | Mermaid diagrams: per-person workflows, call/data connections, sequence, architecture |
| courses notes (CSE Notes) | 3fd83847-c0d7-8014-8531-ea0325cc8284 | course notes; mentions the DES and AES projects and their rules |

Notes:
- The diagrams are Mermaid code blocks.
- Colour legend in the diagrams: blue Person 1, green Person 2, orange Person 3, grey outside the code, red error exit.
