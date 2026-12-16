# Prior work on a description language at the program boundary

This note records a search for published or shipped work on five claims, A to E, and on one
question about a single system that covers A, B and C. I ran the search on 2026-12-16.

## How the search was done

* I used one web search tool and two page fetch tools.
* A work stands under "read" when a tool returned text from the URL listed and I read the claim
  in that text.
* Each entry carries a tag for how I read it.
* The tag (text) means I read the page or the paper text itself.
* The tag (excerpt) means the search tool returned passages of the page and I read those.
* The tag (abstract) means I read the abstract and nothing else.
* The tag (summary) means the fetch tool returned an answer about the page with short excerpts,
  and I read that answer.
* I converted three PDF papers to text with pdftotext and searched them. The three papers are
  Nail, Narcissus and EverParse.
* A work under "not confirmed" was not read. Each entry says what I believe about it.

## A. Parser output typed with the host's refinement types

### Works read for A

* Ramananandro and others published EverParse at USENIX Security 2019 (text).
  https://www.usenix.org/system/files/sec19-ramananandro_0.pdf
  https://project-everest.github.io/everparse/
  The QuackyDucky front end compiles a message format language in the style of an RFC to F*
  code. It writes one F* type per format, and the paper says the length bounds of each field
  are coded in that type as refinements. F* type checks the generated parsers and serializers
  against generated specifications. The authors put the generated code into miTLS, which is an
  F* program. They report that the generated types were more precise than the hand written
  ones and that many miTLS functions then had more conditions to prove. So the F* checker
  re-checks client code against the generated types. The host is F*. The paper says the code
  can be used from F* and from C. I found no statement that C client code receives the
  refinements. The formats are tag-length-value message formats. I found no rule that orders
  tests by cost.
* Swamy and others published EverParse 3D at PLDI 2022 (excerpt for the paper, text for the
  manual).
  https://dl.acm.org/doi/pdf/10.1145/3519939.3523708
  https://project-everest.github.io/everparse/3d.html
  https://project-everest.github.io/everparse/3d-lang.html
  3D is a format language shaped like C type definitions with dependent refinement types. A
  field can carry a rule over earlier fields, such as `fst <= snd`, and a type can take value
  parameters. The tool compiles the description to an F* type description and emits C
  validators. The paper states proofs of memory safety, arithmetic safety, functional
  correctness and freedom from double fetches. The manual lists the output files: F* files
  and C files. The C entry point in the manual takes a byte pointer and a length and returns
  a boolean. Actions can pass values read from the data to the caller. The C types carry no
  refinement. The manual pages I read describe validation and say nothing about a writer.
* Cai and others published Vest at the 34th USENIX Security Symposium in 2025 (excerpt).
  https://www.usenix.org/system/files/usenixsecurity25-cai-yi.pdf
  The user writes a format in VestDSL. The compiler writes a Rust module that holds data
  types, specifications in Verus, proofs, and a parser and a serializer. Verus verifies the
  module. A range rule on an integer or a constant byte array maps to a combinator named
  `Refined`, which tests a predicate after parsing and before serializing. The paper says a
  refined format has the same Rust type as its base format. So the Rust value type holds no
  range. The predicate sits in the Verus specification, and a verified client project can
  use it. The paper says the module also works in unverified Rust projects.
* Reiher, Senier, Castrillon and Strufe described RecordFlux in 2019, and AdaCore ships it
  (text for the abstract and the user guide, excerpt for later paper sections, summary for
  the language reference, excerpt for an older README kept in a fork).
  https://arxiv.org/abs/1910.02146
  https://ps.tm.kit.edu/downloads/publications/reiher19recordflux.pdf
  https://docs.adacore.com/live/wave/recordflux/html/recordflux_ug/10-introduction.html
  https://docs.adacore.com/live/wave/recordflux/html/recordflux_ug/20-overview.html
  https://docs.adacore.com/live/wave/recordflux/html/recordflux_lr/language_reference.html
  https://github.com/kug1977/RecordFlux
  The message language has range integers with a bit size, such as a 16 bit type that holds
  46 to 65535. It has conditions that relate fields, field sizes and positions that depend on
  earlier fields, a byte order aspect, and a checksum aspect whose computation is supplied by
  code outside the specification. The tool writes SPARK source. The user guide says the
  SPARK tools verify the generated code together with the hand written code around it. The
  older README says each scalar type becomes a similar Ada type, such as a modular type of
  14 bits, and that generated contracts force a field to be validated before it is read. So
  SPARK range types and contracts carry the facts into user code, and the SPARK prover
  checks both. The prover is a tool beside the GNAT compiler. I found no statement that a
  proof removes a run-time check in user code. I found no rule that orders tests by cost.
