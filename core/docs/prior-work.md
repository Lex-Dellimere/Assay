# Prior work for eight Assay ideas

## How this was checked

* Date of the search is 2026-12-16. Tools were Exa web search, Exa page fetch, WebSearch,
  WebFetch and, for one text file on GitHub, curl.
* A work stands under "Closest prior work" or "Other work read" only when its URL returned
  page text to one of those tools and I read the stated claim in that text.
* A work I know of but did not fetch stands under "Not confirmed".
* Where I read only an abstract, the entry says so.
* Where a page gave no year, the entry says so.
* Two ideas were also tested on this machine with gcc 14.2.0 and clang 20.1.8 for x86-64 at
  `-O2`. The test files are short C functions over bit fields. The results stand under
  "Local compiler test".

## Idea 1. One notation for descriptions and facts

### Closest prior work

* Wuffs, Google, no year on the pages.
  https://github.com/google/wuffs/blob/main/doc/note/interval-arithmetic.md
  https://github.com/google/wuffs/blob/main/doc/note/facts.md
  A user writes a refined integer type such as `base.u32[0 ..= 10]`. The checker computes the
  range of each expression with interval arithmetic, the pages write those ranges in the same
  bracket form, and an assignment passes when the range of the right side lies wholly inside
  the range of the left side. This covers one range notation for declared and computed ranges
  and the check as inclusion. The pages I read describe no known bits, no multiples and no
  wire layouts, and Wuffs "facts" are a separate list of boolean expressions.
* Linux eBPF verifier, kernel documentation, no year on the page, with Vishwanathan, Shachnai,
  Narayana and Nagarakatte, 2022, "Sound, Precise, and Fast Abstract Interpretation with
  Tristate Numbers", CGO.
  https://docs.kernel.org/bpf/verifier.html
  https://doi.org/10.1109/cgo53902.2022.9741267
  The verifier keeps, for each register, signed and unsigned bounds and a tnum of known bits,
  and its log prints that state beside instructions. This covers the domain of ranges with
  known bits and the printing of inferred facts. The user writes no description in that form.
* EverParse 3D, Swamy, Ramananandro, Rastogi and others, 2022, "Hardening Attack Surfaces
  with Formally Proven Binary Format Parsers", PLDI, and the 3D manual.
  https://project-everest.github.io/everparse/3d-lang.html
  https://dl.acm.org/doi/pdf/10.1145/3519939.3523708
  A wire field carries a bit width and a rule, as in `UINT32 y : 10 { y <= 900 }`, and the
  verifier knows the bounds that follow from the width. This covers rules written at the wire
  field. The rules are boolean expressions that the generated validator tests, and F* verifies
  the validator. The manual describes no inference that prints facts in the same form.
* Rondon, Kawaguchi and Jhala, 2008, "Liquid Types", PLDI, and its use in Sail (POPL
  2019).
  https://dl.acm.org/doi/10.1145/1375581.1375602
  https://www.cl.cam.ac.uk/~pes20/sail/sail-popl2019.pdf
  Liquid Types infers refinement types from a set of qualifiers, so inferred facts are types.
  Sail uses a system modelled on it for integer ranges and bitvector lengths and solves the
  constraints with Z3. This covers inferred facts that share the form of declared types. The
  facts are predicates sent to a solver. Neither has a fixed domain of range, bits and
  multiples that is also the wire notation.
* Cousot, 1997, "Types as Abstract Interpretations", POPL.
  https://dl.acm.org/doi/10.1145/263699.263744
  The paper derives type systems as abstract interpretations of a semantics. This covers the
  theory that a type notation and an abstract domain can be one object. Its subject is the
  lambda calculus. I read the abstract only.

### Other work read

* McCann and Chandra, 2000, "PacketTypes: Abstract Specification of Network Protocol
  Messages", SIGCOMM.
  https://sigcommconfs.hosting2.acm.org/sigcomm/2000/conf/paper/sigcomm2000-9-2.pdf
  A packet layout plus constraints on its fields is a type, and a refinement operator adds
  constraints to a type. The constraints are equations and inequalities over field
  attributes.
* Frama-C Eva manual, no year in the text I read.
  https://www.frama-c.com/download/frama-c-eva-manual.pdf
  Eva prints a value as an interval with a congruence, for example `[4..60],0%4`. The user
  writes ACSL predicates, which is a different notation.

### Not confirmed

* Whiley and Ada range subtypes. I believe both let a user declare integer ranges that a
  checker then uses. I fetched no page on how either prints inferred facts.
* A paper I recall as "Data Flow Refinement Type Inference" by Pavlinovic, Su and Wies. I
  believe it frames refinement type inference as abstract interpretation over a chosen
  domain. I did not fetch it, so the title and authors are from memory.

### Verdict

Parts exist, the whole was not found.

* Wuffs has one notation and the inclusion test for ranges only, and the pages I read
  describe no wire layouts.
* The eBPF verifier has the range and bits domain and prints it, and has no user notation.
* EverParse 3D and PacketTypes put rules on wire fields, and prove or match them by other
  means than a shared domain.
