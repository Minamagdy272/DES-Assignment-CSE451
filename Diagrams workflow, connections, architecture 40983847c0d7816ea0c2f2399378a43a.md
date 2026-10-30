# Diagrams: workflow, connections, architecture

<aside>
🎨

**Colour legend used in every diagram:** blue = **Person 1** (key loader and key schedule), green = **Person 2** (DES core), orange = **Person 3** (main, command line, file I/O), grey = things outside the code (terminal, files), red = error exit.

The diagrams are Mermaid code blocks, which Notion draws as pictures. If one shows as plain code, tell me and I will give a fallback.

</aside>

# 1. Workflow diagrams (what happens, and which person owns each step)

## 1.1 Whole program, one run (swimlanes)

Read the numbers in order. Each box says which person's code is running.

```mermaid
flowchart TD
  classDef p1 fill:#dbeafe,stroke:#2563eb,color:#111
  classDef p2 fill:#dcfce7,stroke:#16a34a,color:#111
  classDef p3 fill:#ffedd5,stroke:#ea580c,color:#111
  classDef ext fill:#f3f4f6,stroke:#6b7280,color:#111
  classDef bad fill:#fee2e2,stroke:#dc2626,color:#111

  START(["Terminal: studentID e or d, key, input, output"]):::ext
  subgraph LANE3["PERSON 3: main, command line, file I/O"]
    A1["1. Check argc is 5<br/>and mode is e or d"]:::p3
    A2["4. If mode is d:<br/>reverse the 16 subkeys"]:::p3
    A3["5. Open input rb<br/>and output wb"]:::p3
    A4{"6. fread returns<br/>more bytes?"}:::p3
    A5["7. Each 8 bytes become<br/>one 64-bit block"]:::p3
    A6["9. Block back to 8 bytes,<br/>fwrite the chunk"]:::p3
    A7["10. Close files,<br/>return 0"]:::p3
  end
  subgraph LANE1["PERSON 1: key loader and key schedule"]
    B1["2. key_load:<br/>key file to 64-bit key"]:::p1
    B2["3. key_make_subkeys:<br/>PC1, shifts, PC2 give 16 subkeys"]:::p1
  end
  subgraph LANE2["PERSON 2: DES core"]
    C1["8. des_block:<br/>IP, 16 rounds, swap, IP-1"]:::p2
  end
  ERR["Message to stderr,<br/>return 1"]:::bad
  DONE(["Output file written"]):::ext

  START --> A1
  A1 -->|"bad arguments"| ERR
  A1 --> B1
  B1 -->|"cannot load key"| ERR
  B1 --> B2 --> A2 --> A3
  A3 -->|"cannot open a file"| ERR
  A3 --> A4
  A4 -->|"yes"| A5 --> C1 --> A6 --> A4
  A4 -->|"no, end of file"| A7 --> DONE
```

Steps 6 to 9 repeat for every chunk of the file. Steps 2 and 3 run **once**, not per block.

## 1.2 Person 1: key loader and key schedule

```mermaid
flowchart TD
  classDef p1 fill:#dbeafe,stroke:#2563eb,color:#111
  classDef bad fill:#fee2e2,stroke:#dc2626,color:#111

  subgraph KL["key_load: key file to 64-bit key"]
    S(["Start"]):::p1 --> O["Open file with rb"]:::p1
    O -->|"cannot open"| F1(["return 1"]):::bad
    O --> SZ{"File size is<br/>exactly 8 bytes?"}:::p1
    SZ -->|"yes"| RAW["Raw key:<br/>first byte is most significant"]:::p1
    SZ -->|"no"| TR["Remove trailing spaces,<br/>CR and LF"]:::p1
    TR --> HX{"Exactly 16<br/>hex digits?"}:::p1
    HX -->|"no"| F2(["return 1"]):::bad
    HX -->|"yes"| CV["Each hex digit<br/>gives 4 bits"]:::p1
    RAW --> KEY["64-bit key"]:::p1
    CV --> KEY
  end
  subgraph KS["key_make_subkeys: key to 16 subkeys"]
    P1T["PC1: 64 to 56 bits,<br/>8 parity bits dropped"]:::p1
    SPL["Split into C0 and D0,<br/>28 bits each"]:::p1
    SH["Round i from 1 to 16:<br/>rotate C and D left by the<br/>shift amount of round i"]:::p1
    P2T["PC2: join C and D,<br/>keep 48 of 56 bits"]:::p1
    ST["Store Ki at<br/>subkeys index i minus 1"]:::p1
    OUT(["16 subkeys, index 0 is K1"]):::p1
  end
  KEY --> P1T --> SPL --> SH --> P2T --> ST
  ST -->|"more rounds"| SH
  ST -->|"after round 16"| OUT
```