* Brady described a packet language inside Idris at PLPV in 2011 (excerpt).
  https://www.type-driven.org.uk/edwinb/papers/plpv11.pdf
  The language is embedded in Idris and describes formats at the bit level with constraints.
  A function named `mkTy` turns a description into an Idris type. For the paper's string
  example the decoded value is a nest of dependent pairs that holds the length with a bounds
  proof, a proof that the length is above zero, and the string. The functions `marshal` and
  `unmarshal` take the same description. The description is an Idris value, so there is no
  separate language and no generated source. The bit access functions are C code that Idris
  trusts.
* Van Geest and Swierstra published "Generic packet descriptions" at TyDe in 2017 (abstract).
  https://doi.org/10.1145/3122975.3122979
  The abstract describes data types for binary formats embedded in a dependently typed
  language. A parser and a pretty printer come from one description and are correct by
  construction. The case study is an IPv4 parser.
* Delaware and others published Narcissus in 2019 (text).
  https://arxiv.org/abs/1803.04870
  The user writes a Coq record, a format and an invariant. Coq tactics derive an encoder and
  a decoder with proofs that each inverts the other. The authors extract the code to OCaml
  and run it in MirageOS. The decoder returns a plain record. The correctness statement is a
  Coq theorem beside the code. OCaml has no refinement types for client code to use.
* Bangert and Zeldovich published Nail at OSDI 2014 (text).
  https://files.usenix.org/s3fs-public/cdn/osdi14-paper-bangert.pdf
  One grammar defines the format and the C data model. The grammar can bound an integer, as
  in a label length of 1 to 64. The prototype emits C. I found no range in the C types.
* Fisher and Gruber published PADS at PLDI 2005 (excerpt).
  https://pads.cs.tufts.edu/papers/pldi.pdf
  A PADS type can carry a predicate, a predicate can relate two fields of a struct, and a
  type can take value parameters. The compiler writes a C library with parse and print
  functions. A parse descriptor reports the errors found. The predicates run at parse time.
* McCann and Chandra published PacketTypes at SIGCOMM 2000 (excerpt).
  https://conferences.sigcomm.org/sigcomm/2000/conf/paper/sigcomm2000-9-2.pdf
  A packet type is a field layout plus constraints on the fields. The IP example fixes the
  version field to 4 and sets the byte count of the options to the header length times 4
  minus 20. The compiler writes code that matches a packet against a type.
* Mondet, Alberdi and Plagemann published a packet parser generator in 2011 (excerpt).
  https://doi.org/10.1007/978-3-642-21424-0_14
  The generator emits C or OCaml. The user adds run-time checks on fields, and the formal
  proof of the parsing code depends on them. The IP example needs a check that the header
  length lies between 5 and 15.
* The ocaml-wire project describes a format once as an OCaml value (summary).
  https://github.com/parsimoni-labs/ocaml-wire
  The value runs as a codec in OCaml. The tool also writes a Rust module and an EverParse 3D
  file, from which EverParse writes a C validator proved in F*. A field can carry a
  constraint, and a size can come from an earlier field.
* Kaitai Struct compiles a format file to parser source in many languages, among them C++,
  Java, Python and Rust (summary).
  https://kaitai.io/
  The home page names no proof and no typed range.
* Daedalus from Galois is a data description language for parsers with data dependencies
  (text of the README).
  https://github.com/GaloisInc/daedalus
  It has an interpreter and a compiler to C++. The README names no typed range and no proof.
* Parsley from SRI has an interpreter for its data definition language (text of the README).
  https://github.com/SRI-CSL/parsley-lang
  I read the README and no other page.
* Wuffs from Google is a memory-safe language for file format codecs (text of the README).
  https://github.com/google/wuffs
  Its compiler proves at compile time that no index, no arithmetic and no pointer use goes
  out of bounds, and it transpiles to C. The programmer writes the codec by hand and adds the
  facts the proof needs. I found no format description that generates the codec.
* Spicy from the Zeek project turns attributed grammars into C++ parsers (text of the docs
  index).
  https://docs.zeek.org/projects/spicy/en/latest/