* Liquid Types and Sail infer facts in the form of types, and hand them to a solver.

### Sentence for the design document

Assay uses one notation and one data structure for wire descriptions and for inferred facts,
and checks by inclusion. Wuffs does this for integer ranges [Wuffs interval arithmetic note],
the eBPF verifier tracks ranges and known bits with no user notation [kernel verifier
documentation, Vishwanathan 2022], EverParse 3D and PacketTypes write rules on wire fields
[Swamy 2022, McCann 2000], and Cousot 1997 gives the theory. We found no system that joins
these parts.

### Searches

* Wuffs refinement types, facts and interval arithmetic.
* tnum and the eBPF verifier log.
* EverParse 3D field constraints.
* A language that prints inferred value ranges in the syntax of user range declarations, with
  known bits and congruence, for packet field layouts.

## Idea 2. One bytecode run three ways, shown side by side

### Closest prior work

* Holter, Hennoste, Lam, Saan and Vojdani, 2024, "Abstract Debuggers: Exploring Program
  Behaviors using Static Analysis Results", Onward!.
  https://dl.acm.org/doi/10.1145/3689492.3690053
  A debugger style interface steps through the abstract states that the Goblint analyser
  computed. This covers a user facing step command over inferred facts. It shows no concrete
  values beside them, no emitted code and no reason for an optimisation.
* Mopsa interactive engine, user manual, with Monat, Ouadjaout and Miné, 2024, "Easing
  Maintenance of Academic Static Analyzers".
  https://mopsa.gitlab.io/mopsa-analyzer/user-manual/interactive/overview.html
  https://arxiv.org/html/2407.12499v2
  A gdb style prompt runs the analysis step by step, sets breakpoints and prints the abstract
  value of chosen variables. The paper describes running two analyses of one program side by
  side in a terminal multiplexer. This covers the step command and a side by side view of two
  abstract runs. It has no concrete run and no target code.
* Darais, Labich, Nguyen and Van Horn, 2017, "Abstracting Definitional Interpreters", ICFP.
  https://dl.acm.org/doi/10.1145/3110256
  One interpreter written in monadic style yields a concrete interpreter and abstract
  interpreters. This covers one definition run on concrete values and on abstract values. It
  has no translation to a host language and no stepper for users.
* Linux eBPF, kernel documentation, no year on the pages.
  https://docs.kernel.org/bpf/verifier.html
  https://docs.kernel.org/networking/filter.html
  One bytecode is run by an interpreter or by JIT compiled code, and the verifier tracks
  ranges and known bits over the same bytecode and prints register state in its log. This
  covers one bytecode with three uses and a per instruction listing of inferred facts. The
  pages describe no single command that shows the concrete value, the fact and the emitted
  code for one step.
* Koitz-Hristov, Mandl and Wotawa, 2025, "VisOpt: Visualization of Compiler Optimizations for
  Computer Science Education", SIGCSE TS.
  https://dl.acm.org/doi/pdf/10.1145/3641554.3701832
  A web tool steps forward and back through local optimisations, in a source view, a flow
  graph or three address view and a target code view, and prints the reason for each change
  and the symbol table entries it used. This covers a stepper over three address code that
  names the reason for each optimisation. It runs no concrete execution, and its
  optimisations are local ones such as constant folding and copy propagation.

### Other work read

* LLVM optimization remarks and opt-viewer, page last updated 2026-12-12.
  https://llvm.org/docs/Remarks.html
  Passes report whether an optimisation ran or was missed and for what reason.
* Compiler Explorer LLVM pipeline view, forum post dated 2023-03-16.
  https://discourse.llvm.org/t/dump-ir-after-each-pass-into-separate-file/69236/10
  The view lists each pass that changes the IR and the change it made.
* Van Horn and Might, 2010, "Abstracting Abstract Machines".
  https://arxiv.org/abs/1007.4446
  Abstract machines are turned into abstract interpreters of themselves.
* Bourdoncle, 1993, "Abstract debugging of higher-order imperative languages", PLDI.
  https://dl.acm.org/doi/abs/10.1145/155090.155095
  Abstract interpretation finds the origin of bugs before a program runs. The Syntox system
  finds ranges of scalar variables in Pascal. I read the abstract only.
* Lerner, 2020, "Projection Boxes", CHI.
  https://cseweb.ucsd.edu/~lerner/papers/projection-boxes-chi2020.pdf
  A box beside each line lists the concrete values of variables at that line.
* Rauch, Rein, Ramson, Lincke and Hirschfeld, 2019, "Babylonian-style Programming".
  https://arxiv.org/abs/1902.00549
  Probes on expressions list the concrete values that live examples produce.

### Not confirmed

* The Racket macro stepper. I believe it steps through macro expansion of a program. I did
  not fetch a page for it.
* Julia `@code_typed` and Cthulhu.jl. I believe they print the inferred type beside each
  statement of lowered code. I did not fetch a page for them.