Shift amounts per round: 1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1.

## 1.3 Person 2: `des_block` (one 64-bit block)

```mermaid
flowchart TD
  classDef p2 fill:#dcfce7,stroke:#16a34a,color:#111

  IN(["Input: 64-bit block and subkeys"]):::p2 --> IPN["Initial permutation IP"]:::p2
  IPN --> SP["Split: L0 = left 32 bits,<br/>R0 = right 32 bits"]:::p2
  subgraph RND["One round, repeated 16 times, round i uses subkey Ki"]
    E["E: expand R<br/>32 to 48 bits"]:::p2 --> X["XOR with<br/>subkey Ki"]:::p2
    X --> SB["Eight S-boxes<br/>48 to 32 bits"]:::p2
    SB --> PP["Permutation P"]:::p2
    PP --> XL["XOR with L:<br/>new R = L XOR F"]:::p2
    XL --> SW["Swap sides:<br/>new L = old R"]:::p2
  end
  SP --> E
  SW -->|"rounds left"| E
  SW -->|"after round 16"| FS["Final swap:<br/>block is R16 then L16"]:::p2
  FS --> IPI["Inverse permutation IP-1"]:::p2 --> OUT(["Output: 64-bit block"]):::p2
```

`E, XOR, S-boxes, P` together are the round function F. Page 10 in this workspace lists the real L and R values after every round for the example.

## 1.4 Person 3: the ECB loop over the file

```mermaid
flowchart TD
  classDef p2 fill:#dcfce7,stroke:#16a34a,color:#111
  classDef p3 fill:#ffedd5,stroke:#ea580c,color:#111
  classDef bad fill:#fee2e2,stroke:#dc2626,color:#111

  R["fread up to one buffer<br/>multiple of 8 bytes, for example 1 MB"]:::p3 --> N{"Bytes read is 0?"}:::p3
  N -->|"yes"| CL(["Close files, return 0"]):::p3
  N -->|"no"| BL["blocks = bytes read divided by 8"]:::p3
  BL --> LP["Next block inside the buffer"]:::p3
  LP --> CV1["8 bytes become a 64-bit number<br/>using shifts, first byte on top"]:::p3
  CV1 --> CALL["des_block with the same<br/>16 subkeys every time"]:::p2
  CALL --> CV2["Result goes back to 8 bytes<br/>in the same place"]:::p3
  CV2 -->|"more blocks in buffer"| LP
  CV2 -->|"all blocks done"| W["One fwrite of<br/>blocks times 8 bytes"]:::p3
  W -->|"wrote fewer bytes"| ERR(["stderr message, return 1"]):::bad
  W --> R
```

If the file size is not a multiple of 8 (the assignment says it never is), the leftover bytes after the last full block get a warning on stderr and the program must not crash.

---

# 2. Connection diagrams (who talks to whom)

## 2.1 Calls and the data that travels between the three parts

```mermaid
flowchart LR
  classDef p1 fill:#dbeafe,stroke:#2563eb,color:#111
  classDef p2 fill:#dcfce7,stroke:#16a34a,color:#111
  classDef p3 fill:#ffedd5,stroke:#ea580c,color:#111
  classDef ext fill:#f3f4f6,stroke:#6b7280,color:#111

  KF[("Key file<br/>argv 2")]:::ext
  INF[("Input file<br/>argv 3")]:::ext
  OUTF[("Output file<br/>argv 4")]:::ext
  subgraph P3["PERSON 3"]
    MAIN["main"]:::p3
  end
  subgraph P1["PERSON 1"]
    KLOAD["key_load"]:::p1
    KSUB["key_make_subkeys"]:::p1
  end
  subgraph P2["PERSON 2"]
    DBLK["des_block"]:::p2
  end
  MAIN -->|"key file name"| KLOAD
  KF -->|"8 raw bytes or<br/>16 hex characters"| KLOAD
  KLOAD -->|"status 0 or 1<br/>and uint64_t key"| MAIN
  MAIN -->|"uint64_t key"| KSUB
  KSUB -->|"uint64_t subkeys 16 values<br/>index 0 is K1"| MAIN
  INF -->|"chunks of bytes"| MAIN
  MAIN -->|"uint64_t block<br/>and the 16 subkeys"| DBLK
  DBLK -->|"uint64_t result block"| MAIN
  MAIN -->|"chunks of bytes"| OUTF
```

The arrows show the only three places where the parts meet: `key_load`, `key_make_subkeys` and `des_block`. Persons 1 and 2 never talk to each other directly. Everything goes through `main`.

## 2.2 Order of events in one run (sequence)