* The Rust crates zerocopy, binrw and deku derive readers and writers from annotations on
  host structs (summary).
  https://docs.rs/zerocopy/latest/zerocopy/
  https://docs.rs/binrw/latest/binrw/
  https://docs.rs/deku/latest/deku/
  zerocopy checks size and alignment at compile time and checks validity of contents at run
  time. binrw and deku test asserts and counts at run time.
* The P4-16 specification defines header types with bit widths and a parser that is a state
  machine (excerpt).
  https://p4.org/wp-content/uploads/sites/53/2024/10/P4-16-spec-v1.2.5.html
  The parser fills a header with `extract` and tests conditions with `verify`. A header holds
  a validity bit. The passages I read give header fields a width and no value range.

### Works not confirmed for A

* I did not fetch a page on Cryptol with SAW. I believe SAW proves hand written C, Java or
  LLVM code against a Cryptol specification and that no format description generates the
  parser.
* I did not fetch a page on LiquidHaskell, Flux or Dafny. One search asked for a format
  description tool that emits a refinement typed parser for any of the three. It returned
  Vest, EverParse and the TyDe paper and no tool for those three hosts.
* I did not read the Parsley papers or the Daedalus user guide.

### Verdict for A

Exists. EverParse with QuackyDucky does it for F*. The Idris packet language does it inside
Idris. RecordFlux does it for SPARK with range types and contracts that the SPARK prover checks
in generated code and user code together.

The works read for A leave these points of the idea without a match.

* No work read states that it orders the tests on untrusted bits by cost.
* No work read states that the host compiler deletes later checks in user code because of the
  types the parser returns.
* No work read gives a field a unit of N bits as part of the description.
* In EverParse the refinements stay in F*. In RecordFlux the proof runs in the SPARK prover.
  In Vest the Rust value type holds no range.

## B. One description for parsing and building

### Works read for B

* I read the Nail paper as text and an earlier workshop paper on Nail as an excerpt.
  https://files.usenix.org/s3fs-public/cdn/osdi14-paper-bangert.pdf
  https://www.ieee-security.org/TC/SPW2014/papers/5103a158.PDF
  One grammar drives a parser and a generator. Length, offset and checksum fields are
  dependent fields. The C data model leaves them out. On output the generator reserves space
  for a dependent field and writes its value once the field goes out of scope. The `n_of`
  combinator writes the element count to its dependent field. The size transform writes the
  size of a fragment to its dependent field. Constants, such as padding, stay out of the data
  model and the generator writes them. A checksum is a transformation, which is a pair of
  functions that the programmer writes and that must invert each other. Nail supplies
  some transformations.
* I read the Narcissus paper as text.
  https://arxiv.org/abs/1803.04870
  A format can write the length of a list in 8 bits, then a constant, then the list. The
  derived encoder computes the length from the data and writes the constant. The derived
  decoder reads the length and uses it to decode the list. An invariant must bound the list
  length so the round trip holds. A checksum combinator for IP headers computes the checksum
  from the encoded parts. The format author writes the function from the data to the length
  field.
* The DFDL 1.0 specification from the Open Grid Forum is dated February 2021 (excerpt).
  https://daffodil.apache.org/docs/dfdl/
  One schema drives parsing and unparsing. For a prefixed length the processor computes the
  prefix value on unparse. For a length given by an expression the specification says the
  processor cannot tell how the length is stored. The schema author then gives the length
  element an `outputValueCalc` expression that measures the later element with `valueLength`
  or `contentLength`. An assert is used when parsing.
* Scapy is a Python packet library (summary).
  https://scapy.readthedocs.io/en/latest/build_dissect.html
  One field list dissects and builds. A length field left at None takes its value from the
  field it measures, and an `adjust` function written by the layer author converts it. A
  `post_build` method fills lengths and checksums. The page names no static check.
* construct is a Python library for binary formats (summary).
  https://construct.readthedocs.io/en/latest/misc.html
  One `Struct` parses and builds. `Const` builds its fixed value with no input. `Rebuild`
  computes a field on build from an expression the author writes, such as the length of a
  list. `Check` raises an error at run time.
* binrw and deku are two of the Rust crates named under A (summary).
  https://docs.rs/binrw/latest/binrw/
  https://docs.rs/deku/latest/deku/
  binrw has a `magic` directive for constants and a `try_calc` directive that computes a
  field on write from an expression the author writes. deku has an `update` attribute. The
  deku page says the field changes when the caller runs `update()`.
* Kaitai Struct has a serialization guide (text and summary).
  https://doc.kaitai.io/serialization.html
  Serialization exists for Java and Python. The guide says Kaitai does not set fixed contents
  by itself and that the application often computes sizes by hand. A `_check` method asserts
  that the values agree.