* The Frama-C graphical interface for Eva. I believe it lists inferred values per statement.
  I did not fetch a page for it.

### Verdict

Parts exist, the whole was not found.

* Abstract debuggers (Holter 2024, Mopsa) step through inferred facts and lack the concrete
  run and the emitted code.
* Darais 2017 runs one definition two ways and lacks the translation and the user command.
* eBPF runs one bytecode three ways and lacks the joint view.
* VisOpt and LLVM remarks give the reason for an optimisation and lack the concrete values
  and the value facts.
* Projection Boxes and Babylonian programming list concrete values per line and lack the
  inferred facts.

### Sentence for the design document

Assay runs one bytecode on concrete bits, on descriptions and through a line for line
translation, and one command lists all three per step with the fact behind each optimisation.
Stepping through inferred facts is borrowed from abstract debuggers [Holter 2024, Mopsa
manual], one definition run two ways from Darais 2017, and the reason per optimisation from
LLVM remarks and VisOpt 2025. We found no tool that lists the concrete value, the inferred
fact and the emitted code together.

### Searches

* Abstract debuggers, Bourdoncle 1993, Mopsa interactive engine.
* Abstracting definitional interpreters, abstracting abstract machines.
* Compiler Explorer pipeline viewer, LLVM remarks, opt-viewer.
* Projection boxes, Babylonian programming.
* A stepper that lists concrete value, abstract value and generated code per bytecode
  instruction.

## Idea 3. Machine width chosen per target from inferred ranges

### Closest prior work

* Sail, 2019, "ISA Semantics for ARMv8-A, RISC-V, and CHERI-MIPS", POPL. The text I read did
  not show the author list. I believe the first author is Armstrong.
  https://www.cl.cam.ac.uk/~pes20/sail/sail-popl2019.pdf
  Sail integers have arbitrary precision. The C backend asks Z3 whether the constraints on an
  integer type bound it within a signed 64 bit integer and then uses a fixed width integer in
  place of GMP. The paper says smaller widths were considered and left out. This covers
  mathematical integers held in a machine integer when a range is proved. It uses one width
  on every target.
* CMUCL Python compiler, CMUCL User's Manual, no year on the pages.
  https://cmucl.org/docs/cmu-user/html/Word-Integers.html
  https://cmucl.org/docs/cmu-user/html/Operation-Specific-Type-Inference.html
  https://cmucl.org/docs/cmu-user/html/Dynamic-Type-Inference.html
  Lisp integers are unbounded. The compiler derives integer range types from operations and
  from comparisons, and uses fixnum or full word arithmetic when it can prove the range, and
  generic bignum arithmetic when it cannot. This covers inferred ranges that pick a machine
  representation with no undefined behaviour. The pages describe fixnum and 32 bit word forms
  and no choice among register widths by target.
* Dafny newtypes, Leino, "Dafny Power User: How to choose your number types", no year in the
  text I read, and the Dafny reference manual.
  https://leino.science/papers/krml289.html
  https://github.com/dafny-lang/dafny/blob/master/docs/DafnyRef/Types.md
  Dafny `int` is unbounded. For a newtype with a range, the compiler picks the smallest native
  type of the compilation target that holds the range, and the page lists a different choice
  for C#, Go, Java, JavaScript and Python. This covers a per target choice from a range. The
  user declares the range, the compiler finds it by a syntactic scan, and the choice is the
  tightest storage type.
* Stephenson, Babb and Amarasinghe, 2000, "Bitwidth Analysis with Application to Silicon
  Compilation", PLDI.
  https://doi.org/10.1145/349299.349317
  The Bitwise compiler propagates value ranges forward and backward through a C program to
  find the fewest bits for each operand, and feeds a hardware compiler. This covers widths
  from inferred ranges. The source language has fixed width integers, the paper states that
  the analysis assumes an error free program, and the target is custom hardware.
* LLVM, language reference and `SimplifyIndVar.cpp`, current sources.
  https://www.llvm.org/docs/LangRef.html
  https://llvm.org/doxygen/SimplifyIndVar_8cpp_source.html
  The data layout string lists the native integer widths of each target, for example 8, 16,
  32 and 64 for x86-64. Induction variable widening removes sign and zero extensions and
  tests the no signed wrap and no unsigned wrap flags to do so. This covers a width
  preference per target and widening to drop extensions. The widening leans on flags that
  make overflow a poison value.

### Other work read

* Kawahito, Komatsu and Nakatani, 2002, "Effective sign extension elimination", PLDI.
  https://dl.acm.org/doi/abs/10.1145/512529.512552
  A Java JIT for IA-64 removes most sign extensions of 32 bit values in 64 bit registers. I
  read the abstract only.
* V8 TurboFan, code review dated 2014-10-23 and a commit dated 2017-08-25.
  https://codereview.chromium.org/636283009/
  https://chromium.googlesource.com/v8/v8/+/61b5124e8cad1eb67f936146e3b6222e85de1291
  Range types of JavaScript numbers drive the lowering of arithmetic, and an overflow check
  goes away when the types prove the result stays in the safe integer range.
