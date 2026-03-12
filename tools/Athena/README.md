# Athena: Sound Termination and Non-Termination Analysis of C Programs

Athena is a framework for sound termination and non-termination analysis of C programs with pointers, arrays, bitwise operations, and data structures.

It performs program rewriting and semantic modeling before translating to a logic-based representation for verification. Athena supports complex C semantics and detects real-world bugs missed by existing tools.

---

## Architecture Overview

Athena is built using the following tools:

- **[DG](https://github.com/mchalupa/dg)**: Used for flow-sensitive pointer analysis to extract precise may-point-to sets from LLVM IR.
- **[llvm2kittel (original)](https://github.com/gyggg/llvm2kittel/tree/kou)** and **[llvm2kittel(extended)](https://github.com/icse26-anonymous/llvm2kittel)**: The original tool translates LLVM IR to Labeled Transition Systems (LTS). Athena extends it with support for arrays, structs, and bit-level operations.
- **[muval (original)](https://github.com/hiroshi-unno/coar)** and **[muval (extended)](https://github.com/icse26-anonymous/muval)**: The original MuVal performs fixpoint reasoning over μCLP formulas. Athena extends it with array, tuple, and bit-vector theories to synthesize ranking functions and detect recurrent sets.

Athena also includes the following custom components:

- **Ptr2Arr**: Rewrites pointer-based memory access into array indexing to enable analyzable memory representation.
- **SemanticAugmentor**: Adds overflow/underflow modeling to capture concrete C semantics for bounded integers.
- **TypeAnnotator**: Instruments LTS with type information of variables to enable sound reasoning about bit-level memory operations.

---

## How to Install

### Prerequisites

You need to have:
- Docker
- LLVM/Clang


### Clone Athena

```bash
git clone https://github.com/icse26-anonymous/athena.git
cd athena
```

### Build DG

Navigate to the directory that contains `build_dg.sh` and run:

```bash
./build_dg.sh
```

### Build llvm2KITTeL

Navigate to the directory that contains `build_llvm2kittel.sh` and run:

```bash
./build_llvm2kittel.sh
```


### Clone and Build MuVal

From the Athena root directory, run:

```bash
git clone https://github.com/icse26-anonymous/muval.git
cd muval
docker build -t muval .
cd ..
```


### Build Athena Components

From the Athena root directory, run:

```bash
for dir in Ptr2Arr SemanticAugmentor TypeAnnotator; do mkdir -p $dir/cmake-build-debug && cd $dir/cmake-build-debug && cmake .. && make -j && cd ../..; done
done
```


### Build Athena

From the Athena root directory, run:

```bash
mkdir -p cmake-build-debug && cd cmake-build-debug && cmake .. && make -j && cd ..
done
```

---

## How to Run

```bash
./Athena <path/to/SourceCode.c> \
  --semantic-augmentor-mode=none/only-bv/only-nobv/all \
  --type-annotator-mode=none/only-bv/only-nobv/all \
  --signedness-info=none/only-bv/only-nobv/all \
  --unreachable-exit=false/true
```

### Argument Modes

* **SemanticAugmentor / TypeAnnotator Modes:**

  * `none`: do not apply
  * `only-bv`: apply only if program has bitwise operations
  * `only-nobv`: apply only if program has no bitwise operations
  * `all`: always apply

* **--unreachable-exit**

  * `true`: reaching an `unreachable` block is interpreted as program exit (termination)
  * `false`: `unreachable` blocks are treated as infinite loops (non-termination bug)

---

## Benchmark Settings

* **TermCOMP Benchmarks**

  ```bash
  --semantic-augmentor-mode=none \
  --type-annotator-mode=none \
  --signedness-info=none \
  --unreachable-exit=true
  ```

* **Shi et al. Benchmarks**

  * *Modulo-based encoding:*

    ```bash
    --semantic-augmentor-mode=only-nobv \
    --type-annotator-mode=only-bv \
    --signedness-info=only-bv \
    --unreachable-exit=true
    ```

  * *Bitvector-based encoding:*

    ```bash
    --semantic-augmentor-mode=none \
    --type-annotator-mode=all \
    --signedness-info=all \
    --unreachable-exit=true
    ```

---

## Batch Evaluation

To evaluate TermCOMP and Shi et al. benchmarks automatically:

```bash
./run_Athena.sh
```

Place `Athena`, the `Benchmarks` folder, and `run_Athena.sh` script in the same directory.

---

## Note on Undefined Behavior

Athena currently adopts the **Angelic/Angelic interpretation** of undefined behavior. This means:

* Termination is proven if the program terminates under *some* interpretation of undefined behavior.
* Non-termination is proven if the program may diverge under *some* interpretation.

Detecting or verifying undefined behavior under demonic semantics (i.e., conservative interpretation) is left for future work.

Benchmarks with undefined behavior:  
Undefined\_Behavior\_1\_NT.c  
Undefined\_Behavior\_1\_T.c   
Undefined\_Behavior\_2\_NT.c   
Undefined\_Behavior\_2\_T.c   
Undefined\_Behavior\_3\_NT.c   
Undefined\_Behavior\_3\_T.c   

Benchmark X is wrongly classigied as nonterminating.