* RecordFlux appears under A with its URLs (excerpt and summary).
  The tool generates a parser and a message generator from one specification. The older
  README builds a message by calling `Set_Tag`, then `Set_Length` with the value 4, then
  `Set_Value` with four bytes. The language reference says message fields must be set in
  order. So the caller supplies the length.
* EverParse and Vest appear under A with their URLs.
  Both generate a parser and a serializer and prove that parsing inverts serializing.
* The Idris packet language appears under A with its URL.
  `marshal` and `unmarshal` share one description. The caller supplies every value together
  with its proofs.
* Erlang has a bit syntax (summary).
  https://www.erlang.org/doc/system/bit_syntax.html
  The same syntax constructs a binary and matches one. A segment size can use a variable
  bound earlier in the same pattern. The page names no computed length on construction.
* PDL from Google is a packet description language (excerpt of the README, summary of the
  reference).
  https://github.com/google/pdl
  https://github.com/google/pdl/blob/main/doc/reference.md
  The language has `_size_`, `_count_`, `_fixed_` and `_reserved_` fields. The tool generates
  a parser and a serializer for Rust, C++, Python and Java. The reference page does not say
  who fills a size field on output.
* PADS appears under A with its URL.
  The generated C library reads data and writes it back in its original form.
* P4-16 appears under A with its URL.
  The specification says P4 has no separate language for building packets. The programmer
  writes a control block that calls `emit` on each header.
* Bohannon and others published Boomerang at POPL 2008 (abstract).
  https://dl.acm.org/doi/abs/10.1145/1328897.1328487
  A lens is a program that runs in two directions over strings. The abstract names no binary
  length field.
* Rendel and Ostermann published "Invertible syntax descriptions" at the Haskell symposium in
  2010 (abstract).
  https://www.informatik.uni-marburg.de/~rendel/unparse/rendel10invertible.pdf
  One program serves as parser and pretty printer. The abstract names no binary length
  field.

### Works not confirmed for B

* I did not read the code that PDL generates. I believe its serializers fill size and count
  fields.
* I did not read the Scapy or construct source code.

### Verdict for B

Exists. Nail runs one grammar both ways, hides length fields from the program, writes them
on output and writes constant fields. Narcissus and construct also fill lengths and constants
on output. DFDL and Scapy fill lengths on output.

One point of the idea has no match in the works read. In Nail and in DFDL prefixed lengths,
the length equals a count or a byte size. In Narcissus, DFDL `outputValueCalc`, Scapy,
construct and binrw, the description author writes the expression that computes the length on
output. One search asked for a tool that takes only the parse side rule, such as a size of
ihl times 4 minus 20, and solves it for the length field. It returned Narcissus, Vest and
Nail.

## C. Register descriptions with access rules

### Works read for C

* svd2rust is a Rust code generator for register descriptions (summary of the docs page,
  excerpt of two source files).
  https://docs.rs/svd2rust/latest/svd2rust/
  https://github.com/rust-embedded/svd2rust/blob/master/src/generate/register.rs
  https://github.com/rust-embedded/svd2rust/blob/master/src/generate/generic.rs
  The input is a CMSIS-SVD file, an XML register description. The output is a Rust crate. A
  read-only register has a `read` method and no other. A write-only register has `write`. A
  read-write register has `read`, `modify` and `write`. The generator source makes a write
  proxy for a field when its access allows writing. A one bit field marked one-to-clear gets
  the writer type `BitWriter1C`, whose named method is `clear_bit_by_one`. The `set_bit` and
  `clear_bit` methods belong to the plain bit writer. Every bit writer type also has a `bit`
  method that takes a boolean. The `bits` writer is unsafe unless the SVD file rules out
  reserved bit patterns. A call to a method that a type lacks fails to compile in Rust.
* tock-registers is a Rust crate from the Tock project (excerpt of the README and of a Tock
  blog post dated 2018-05-07).
  https://docs.rs/crate/tock-registers/latest/source/README.md
  https://tockos.org/blog/2018/mmio-registers
  Rust macros declare a register block and its bit fields. Each register has one of the types
  `ReadOnly`, `WriteOnly`, `ReadWrite` or `Aliased`, and each type has its own methods. A
  field belongs to a named group, and the README states that reading a field of one group
  through a register of another group does not compile. The description is a Rust macro
  call. I found no rule for write-1-to-clear or for reserved bits.