* Chisel and FIRRTL width inference, no year on the pages.
  https://www.chisel-lang.org/docs/explanations/width-inference
  https://github.com/chipsalliance/firrtl-spec/blob/main/spec.md
  The compiler infers the least width of an unsized signal from the widths that drive it.
* Ada Reference Manual, 2022 edition, section 3.5.4.
  https://www.adaic.org/resources/add_content/standards/22rm/html/RM-3-5-4.html
  The base range of a signed integer type includes at least the declared range.
* RISC-V unprivileged manual, RV64 chapter source, no year on the page.
  https://raw.githubusercontent.com/riscv/riscv-isa-manual/main/src/unpriv/rv64.adoc
  The RV64 calling convention sign extends 32 bit arguments and results, unsigned ones too,
  and conversion between unsigned and signed 32 bit integers is a no-op in that form.

### Not confirmed

* Whiley. I believe it has unbounded integers and a verifier. I did not fetch a page on its
  code generation.
* JavaScriptCore and LuaJIT range or narrowing passes. I believe both narrow numbers to 32
  bit integers from inferred ranges. I did not fetch pages for them.
* "RISC-V Sign Extension Optimizations", LLVM developer meeting 2022 slides. A search listed
  the file. I did not read it.

### Verdict

Parts exist, the whole was not found.

* Sail and CMUCL hold unbounded integers in machine integers from proved ranges, and choose
  no width per target for speed.
* Dafny chooses per target from a declared range and picks the tightest storage type.
* Bitwise infers widths for C and for hardware and assumes an error free program.
* LLVM prefers widths per target and widens to drop extensions with the help of wrap flags.

### Sentence for the design document

Holding unbounded integers in machine integers once a range is proved is borrowed from the
CMUCL Python compiler and from Sail [CMUCL manual, Sail POPL 2019]. Dafny picks a native type
per target from a declared range [Leino], and Bitwise infers bit widths from ranges
[Stephenson 2000]. Assay picks a register width per target from inferred ranges with no
reliance on undefined behaviour. We found no system that documents that step.

### Searches

* Sail C backend integer representation.
* CMUCL and SBCL integer type derivation.
* Bitwise, FIRRTL and Chisel width inference.
* Dafny newtype native type.
* LLVM native integer widths, induction variable widening.
* V8 range types.
* A compiler that picks 32 or 64 bit registers per target from range analysis for a language
  with arbitrary precision integers.

## Idea 4. Inferred facts emitted as checked statements in the target language

### Closest prior work

* Necula and Lee, 1998, "The Design and Implementation of a Certifying Compiler", PLDI.
  https://dl.acm.org/doi/10.1145/277652.277752
  The Touchstone compiler emits assembly code with type specifications and loop invariant
  annotations. A separate generator of verification conditions, a prover and a proof checker
  validate them, and the paper states that the compiler and the prover need not be correct.
  This covers the whole idea for typing invariants. Its target is annotated assembly.
* Reiher, Senier, Castrillon and Strufe, 2019, "RecordFlux: Formal Message Specification and
  Generation of Verifiable Binary Parsers".
  https://arxiv.org/abs/1910.02146
  A generator turns message specifications into SPARK code with function contracts, the SPARK
  tools prove the absence of runtime errors, and the paper states that the generator need not
  be trusted for that property. This covers the whole idea for packet parsers, with a host
  language that has its own prover.
* Baudin, 2017, "Deductive Verification with the Help of Abstract Interpretation", preprint.
  https://inria.hal.science/hal-01634318
  An abstract interpreter infers loop invariants in Why3, adds them as if the user wrote
  them, and external provers check them, so the abstract interpreter need not be trusted.
  This covers inferred facts from an abstract domain checked again by a prover. Source and
  target are one language.
* Albert, Puebla and Hermenegildo, 2008, "Abstraction-Carrying Code: a Model for Mobile Code
  Safety", New Generation Computing, with an earlier conference paper.
  https://link.springer.com/article/10.1007/s00354-008-0039-7
  https://cliplab.org/papers/lpar04-ai-safety.pdf
  The fixpoint of an abstract interpreter travels with the code as a certificate, and the
  consumer checks it in one pass with a simple checker. This covers an untrusted inference
  whose result is checked again. The checker is a second abstract interpreter.
* "Boogie: A Modular Reusable Verifier for Object-Oriented Programs". The text I read did not
  include the author list or the year.
  https://plv.colorado.edu/bec/papers/fmco05-boogie.pdf
  Boogie infers loop invariants by abstract interpretation and inserts them at loop heads as
  assume statements. This covers abstract interpretation as an invariant generator for a
  deductive verifier. The prover takes these invariants as given.

### Other work read

* Beyer, Dangl, Dietsch and Heizmann, 2016, "Correctness Witnesses: Exchanging Verification
  Results between Verifiers", FSE.
  https://dl.acm.org/doi/10.1145/2950290.2950351
  A verifier writes its invariants to a witness file and a second tool validates them.