```mermaid
sequenceDiagram
  participant U as Terminal
  participant M as main (Person 3)
  participant K as Key code (Person 1)
  participant D as des_block (Person 2)
  participant F as Files

  U->>M: studentID e key in out
  M->>M: check argc and mode
  M->>K: key_load with the key file name
  K->>F: read key file
  F-->>K: 8 bytes or 16 hex characters
  K-->>M: status 0 and the 64-bit key
  M->>K: key_make_subkeys with the key
  K-->>M: 16 subkeys
  M->>M: reverse the subkeys if mode is d
  M->>F: open input rb and output wb
  loop every chunk until fread returns 0
    M->>F: fread one chunk
    F-->>M: bytes
    loop every 8 byte block in the chunk
      M->>D: des_block with block and subkeys
      D-->>M: new block
    end
    M->>F: fwrite the chunk
  end
  M-->>U: return 0
```

## 2.3 Who touches which file

| File | Name comes from | Opened by | Mode | Read or written by |
| --- | --- | --- | --- | --- |
| Key file | argv[2] | Person 1 (`key_load`) | `"rb"` | Person 1 only |
| Input file | argv[3] | Person 3 | `"rb"` | Person 3 only |
| Output file | argv[4] | Person 3 | `"wb"` | Person 3 only |

## 2.4 What crosses the borders

| From | To | Data | Type |
| --- | --- | --- | --- |
| Person 3 | Person 1 | key file name | `const char *` |
| Person 1 | Person 3 | load status and the key | `int` and `uint64_t` |
| Person 3 | Person 1 | the key | `uint64_t` |
| Person 1 | Person 3 | 16 subkeys, K1 at index 0 | `uint64_t[16]`, 48 bits used in each |
| Person 3 | Person 2 | one block and the 16 subkeys (reversed if decrypting) | `uint64_t`, `uint64_t[16]` |
| Person 2 | Person 3 | the transformed block | `uint64_t` |

---

# 3. High-level architecture

```mermaid
flowchart TB
  classDef p1 fill:#dbeafe,stroke:#2563eb,color:#111
  classDef p2 fill:#dcfce7,stroke:#16a34a,color:#111
  classDef p3 fill:#ffedd5,stroke:#ea580c,color:#111
  classDef ext fill:#f3f4f6,stroke:#6b7280,color:#111

  subgraph ENV["Outside the program"]
    TERM["Terminal<br/>command line arguments"]:::ext
    KF[("Key file")]:::ext
    INF[("Input file<br/>plaintext or ciphertext")]:::ext
    OUTF[("Output file<br/>ciphertext or plaintext")]:::ext
  end
  subgraph PROG["studentID.c: one C file, gcc -O3, standard headers only"]
    subgraph APP["Application layer: PERSON 3"]
      CLI["Command-line check<br/>argc, mode e or d"]:::p3
      ECB["ECB loop<br/>chunked fread and fwrite"]:::p3
      CONV["Byte and block conversion<br/>big-endian, using shifts"]:::p3
    end
    subgraph KEYM["Key management module: PERSON 1"]
      LOAD["key_load<br/>file to 64-bit key"]:::p1
      SCHED["key_make_subkeys<br/>PC1, shifts, PC2"]:::p1
      TAB1[("Tables: PC1, PC2,<br/>shift amounts")]:::p1
    end
    subgraph CORE["Cipher core module: PERSON 2"]
      FEI["des_block<br/>IP, 16 rounds, IP-1"]:::p2
      RF["Round function F<br/>E, XOR, S-boxes, P"]:::p2
      TAB2[("Tables: IP, IP-1, E,<br/>P, S1 to S8")]:::p2
    end
  end

  TERM --> CLI
  CLI --> LOAD
  KF --> LOAD
  LOAD --> SCHED
  TAB1 -.-> SCHED
  SCHED -->|"16 subkeys"| ECB
  INF --> ECB
  ECB --> CONV
  CONV -->|"64-bit block"| FEI
  FEI --> RF
  TAB2 -.-> FEI
  TAB2 -.-> RF
  FEI -->|"result block"| CONV
  ECB --> OUTF
```

| Layer | Responsibility | Owner |
| --- | --- | --- |
| Application layer | arguments, files, the ECB loop, bytes to blocks | Person 3 |
| Key management module | key file to 64-bit key, then 16 subkeys | Person 1 |
| Cipher core module | encrypt or decrypt one 64-bit block with the given subkeys | Person 2 |
| Shared conventions | `uint64_t` everywhere, first byte is the most significant byte, `subkeys[0]` is K1, subkeys are used in the order given | all three |

**Design rules the architecture follows:**

- The application layer is the only part that knows about files (except the key file, which only Person 1 reads).
- The cipher core knows nothing about files or about encrypt versus decrypt, so one function serves both directions.
- Subkeys are computed once per run, not once per block.