* Mérillon and others published Devil at OSDI 2000 (text for sections 1 and 2, summary for
  section 3).
  https://www.usenix.org/legacy/events/osdi2000/full_papers/merillon/merillon_html/
  A Devil description has ports, registers and device variables. A register can be read
  only or write only. A register mask marks bits that matter, bits with a fixed value on
  write, and bits that never matter. A variable has a type, such as a boolean, an
  enumeration or a range of integers. A register can have a pre-action that sets an index
  variable before the access. The compiler checks the description for consistency and writes
  C stubs as macros or inline functions. The stubs apply the masks. The paper says a check on
  a written value runs at compile time when the value is constant and runs in a debug mode at
  run time otherwise.
* Sun, Yuan, Kallahalla and Islam published HAIL at EMSOFT 2005 (excerpt).
  http://junsun.net/publications/SuWaKaIs05.pdf
  A HAIL description has a register map, invariants, an address space and a device instance.
  The compiler checks it and writes C get and set functions for each register and bit field.
  Optional debug code tests fixed read values, allowed write values and the invariants at run
  time.
* em-SPADE appeared at LCTES 2014 (excerpt).
  https://www.cs.purdue.edu/homes/lintan/publications/emSPADE-lctes14.pdf
  A rule extractor reads processor specification documents and writes rules for read-only
  bits, write-only bits and reserved bits as XML. An LLVM pass tests each store to a register
  against the rules at compile time. A write of one to a reserved bit is an error. A write
  to a read-only bit is a warning. The tool checks hand written code and generates no
  accessor.
* SystemRDL is a register description language, and PeakRDL is a tool set for it (excerpt).
  https://systemrdl-compiler.readthedocs.io/en/stable/property_reference.html
  https://github.com/SystemRDL/PeakRDL
  https://peakrdl-cheader.readthedocs.io/en/latest/output.html
  A field has a software access property, read side effects, and write side effects such as
  write one to clear and write one to set. PeakRDL generates SystemVerilog register blocks,
  a C header, HTML documents and a UVM model. The C header page lists packed structs, bit
  field structs and mask macros. I found no enforcement of access in that page.
* RSF is a register specification format from Oxide Computer (excerpt of the README).
  https://github.com/oxidecomputer/rsf
  A register has fields, and each field has a mode: read only, write only, read and write,
  or reserved. The project has a Rust generator for a register programming interface. The
  README passage I read does not say how the generated code treats each mode.
* Chen and others published Dargent in the Proceedings of the ACM on Programming Languages in
  January 2023 (excerpt).
  https://doi.org/10.1145/3571240
  Dargent is a layout description language for the Cogent language. The compiler writes C
  getters and setters for the stated layout and Isabelle/HOL proofs that they are correct.
  The paper names device register formats as one use. The excerpt names no access rule.
* Diatchki, Jones and Leslie published the bitdata work at ICFP 2005, and Diatchki and Jones
  published "Strongly typed memory areas" at the Haskell symposium in 2006 (abstract).
  https://doi.org/10.1145/1086365.1086387
  https://doi.org/10.1145/1159842.1159851
  Both extend a functional language with bit level types and memory areas. The abstracts name
  device drivers and hardware interfaces as uses.
* Ivory from Galois is a language embedded in Haskell that compiles to C (summary of the
  README).
  https://github.com/GaloisInc/ivory
  The README lists `ivory-hw`, a library for hardware drivers, and `ivory-bitdata`, a library
  for bit precise operations.
* Conway and Edwards published NDL at LCTES 2004 (excerpt).
  https://cs.columbia.edu/~sedwards/papers/conway2004ndl.pdf
  An NDL driver holds register definitions, access protocols and device functions. The
  compiler writes C. A state predicate runs before a register access when one is needed.
* Ryzhyk and others published Termite at SOSP 2009 (excerpt).
  https://www.sigops.org/s/conferences/sosp/2009/papers/ryzhyk-sosp09.pdf
  Termite takes a device specification with registers and behaviour, a device class
  specification and an OS interface specification. It synthesises a whole driver in C.
* hw-model-schema is a Rust crate (excerpt).
  https://docs.rs/hw-model-schema/latest/hw_model_schema/
  One set of macros declares fixed byte records and register maps. A register declaration
  carries access, reset value and a writable mask. Access through a register window tests
  bounds, width, permissions and writable bits and returns an error value. The macros reject
  malformed declarations at compile time.

### Works not confirmed for C

* The site ivorylang.org did not resolve. I did not read the Tower pages or the `ivory-hw`
  sources. I believe `ivory-hw` gives typed register and bit field access.