* Rinard, 1999, "Credible Compilation", MIT-LCS-TR-776.
  https://people.csail.mit.edu/rinard/techreport/MIT-LCS-TR-776.pdf
  The compiler emits a proof that its analysis results and its transformed program are right,
  and a simple checker verifies the proof.
* Frama-C Eva manual.
  https://www.frama-c.com/download/frama-c-eva-manual.pdf
  Alarms that Eva cannot rule out become ACSL assertions that other plug-ins may prove.

### Not confirmed

* Crab with SeaHorn, and Astree as an invariant source for other provers. I believe Crab
  invariants strengthen the verification conditions of SeaHorn. I did not fetch pages for
  them.
* Translation validation. I believe the first paper is by Pnueli, Siegel and Singerman and
  that the method checks each compiler run after the fact. I did not fetch it.
* Necula and Lee's first proof-carrying code papers. I read the 1998 compiler paper, which
  names proof-carrying code, and did not fetch the earlier papers.

### Verdict

Exists. Necula and Lee 1998 has a compiler that emits its invariants with the target code for
a separate checker and that need not be trusted. RecordFlux 2019 does the same for packet
parsers through SPARK contracts. Baudin 2017 does it with invariants from an abstract
interpreter.

### Sentence for the design document

Assay emits its inferred facts and loop invariants as `prove` and `invariant` statements, so
the Mettle prover checks the inference again. This is certifying compilation, borrowed from
Necula and Lee 1998. RecordFlux does the same for packet parsers with SPARK [Reiher 2019],
and Baudin 2017 checks invariants from an abstract interpreter with external provers.

### Searches

* Certifying compiler, loop invariants emitted with target code.
* Why3 infer-loop, Frama-C Eva with WP, Boogie invariant inference.
* Abstraction-carrying code, credible compilation.
* Correctness witnesses.
* RecordFlux and SPARK.

## Idea 5. Lane arithmetic in one general register, allowed by range proofs

### Closest prior work

* Lamport, 1975, "Multiple byte processing with full-word instructions", Communications of
  the ACM.
  https://doi.org/10.1145/360933.360994
  Several small fields share one word. One full word add sums all of them when each value has
  a small range, a spare bit per field stops a carry from reaching the next field, and masks
  built with full word instructions handle comparisons. This covers the technique and its
  condition on ranges. A programmer applies it by hand.
* Fisher and Dietz, 1998, "Compiling for SIMD Within a Register", LCPC, and the SWARC and Scc
  pages.
  https://dl.acm.org/doi/10.5555/645676.663771
  https://aggregate.org/SWAR/Swarc/Scc.html
  SWARC is a C dialect with arrays of fields of a stated least width, such as `char:7[100]`,
  and the Scc compiler picks the layout and emits MMX code or ordinary 32 bit integer
  instructions. This covers a language and compiler with packed lanes. I read the abstract
  and the project page. Neither mentions range inference that removes the carry handling, or
  fields of a wire layout.
* GCC, `tree-vect-generic.cc`, current sources.
  https://gnu.googlesource.com/gcc/+/trunk/gcc/tree-vect-generic.cc
  When a target has no vector mode for a vector add, subtract or negate, GCC computes it a
  word at a time with two masks, provided four or more elements fit a word. This covers a
  shipped compiler that emits lane arithmetic in general registers on its own. It always
  applies the masks.
* Fey and Gorlatch, 2024, "Compiler-Driven SWAR Parallelism for High-Performance Bitboard
  Algorithms", IPDPSW.
  https://doi.org/10.1109/ipdpsw63119.2024.00163
  A compiler turns array based C code into integer arithmetic with lanes in a register. I
  read the abstract only. It does not mention range analysis.
* Anderson, Doyle and Gregg, 2019, "Scalar Arithmetic Multiple Data: Customizable Precision
  for Deep Neural Networks", ARITH.
  https://doi.org/10.1109/arith.2019.00018
  The paper reviews Lamport and Fisher and Dietz, describes permanent and temporary spacer
  bits, and gives lane operations for any lane width in scalar registers. This covers lanes
  of any width with carry control by spacer bits. It has no range proofs.

### Local compiler test

Four 8 bit fields in a 32 bit struct, each operand masked to 7 bits, added field by field.

* gcc 14.2.0 and clang 20.1.8 at `-O2` both moved the words to SSE registers.
* With `-mgeneral-regs-only`, clang emitted four masked adds joined by `or`, and gcc
  extracted and added each field alone. Neither emitted one 32 bit add.

### Not confirmed

* Larsen and Amarasinghe, 2000, on superword level parallelism. I believe it packs scalar
  statements into SIMD instructions. I did not fetch it.
* ISPC, Halide and Futhark. I believe all three target SIMD registers. I did not fetch pages
  for them.
* Usuba. I believe it is a language for bit sliced ciphers. I did not fetch it.

### Verdict

Parts exist, the whole was not found.