* The docs page of the Rust crate device-driver names register, command and buffer
  operations and generated code. It does not state how access modes are enforced. I believe
  its description language marks a register read only or write only.
* I did not read how svd2rust treats reserved bits.

### Verdict for C

Exists. svd2rust generates Rust accessors from an SVD description, and the Rust compiler
refuses a write to a read-only register and a read of a write-only register. A one-to-clear
bit gets its own writer method. tock-registers refuses the same two accesses from Rust macros.

The works read for C leave these points.

* A compile-time refusal of a nonzero write to a reserved field appears in em-SPADE as a
  check on hand written code. Devil fixes such bits inside its stubs.
* A register description that shares its language with wire layouts appears in
  hw-model-schema, where access is tested at run time, and in Dargent, which has no access
  rules.

## D. Behaviour over time beside the layout

### Works read for D

* Fähndrich and others described Singularity channel contracts at EuroSys 2006 (excerpt).
  https://www.microsoft.com/en-us/research/wp-content/uploads/2006/04/singsharp.pdf
  A contract declares messages with typed arguments and a finite state machine of legal
  message sequences. The paper's example is a contract for a network device driver. A
  verifier tracks the protocol state of each endpoint at compile time and tests each send
  against it. A contract holds no byte layout. The excerpt holds no time bound.
* DeLine and Fähndrich published Vault at PLDI 2001 (abstract and excerpt).
  https://people.eecs.berkeley.edu/~necula/Papers/vault01.pdf
  The programmer describes a protocol on a resource, such as the order of operations, and
  the type checker enforces it at compile time. The authors applied it to the interface
  between the Windows 2000 kernel and its drivers.
* Aldrich and others published typestate-oriented programming and the Plaid language in 2009
  (excerpt).
  https://www.cs.cmu.edu/~aldrich/papers/onward2009-state.pdf
  An object has states, each state has its own methods, and a flow-sensitive type system
  tracks the state.
* The Embedded Rust Book has a chapter on typestate (summary).
  https://docs.rust-embedded.org/book/static-guarantees/typestate-programming.html
  The state of a value is part of its type, and a transition consumes the value. The
  programmer writes the pattern by hand.
* Hu and Yoshida published endpoint API generation for Scribble at FASE (excerpt).
  https://link.springer.com/chapter/10.1007/978-3-662-49665-7_24
  A global protocol is projected to a state machine for one role. The tool generates a Java
  API with one channel type per state, so the Java type checker allows the I/O actions of
  that state alone. A run-time check enforces that each channel value is used once.
* Bocchi, Yang and Yoshida published timed multiparty session types at CONCUR (abstract).
  http://mrg.doc.ic.ac.uk/publications/timed-multiparty-session-types/CONCUR14.pdf
  Global and local types carry constraints on clocks. A static proof system ensures that a
  process respects the stated timing. The work is a calculus and a theory.
* RecordFlux has state machines (summary of the language reference, text of the user guide).
  https://docs.adacore.com/live/wave/recordflux/html/recordflux_lr/language_reference.html
  The same language that holds the message layouts holds finite state machines with states,
  actions, transitions, readable and writable channels, and external functions. The user
  guide speaks of generated state machine code. I found no check of hand written code
  against a state machine and no construct for time.
* wirespec is a protocol description language (summary of the home page).
  https://docs.wirespec.org/
  The home page says one language holds wire formats, state machines and codecs. The tool
  generates C and Rust parsers and model checks the state machines with TLA+. The page does
  not say whether user code is checked against a state machine. I read the home page and no
  other page.
* Devil appears under C with its URL.
  A pre-action orders accesses inside the description, and the generated stubs perform them.
* HAIL appears under C with its URL.
  Sequential invariants are checked at run time. Each register access is fed as an event to
  a finite state machine per invariant.
* Termite appears under C with its URL.
  The device specification describes how the device reacts to register reads and writes in
  each state. The tool synthesises the driver, so no hand written driver is checked.
* Ball, Cook, Levin and Rajamani described SLAM and Static Driver Verifier in a report dated
  January 28, 2004 (excerpt).
  https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/tr-2004-08.pdf
  https://www.microsoft.com/en-us/research/project/slam/
  The tool checks the C source of a Windows driver at compile time against usage rules of
  the kernel interface. The rules are written in a language named SLIC. The rules describe
  the kernel interface.
* McMillan and Zuck published a formal specification of QUIC at SIGCOMM 2019 (excerpt).
  http://mcmil.net/pubs/SIGCOMM19.pdf
  The wire protocol is specified in Ivy as a machine that monitors protocol events. The
  specification generates randomized testers that play one role against an implementation.
  The implementation is tested.
* P is a language for modelling distributed systems (summary of the home page).
  https://p-org.github.io/P/
  A system is a set of communicating state machines with safety and liveness
  specifications. A checker explores message orderings. The page names no byte layout.
* Lingua Franca is a coordination language (excerpt).
  https://www.lf-lang.org/docs/
  A program composes reactors. A reaction is code in a target language such as C or Rust.
  Events carry tags in logical time, timers are part of the language, and the language can
  specify timed behaviour. The compiler generates a program in the target language.
* Berry and Gonthier described Esterel in 1992 (abstract).
  https://doi.org/10.1016/0167-6423(92)90005-v
  Esterel is a synchronous language for reactive systems, with communication protocols named
  as one use. A statement can wait an exact time. The compilers translate a program to a
  sequential automaton.

### Works not confirmed for D

* I did not read the first typestate paper by Strom and Yemini.
* I did not read the SLIC language document.
* I did not read the wirespec language pages.

### Verdict for D

Parts exist, the whole was not found.

* RecordFlux, wirespec, Devil, HAIL, Termite and the Ivy model of QUIC put layout and
  behaviour in one description.
* Singularity channel contracts, Vault, Plaid and the Scribble endpoint API check hand
  written code against a protocol at compile time.
* Timed session types, Esterel and Lingua Franca state bounds on time.
* HAIL checks access order at run time. Ivy checks by testing. Termite and RecordFlux
  generate the code.
* I found no work that holds a bit layout, an order of accesses or messages and a bound on
  steps or time in one description and checks hand written code against all three at compile
  time.

## E. A listing of value, inferred fact and emitted code per step

### Works read for E

* The Linux kernel documents the eBPF verifier log (summary and excerpt of the kernel
  documents, excerpt of a blog post by Shai Asher dated 2022-07-17).
  https://docs.kernel.org/bpf/verifier.html
  https://docs.kernel.org/next/bpf/verifier.html
  https://slow-is-smooth.io/blog/the-verifier-said-no/
  The verifier tracks, for each register, signed and unsigned ranges and the bits it knows,
  printed as `var_off`. A log line holds one instruction and the registers it reads or
  changes, with their ranges and known bits. The blog post says that at log level 2 the
  verifier prints the state after every instruction on every path. When the program carries
  BTF line information, the log places C source lines among the instructions. The facts are
  static. The log holds no value from a run.
* Holter, Hennoste, Lam, Saan and Vojdani published "Abstract Debuggers" at Onward! 2024
  (excerpt).
  https://dl.acm.org/doi/10.1145/3689492.3690053
  The user steps through a program in a debugger interface and reads abstract states
  computed by the Goblint analyzer, such as intervals for local variables. The tool runs in
  Visual Studio Code through the Debug Adapter Protocol. The paper says the debugger shows
  abstractions of values where a classic debugger shows concrete values. It lists no
  emitted code.
* Mopsa has an interactive engine (excerpt of the manual and of a paper by Monat, Ouadjaout
  and Miné).
  https://mopsa.gitlab.io/mopsa-analyzer/user-manual/interactive/overview.html
  https://rmonat.fr/data/pubs/2024/2024-11-05_maintenance-revised.pdf
  The engine is a shell in the manner of gdb. The user steps the analysis by statement or
  into the interpretation of one statement, sets breakpoints and prints the abstract value
  of chosen variables.
* Frama-C has an abstract debugger for its Eva analysis (excerpt of a blog post dated
  2026-02-02, abstract of a paper by Massart, Alberti, Bühler and Prévosto).
  https://www.frama-c.com/2026/02/02/Eva-abstract-debugger.html
  https://hal.science/cea-05673292v1
  https://frama-c.com/fc-plugins/eva.html
  The user steps the analysis while it runs and reads variable domains in Visual Studio
  Code. The Eva page says the Frama-C interface displays the inferred set of values of each
  variable at each program point.
* David Malcolm committed a change to the GCC analyzer dated 2026-05-06 (excerpt).
  https://github.com/gcc-mirror/gcc/commit/4d4ccbd5a52e4c9963318a7d7966bed08be9b806
  The analyzer's dump of a symbolic value prints its value range, and the example prints a
  mask and value pair for known bits. The dump is a tree of symbolic values.