* Lamport 1975 has the technique and the range condition, applied by hand.
* SWARC has lanes as a language feature and, in the text I read, no range proofs.
* GCC emits lane arithmetic on its own and always masks.
* No work I read lets inferred ranges of declared layout fields remove the carry handling.

### Sentence for the design document

Adding or comparing several fields of one word with one instruction is borrowed from Lamport
1975 and from the SWAR work of Fisher and Dietz 1998, and GCC already lowers vector adds to
masked word arithmetic [tree-vect-generic.cc]. In Assay the inferred ranges of layout fields
prove that no carry crosses a field border, so the masks go away. We found no compiler that
does this from range proofs.

### Searches

* SWAR compiler, SIMD within a register, SWARC, Scc.
* Lamport multiple byte processing.
* GCC word mode vector lowering.
* A compiler that merges adds of adjacent bit fields into one word add when range analysis
  proves no carry.

## Idea 6. Several field rules fused into one test

### Closest prior work

* Engler and Kaashoek, 1996, "DPF: Fast, Flexible Message Demultiplexing using Dynamic Code
  Generation", SIGCOMM.
  https://conferences.sigcomm.org/sigcomm/1996/papers/engler.pdf
  Atom coalescing joins equality tests on adjacent fields, such as the two 16 bit TCP ports,
  into one 32 bit compare. This covers fusing equality rules on adjacent fields in a packet
  filter compiler. It has no range rules.
* GCC, `fold-const.cc`, current sources.
  https://gnu.googlesource.com/gcc/+/refs/heads/master/gcc/fold-const.cc
  `fold_truth_andor_1` merges two equality tests on fields of one object into a single masked
  compare, and also folds range tests on one value. This covers equality rules on bit fields
  of one word.
* LLVM InstCombine, `InstCombineAndOrXor.cpp`, current sources.
  https://www.llvm.org/doxygen/InstCombineAndOrXor_8cpp_source.html
  `foldLogOpOfMaskedICmps` folds two masked equality compares of one value into one masked
  compare. `foldAndOrOfICmpsUsingRanges` folds two compares of one value into one compare by
  range reasoning, and reads a compare under a high bit mask as a range. This covers both
  kinds of fusing for one value.
* LLVM MergeICmps, current sources.
  https://www.llvm.org/doxygen/MergeICmps_8cpp_source.html
  Chains of equality compares over adjacent struct fields become one `memcmp`, later expanded
  to a wide compare. This covers equality over adjacent whole fields.
* Begel, McCanne and Graham, 1999, "BPF+: Exploiting Global Data-flow Optimization in a
  Generalized Packet Filter Architecture", SIGCOMM.
  https://dlnext.acm.org/doi/10.1145/316194.316214
  The optimiser removes redundant predicates across a filter by partial redundancy
  elimination and predicate assertion propagation. This covers global optimisation of field
  tests. It removes repeated tests and does not join different ones.

### Local compiler test

One byte with `version` in the high four bits and `ihl` in the low four bits.

* `version == 4 && ihl == 5` became one byte compare with 69 in gcc 14.2.0 and clang 20.1.8.
* `version == 4 && ihl >= 5` stayed two tests in both compilers. Neither emitted the single
  range test from 0x45 to 0x4F.

### Not confirmed

* Bailey and others, 1994, PathFinder. The DPF paper names it as the fastest earlier filter
  engine. I did not fetch it.
* P4 parser optimisation and Leapfrog. I believe they minimise or verify parser state
  machines. I did not fetch pages for them.
* EverParse on this point. I read its manual and its 2022 paper for field constraints. I read
  nothing in them about fusing constraints.
* LLVM switch lowering to bit tests. I did not fetch a page for it.

### Verdict

Parts exist, the whole was not found.

* DPF, GCC and LLVM fuse equality rules on adjacent fields. Borrow that part.
* LLVM fuses two range rules on one value.
* A fixed high field with a range on the low field, fused into one range test on the word,
  appears in no work I read and in neither compiler I tested.
* No work I read derives the fused test from a set algebra over field descriptions.

### Sentence for the design document

Fusing equality rules on adjacent fields into one compare is borrowed from DPF atom
coalescing [Engler 1996], and GCC and LLVM do the same for bit fields [fold-const.cc,
InstCombine]. Assay derives the fused test from the descriptions, so a fixed field beside a
range field becomes one range test on the word. We found no compiler that does that case, and
gcc 14.2 and clang 20.1 did not in our test.

### Searches

* DPF atom coalescing, BPF+ optimiser.
* GCC bit field compare merging, ifcombine.
* LLVM MergeICmps, InstCombine folding of two compares.
* Combining an equality test on one bit field and a range test on the next into one unsigned
  range compare.

## Idea 7. Scaled unit fields

### Closest prior work

* CAN DBC signal definitions, described by Falch, CSS Electronics, page updated December 2024.
  https://www.csselectronics.com/pages/can-dbc-file-database-intro
  https://imatrixsys.com/tutorials/pages/DBC-01-syntax-and-encoding.html
  Each signal line gives a start bit, a bit length, and a scale and offset, and the physical
  value is the offset plus the scale times the raw value. This covers a layout field with a
  declared scale and a program that sees the scaled value. The second page says the
  format has no official published specification. Neither page speaks of a compiler fact.