* Wuffs appears under A with its URL (text of the README).
  A failed compile-time check prints the expression, the bounds computed for it, the bounds
  required and the list of facts known at that line.
* LLVM documents its remarks (summary).
  https://llvm.org/docs/Remarks.html
  A remark records the pass, a name, a source location, the function and arguments. The
  opt-viewer tools render remarks as HTML. The documented fields hold no value range and no
  known bits.
* Compiler Explorer is a website for exploring compiler output (summary of the README).
  https://github.com/compiler-explorer/compiler-explorer
  The README says the site compiles code as the user edits it. The README names no run-time
  value and no inferred range.

### Works not confirmed for E

* I did not read a page on the Compiler Explorer views. I believe it colours source lines
  and the matching assembly lines, and that it has a view for optimization remarks and a
  view for the LLVM pass pipeline.
* I did not fetch the LLVM pages on printing lazy value info or known bits.

### Verdict for E

Parts exist, the whole was not found.

* The eBPF verifier log puts a range and known bits beside each instruction and can place
  the source line among them.
* The abstract debuggers for Goblint, Mopsa and Frama-C give inferred values per step.
* Compiler Explorer and LLVM remarks tie source lines to compiler output.
* I found no listing that puts a concrete value, an inferred range with known bits and the
  emitted host code line in one row per step.

## One system for A, B and C

I found no single system that does A, B and C from one description for one host language.

RecordFlux is the nearest. Its description language sits beside SPARK, it writes SPARK
source, and the SPARK prover checks the generated code and the user code together. It covers
field rules, rules that relate fields, sizes that depend on earlier fields, checksums computed
by outside code, a parser, a message generator and protocol state machines.

RecordFlux lacks these parts.

* It has no register description and no access rules.
* Its generated message builder takes the length value from the caller.
* I found no statement that it orders tests by cost.
* I found no statement that a proof removes later checks from compiled user code.
* It has no construct for time and no bound on steps.
* It has no listing per step.

Other systems come near on other sides.

* EverParse covers A and B for F* and has no register description.
* The Idris packet language covers A and B inside Idris and has no register description.
* hw-model-schema describes byte records and register maps in one set of Rust macros. Its
  records have fixed layouts, it tests register access at run time, and its page names no
  static proof of value ranges.
* Dargent describes layouts for Cogent data, with device registers as one use. It generates
  proved accessors. It has no rules on untrusted input and no access rules.
* svd2rust and Devil cover C and describe registers alone.

## Sources that could not be fetched

* The site ivorylang.org did not resolve.
* The ACM page for Termite returned an access error. I read the copy at sigops.org.
* Two README paths in the tock repository returned 404. I read the README copy at docs.rs.
* The fetch tool could not decode the EverParse, Nail and Narcissus PDF files. I read them
  after converting the saved files to text.
* The fetch tool returned the contents page alone for the RecordFlux user guide index. I
  read the introduction and overview pages.
* Two arXiv numbers I tried for Dargent and for the abstract debugger paper belong to other
  papers. I read both works through their DOI pages.
* The docs page of the Rust crate device-driver returned text that does not cover access
  modes.

## Searches run

* For A, one search asked for a format description that emits a parser with refinement types
  for LiquidHaskell, Flux, F*, Dafny or Verus. A second search asked for a verified binary
  parser in Dafny, Liquid Haskell or Flux generated from a format specification. A third
  search asked for a parser generator that orders validity tests by cost, or that hands
  proven field ranges to the host compiler so later checks in client code go away.
* For B, one search asked for a serializer that derives a length field by inverting the size
  expression of a format description. Other searches asked for the DFDL `outputValueCalc`
  property and for the SPARK code that RecordFlux generates to build a message.
* For C, searches asked for the HAIL and NDL abstracts, the SystemRDL access properties with
  the PeakRDL C header, em-SPADE, the tock-registers register types with their compile
  errors, and svd2rust with one-to-clear fields.
* For D, searches asked for the abstracts of Termite, Singularity channel contracts, Vault,
  Plaid, Scribble endpoint API generation, timed session types, SLAM, the Ivy model of QUIC,
  Lingua Franca and Esterel.
* For E, searches asked for the eBPF verifier log with source lines, for abstract debuggers
  and the Mopsa interactive engine, and for a view that puts a concrete value beside an
  inferred interval and the generated code per instruction.
* For the question on one system, a search asked for one specification language for packet
  formats and memory-mapped registers that generates a parser, a serializer and register
  accessors.