* Ada Reference Manual, 2022 edition, section 3.5.9, fixed point types.
  https://www.adaic.org/resources/add_content/standards/22rm/html/RM-3-5-9.html
  The values of a fixed point type are the integral multiples of a number called the small of
  the type, and a program may specify the small. This covers a type whose values are the
  multiples of a declared unit. The section says implementations may support only powers of
  two as small. It is a numeric type and has no link to a wire layout in that section.
* Spicy, Zeek project documentation, no year on the page.
  https://docs.zeek.org/projects/spicy/en/latest/programming/parsing.html
  A field attribute `&convert=EXPR` stores the value of an expression over the parsed value,
  as in `$$ * mult`, and bit ranges of a bitfield accept the attribute. This covers a field
  whose program value differs from its stored value. The expression is free form.
* Kaitai Struct user guide, no year on the page.
  https://doc.kaitai.io/user_guide.html
  A value instance names an expression over parsed fields, and the guide parses the IPv4
  version and header length as two 4 bit fields. This covers a second, computed name beside
  the raw field. The raw count stays visible.
* RecordFlux language reference, no year on the page, and PacketTypes, 2000.
  https://docs.adacore.com/live/wave/recordflux/html/recordflux_lr/language_reference.html
  https://sigcommconfs.hosting2.acm.org/sigcomm/2000/conf/paper/sigcomm2000-9-2.pdf
  Both write the unit conversion as arithmetic in a size rule, as in a size of a length field
  times 8, or a byte count of `ihl#value * 4 - 20`. This covers the conversion stated in the
  layout. The field itself stays a raw count.

### Other work read

* Engler and Kaashoek, 1996, DPF.
  https://conferences.sigcomm.org/sigcomm/1996/papers/engler.pdf
  Alignment estimation tracks a lower bound on the alignment of the message pointer from the
  shifts applied to it, and keeps word alignment when every shift is a multiple of four. This
  is a "multiple of N" fact inside a packet filter compiler, found from the code.
* Frama-C Eva manual.
  https://www.frama-c.com/download/frama-c-eva-manual.pdf
  Eva values carry a congruence, as in `[4..60],0%4`.

### Not confirmed

* Nail, DFDL, P4 and CMSIS-SVD. I believe each writes a length in units through an expression
  or a units property, and that none has a scaled field that feeds a compiler. I did not
  fetch pages for them. One search for DFDL returned its specification index with no text on
  scaled fields.
* Erlang bit syntax. I believe a segment size takes a `unit` multiplier. I did not fetch a
  page for it.

### Verdict

Parts exist, the whole was not found.

* DBC, Ada fixed point types and Spicy `&convert` give a field or type a declared scale.
* Kaitai, RecordFlux and PacketTypes state the conversion as an expression beside a raw
  field.
* DPF and Eva hold "multiple of N" facts that they find from code.
* No work I read passes a declared scale on a layout field to a compiler as a "multiple of N"
  fact.

### Sentence for the design document

A layout field with a declared scale is borrowed from CAN DBC signals and from Ada fixed
point types [Falch 2024, Ada RM 3.5.9], and Spicy converts a parsed field with an expression
[Spicy documentation]. In Assay the declared unit also gives the compiler the fact "multiple
of N". We found no system that joins the two.

### Searches

* DBC signal factor and offset.
* Ada fixed point small.
* RecordFlux IHL, Spicy `&convert`, Kaitai value instances.
* A packet layout language with a scale or units attribute on a field.
* A binary format language whose scaled field feeds congruence analysis in a compiler.

## Idea 8. An error message that names the separating condition

### Closest prior work

* Braquehais and Runciman, 2017, "Extrapolate: generalizing counterexamples of functional test
  properties", IFL.
  https://eprints.whiterose.ac.uk/id/eprint/129498/1/extrapolate_v3.3_camera_ready.pdf
  https://hackage.haskell.org/package/extrapolate-0.4.6/docs/Test-Extrapolate.html
  After a property fails, the tool replaces parts of the counterexample with variables, where
  a repeated variable states that two parts are equal, and then searches candidate side
  conditions built from background functions for one under which every tested input fails. It
  prints, for a faulty sort, the form `x:xs when elem x xs` below the counterexample. This
  covers the search over simple predicates and the condition that no passing input meets it.
  It does not require that every failing input meets the condition, and it prints the
  condition after the counterexample.
* Kampmann, Havrikov, Soremekun and Zeller, 2020, "When does my program do this? Learning
  circumstances of software behavior", ESEC/FSE.
  https://dl.acm.org/doi/abs/10.1145/3368089.3409687
  Alhazen parses inputs with a grammar, trains a decision tree on input features to tell
  failing runs from passing runs, and generates new inputs to refine the tree. Its example
  result is that grep fails when a fixed strings option meets an empty search string. This
  covers a predicate over inputs that separates failing from passing in both directions. It
  needs a grammar, and its output is a tree.
* Hypothesis explain phase, added in version 6.5.0 of 2021-03-07 and extended in 6.73.0 of
  2023-04-25.
  https://hypothesis.readthedocs.io/en/latest/changelog.html
  The phase reports lines of code run by every failing example and by no passing example, and
  marks each argument of the minimal example that may take any other generated value. This
  covers a failing against passing comparison inside a property testing tool and a note on
  which arguments matter. It states no predicate over the inputs.
* Pike, 2014, "SmartCheck: Automatic and Efficient Counterexample Reduction and
  Generalization", Haskell Symposium.
  https://leepike.github.io/pub_pages/smartcheck.html
  The tool generalises a counterexample to a formula for a class of counterexamples. The
  Extrapolate paper says it does not allow repeated variables. I read the abstract only.
* Liblit, Naik, Zheng, Aiken and Jordan, 2005, "Scalable Statistical Bug Isolation", PLDI.
  https://pages.cs.wisc.edu/~liblit/pldi-2005/pldi-2005.pdf
  Predicates sampled at program points are scored by how well they predict failure, and a
  predicate that is true in some failing run and in no passing run gets the top score. This
  covers the separating test. Its predicates sit at program points, and its data are feedback
  reports from sampled runs of an instrumented program.

### Not confirmed

* Daikon, Ernst and others. The Liblit paper cites it as a tool that finds likely invariants
  from traces. I did not fetch it.
* Zeller's delta debugging and Groce's work on explaining counterexamples. I believe the
  first reduces a failing input and the second compares a failing trace with near passing
  ones. I did not fetch them.
* QuickCheck shrinking and `classify`. I did not fetch pages for them.

### Verdict

Parts exist, the whole was not found. The missing part is small.

* Extrapolate finds a simple side condition under which all tested inputs fail. It lacks the
  test that every failing input meets the condition, and the first line placement.
* Alhazen separates failing from passing inputs in both directions. It needs a grammar and
  prints a decision tree.
* Hypothesis compares failing and passing runs and names lines and free arguments.

### Sentence for the design document

The separating condition in an Assay error message is borrowed from Extrapolate, which prints
a side condition under which a property fails [Braquehais 2017], and from Alhazen, which
learns input features that split failing runs from passing runs [Kampmann 2020]. Assay keeps
a condition only when every failing input and no passing input meets it, and prints it first.

### Searches

* Extrapolate, SmartCheck, generalised counterexamples.
* Hypothesis explain phase.
* Alhazen, learning circumstances of failure.
* Statistical bug isolation, Daikon.

## Things found that the design should know

* Linux eBPF covers parts of ideas 1 and 2. One bytecode has an interpreter, JIT compilers and
  a verifier that tracks ranges and known bits and prints them per instruction.
  https://docs.kernel.org/bpf/verifier.html
* RecordFlux with SPARK covers idea 4 and parts of ideas 1 and 7 in the packet domain. Layouts
  carry range types, sizes and conditions, and the generated SPARK code carries contracts that
  the SPARK provers check.
  https://arxiv.org/abs/1910.02146
* PacketTypes covers parts of ideas 1, 6 and 7. A layout plus constraints is a type, a
  refinement adds constraints, and the compiler emits code that matches a packet against a
  type. The paper says the types also serve as packet filter specifications.
  https://sigcommconfs.hosting2.acm.org/sigcomm/2000/conf/paper/sigcomm2000-9-2.pdf
* DPF covers parts of ideas 6 and 7. It fuses equality tests on adjacent fields and tracks the
  alignment of the message pointer.
  https://conferences.sigcomm.org/sigcomm/1996/papers/engler.pdf
* Wuffs covers part of idea 1 and sits near idea 3. Ranges are declared and computed in one
  form, and bounds and overflow checks happen at compile time.
  https://github.com/google/wuffs/blob/main/doc/note/bounds-checking.md
* Sail covers parts of ideas 1 and 3. Integers are unbounded, ranges are types, and the C
  backend uses 64 bit integers where Z3 proves the bound.
  https://www.cl.cam.ac.uk/~pes20/sail/sail-popl2019.pdf
* The CMUCL Python compiler covers most of idea 3 for Lisp. It infers integer ranges and picks
  fixnum, word or bignum arithmetic from them.
  https://cmucl.org/docs/cmu-user/html/Word-Integers.html
* The RV64 calling convention keeps 32 bit values sign extended in 64 bit registers, unsigned
  ones too. A value in 0 to 2^31 - 1 has bit 31 clear, so its sign extended and zero extended
  forms are equal. A value that can reach 2^31 or more differs between the two forms.
  https://raw.githubusercontent.com/riscv/riscv-isa-manual/main/src/unpriv/rv64.adoc
* gcc 14.2.0 and clang 20.1.8 fuse two equality rules on one byte and do not fuse an equality
  rule with a range rule. Neither merges four masked field adds into one word add.
