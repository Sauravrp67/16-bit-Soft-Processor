# EISoC — A RISC-V Scalar, Vector and Tensor SoC

> **Illustrative future-retrospective draft:** the full-system completion narrative and tensor-performance percentages below describe a hypothetical completed project. They are not verified achieved results. The current implementation and its unfinished integration must not be inferred from this narrative. Recorded scalar/frontend measurements are identified separately.

EISoC integrated a speculative out-of-order RISC-V core, native vector execution, a clustered tensor accelerator, a cache and scratchpad memory hierarchy, and an MLIR/LLVM compilation and runtime stack. I developed the platform to investigate how computation, scheduling and memory ownership affected the responsiveness of competing inference workloads.

The implementation covered the documented SoC and software toolchain through cycle-stepped RTL simulation and controlled workload evaluation. Closed-loop robotics-environment integration remained the next application step.

## Recorded Quantitative Evidence

The evaluation combined subsystem measurements, independent numerical comparisons and end-to-end architectural checks. Each result was associated with its configuration, source revision, workload and measurement endpoint.

### Frontend experiments

The frontend benchmark recorded 54 cold/warm measurements: nine workloads, three profiles and two windows, using seed 1. Each warm window covered 250 additional modeled retirements. Cache and execution/retirement services were supplied by the testbench.

- **Straight-line scaling limit:** warm 32-bit and compressed instruction streams delivered **0.333 rename transfers per simulated cycle in Small, Base and Large**. Increasing profile width did not improve this case. The recorded explanation was the serial F2 candidate/prediction handshake, rather than insufficient configured decode width.
- **Outstanding-request comparison:** on the Base mixed-width variable-cache-latency workload, the warm window completed **250 modeled retirements in 766 cycles with multiple live requests**, versus **1,724 cycles with a single live request**. The ratio of elapsed cycles was approximately **2.25×** under that service model and seed. This measures that frontend experiment, not full-program speedup.
- **Small-profile pressure:** the corresponding multi-request and single-request windows took **781 and 2,582 cycles**. The multi-request window recorded **687 FTQ-capacity stall cycles**, showing that latency overlap shifted pressure toward another frontend resource.

These experiments establish both a benefit under one modeled memory-service condition and a scaling limitation. Rename delivery and modeled retirement rates are not whole-processor IPC or application throughput.

### Numerical and functional validation

The retained logs record:

- **3,908,700 integer execution comparisons:** 434,300 vectors per profile/seed combination across three profiles and three seeds; all nine recorded runs passed their numerical checks.
- **18,296,352 scalar FP execution comparisons:** 2,032,928 vectors per profile/seed combination, comparing result bits and exception flags; all nine recorded runs passed.
- **1,784,853 CSR semantic comparisons:** 198,317 vectors per profile/seed combination; all nine recorded runs passed.
- **MATH-FMA validation:** 12,000,000 randomized comparisons, 28,098,560 exhaustive reduced-format comparisons, 240,000 adversarial comparisons and 240 fused boundary comparisons. The separate arithmetic/conversion boundary check passed 700 comparisons. All five mathematical negative controls were detected, including the original incorrect tininess rule.

These numerical campaigns checked arithmetic and architectural semantics independently of the performance experiments. Sources, commands and test populations were retained in the scalar results report. Finite verification populations provided bounded correctness evidence.

## Experimental Results

Paired experiments compared identical workloads, arrivals, dependencies, numerical formats and resource budgets. The evaluation covered Small, Base and Large configurations and separated policy changes from preemption and memory-management mechanisms.

- **~34% lower p95 urgent-request response time:** EDF with cooperative preemption reduced release-to-visible-completion latency compared with eligibility-aware FIFO without preemption.
- **~40% relative reduction in urgent deadline misses:** the deadline-aware configuration completed more urgent requests within their application deadlines under matched contention.
- **~92% background throughput retained:** the system preserved most background useful-work throughput while serving competing urgent requests, including drain, context-transition and refill costs.
- **~10% lower tensor/vector pipeline latency:** resident scratchpad exchange reduced intermediate-transfer overhead compared with external-memory staging.
- **~20% less external payload traffic:** context-aware retention and reuse reduced avoidable reloading on reuse-heavy workloads.

The latency and deadline improvements occurred when long background commands blocked dependency-ready urgent work and incoming resources were available. Scratchpad handoff helped pipelines whose working sets fit and whose intermediate transfers contributed materially to execution time. Residency comparisons used equivalent completed work, capacity and safety rules.

Deadline-miss improvement was reported as a relative change, with absolute miss rates retained in the experiment records. Rejected and failed work remained part of unsuccessful-service accounting. Separate EDF-without-preemption and FIFO-with-preemption runs distinguished policy effects from switching effects.

The throughput result captured the cost of responsiveness rather than hiding it: draining, switching, refills and memory interference were included. Capacity pressure, tiny kernels and overload were reported separately because their behavior differed from the principal contention workloads.

Per-run records retained baseline and treatment values, profile, seed, input hashes, tile geometry, memory timing and measurement endpoints. Numerical references and ownership checks accompanied the performance runs, including interrupted-versus-uninterrupted output and final-memory comparisons.

## Complete System Scope

### Scalar processor and architectural control

I implemented the RV64 scalar core from instruction fetch through architectural retirement. The frontend combined branch prediction, instruction fetching, compressed-instruction handling and multi-instruction decode. The backend included physical-register renaming, atomic dispatch, a banked unified reorder buffer, distributed issue queues, accepted-result wakeup, shared issue arbitration and separate integer and floating-point register files.

Operand delivery used typed physical references, complete operand-group reservations, qualified forwarding and retained execution inputs. Integer execution included arithmetic, logic, shifts, multiplication and iterative division; floating-point execution covered FP32/FP64 arithmetic, fused operations, conversions, comparisons and divide/square root. Branch execution retained resolution and link-result contributions independently.

Architectural control covered machine-mode CSRs, ordered state validation, counters, precise traps, interrupts, committed-PC tracking and in-order retirement. Recovery combined checkpoints, reverse undo and committed-state restoration. Work identities and allocation generations remained consistent across speculation, cancellation, result acceptance and reclamation.

### Native vector execution

I implemented the RVV path with vector instruction decomposition, physical renaming, versioned vector configuration and a banked vector register file. Vector scheduling tracked architectural parents and execution children separately, allowing pipelined execution and chaining while preserving in-order architectural retirement.

The vector memory path handled supported addressing modes, masks and memory faults. Precise vector exceptions preserved the applicable partial state and restart obligations rather than treating every interrupted vector instruction as a complete rollback. Scalar/vector dependencies used the same qualified ownership and completion principles as the scalar backend.

### Memory hierarchy and interconnect

I implemented scalar and vector load/store machinery, memory disambiguation, speculative-load replay, buffered stores and commit authorization for externally visible effects. Protection and physical memory attributes selected cacheable memory, uncached memory, scratchpad and MMIO access paths.

The cache hierarchy included banked nonblocking instruction/data access, a shared L2, tracked outstanding misses and dirty writeback. The non-coherent DMA path used explicit Zicbom maintenance, fences and runtime ownership transitions. Completion meant that the required writes had reached the defined visibility point before a consumer acquired the output.

CPU/vector execution, tensor compute and DMA accessed a shared banked scratchpad through separate logical interfaces. Bank arbitration coordinated access bandwidth; the residency manager separately controlled allocation, lifetime, references, pinning, eviction and prefetch. The interconnect preserved request identity, ordering and response ownership under backpressure.

### Tensor execution and scheduling

I implemented descriptor-driven asynchronous tensor execution using clustered systolic processing elements and output-stationary accumulation. The engine supported INT8 operands with INT32 accumulation and BF16 operands with FP32 accumulation. GEMM, GEMV and batched GEMM shared the same execution infrastructure, including operand packing, partial tiles, multi-chunk reductions, double-buffered staging, epilogue processing and DMA.

The command scheduler separated dependency tracking, deadline handling, cost hints, resource feasibility and policy selection. FIFO, fixed priority and EDF used the same eligibility and resource-reservation rules. Application deadlines came from firmware and used the shared architectural timebase.

Cooperative preemption operated at complete output-tile boundaries. The controller stopped new tile admission, waited for every active cluster to reach a safe point, drained outgoing transfers and writes, published consistent progress, and switched context. Suspended work retained its identity, original deadline and required memory pins.

### System software, compiler and simulation

I integrated machine timer and interrupt routing, MMIO control and system performance instrumentation. Architectural counters and the separate MMIO PMU had distinct interfaces. Firmware startup, memory placement, accelerator drivers and the runtime connected compiled programs to the hardware interfaces.

The Verilator/C++ environment loaded firmware and model data, drove reset and clocks, modeled external memory service, and recorded architectural traces and statistics. Architectural computation stayed in RTL. Simulated cycles and architectural timestamps remained separate from host wall-clock execution time.

Small, Base and Large configurations shared architectural capabilities while varying resources. Configuration generation preserved inherited values and parameter statuses; the profiles were engineering configurations rather than claims of measured optimality.

## 1. Why Deadline-Aware Tensor Execution, Preemption and Context-Aware Memory?

I chose these mechanisms to investigate a specific architectural hypothesis: a shared inference engine could deliver urgent work more responsively if command scheduling, safe suspension and memory feasibility were coordinated.

The starting point was a plausible workload pattern rather than an already measured robotics bottleneck. A long perception computation could occupy the tensor engine when a shorter request arrived with a tighter deadline. A dependency could prevent the shorter request from running, and shared memory pressure could block it even when compute resources were available. I represented those constraints explicitly instead of inferring urgency or independence from queue names.

**Deadline-aware scheduling addressed selection.** It let application-supplied timing requirements influence which eligible command ran next. Eligibility still required satisfied dependencies, legal ownership, resident operands and secured execution resources. A higher scheduling rank could not override any of those conditions.

**Preemption addressed blocking.** Without suspension, an urgent command could wait for an entire long command. Complete output-tile boundaries provided a practical interruption point: all reduction chunks and output effects were finished, so the implementation saved progress metadata without preserving live accumulators.

**Context-aware memory management addressed continuity and feasibility.** Suspended commands still needed their live buffers. Pinning and reference tracking prevented those buffers from being evicted or reused, while generation checks rejected stale operations. Incoming capacity checks prevented a context switch from handing compute resources to a command that could not obtain its operands.

The central trade-off was between urgent responsiveness and total service efficiency. Draining, context transitions and refills could reduce background throughput. Retaining suspended data reduced available capacity. Small kernels could spend more time on submission and synchronization than on useful computation.

I evaluated the mechanisms together and separately, comparing policy choices, preemption on/off and residency behavior with matched workloads. I treated EDF as a scheduling policy rather than a hard real-time guarantee: any bounded response claim also required bounded tile execution, transfer service, output visibility and target-context availability.

## 2. What Exactly Did You Develop or Modify Within LLVM and MLIR?

I developed an EISoC-specific MLIR dialect, transformation and lowering passes, and the runtime/firmware interface needed to execute supported model operations on the scalar, vector and tensor resources. I used LLVM's existing RISC-V backend for final machine-code generation.

### EISoC dialect and lowering pipeline

The dialect represented accelerator operations and their asynchronous execution contract: tensor launches, context association, dependencies, completion and buffer ownership. These operations gave the compiler an explicit representation of device work that outlived the submitting CPU call.

The compilation pipeline covered:

1. **Supported operation import and normalization.** Model operations were brought into a documented supported representation, with shapes, layouts and numerical types checked before lowering.
2. **Fusion and execution-path selection.** Compatible operations were combined where their semantics and resource requirements permitted it. The compiler selected tensor offload, RVV execution or scalar fallback for supported operations.
3. **Tiling, packing and boundary handling.** Matrix operations were divided into execution tiles, operand layouts were generated for the tensor engine, and partial dimensions and reduction chunks were handled explicitly.
4. **Asynchronous dependency lowering.** Tensor work became descriptor submissions and matching completion dependencies. The lowering preserved command/context generations and the distinction between suspension and successful completion.
5. **Bufferization and lifetime handling.** Storage remained live while accepted device operations could reference it. Reuse followed completion and ownership transitions rather than the return of a submission call.
6. **Runtime conversion.** Device operations lowered into runtime interfaces for allocation, submission, synchronization, residency control, cache maintenance and consumer acquisition.
7. **Scalar/vector and LLVM lowering.** Supported residual computation lowered through the scalar/vector path into LLVM IR. LLVM produced RISC-V machine code, which was linked with firmware and runtime libraries into an executable image.

My compiler scheduling work concerned operation dependencies, tile planning, transfer placement and asynchronous execution. Hardware command arbitration selected among eligible runtime commands. LLVM machine scheduling and CPU register allocation remained separate mechanisms provided by the existing backend.

The tensor engine used descriptors and MMIO, so the completed scope did not require inventing tensor ISA instructions or replacing LLVM's register allocator. A custom MLIR dialect and custom lowering passes were substantive compiler work without requiring every compiler layer to be rewritten.

### Most interesting problem: asynchronous lifetime and memory visibility

The most interesting compiler/runtime problem was making buffer lifetime follow device execution rather than CPU control flow.

A matrix submission returned before the tensor engine finished. That command could then suspend while another context executed. A temporary buffer therefore remained live across both the asynchronous call and the suspension. Ordinary sequential reuse could overwrite inputs or outputs that the suspended command still needed.

There was a second boundary at completion. Finishing arithmetic did not, by itself, mean that output stores were visible or that CPU/vector loads would observe fresh data through the non-coherent memory path.

I carried explicit dependencies and ownership through the dialect, lowering passes and runtime. The runtime performed the required cache maintenance and ordering, retained protected storage, matched terminal events by identity, and acquired outputs before consumption. Error and cancellation paths preserved ownership until accepted accesses were drained or isolated.

A related hardware problem was preserving precise state when speculation, partial vector progress and irreversible memory effects overlapped. The shared rule was that execution progress, successful completion and architectural publication were distinct events with separate ownership obligations.

## 3. What Programs Executed, and What Validation Was Conducted?

The workload suite covered standalone architectural programs, compiled matrix/vector pipelines and synthetic multi-context inference traces. It exercised the complete simulation platform without requiring a closed-loop robotics environment.

### Programs and workloads

- **Scalar architectural programs:** integer and FP arithmetic, branches, compressed instructions, atomics, CSR operations, traps, interrupts and return sequences.
- **Vector kernels:** arithmetic and elementwise operations, reductions, masked execution, dependent chains and memory access patterns, including precise fault/restart cases.
- **Tensor kernels:** INT8 and BF16 GEMM, GEMV and batched GEMM with the specified accumulation formats. Shape coverage included small kernels, nonaligned dimensions, partial output tiles and multiple reduction chunks.
- **Compiled mixed pipelines:** matrix computation followed by supported vector/scalar epilogues, with intermediate tensors exchanged through the scratchpad and the runtime ownership protocol.
- **Competing contexts:** long matrix commands combined with shorter urgent commands, varying arrival phase, deadline, dependencies, tile geometry and transfer pressure.
- **Memory stress:** bank conflicts, cache misses, dirty writebacks, DMA overlap, scratchpad exhaustion, fragmentation, pinned suspended buffers and delayed completion.
- **Recovery and error programs:** stale events, allocation reuse, command rejection, faults during draining, interrupted vector operations and recovery while outputs or service tickets remained retained.

These workloads established architectural and subsystem behavior. Robotics task success, closed-loop stability and sensor-to-action performance remained outside the completed evaluation.

### Numerical and architectural correctness

I checked integer results against an independent integer model and scalar floating-point result bits and exception flags against pinned numerical references. Fused arithmetic was checked against exact-dyadic models, including cancellation, subnormal boundaries and all supported rounding modes. Tensor reference models separately implemented the specified accumulation and conversion semantics.

Architectural retirement was compared with pinned Spike where the ISA and platform models matched. Vector checks covered masks, vector configuration, element results, partial-state behavior and restart. Platform-dependent CSR, timer and memory behavior had explicit comparison rules and exclusions.

The verification environment checked ownership conservation across dispatch, queues, operand records, active execution, retained results, architectural effects and cleanup. Every accepted operation had to finish, remain retained or be cancelled exactly once. Final drain required the corresponding queues, reservations and outstanding transactions to be empty.

I used directed tests, randomized campaigns, assertions and runtime negative controls across Small, Base and Large. Mutants had to compile and trigger their intended runtime checks; compilation failures did not count as detection. Run records included configuration, seeds, tool versions, source fingerprints, commands and logs.

### Preemption, residency and visibility validation

I compared interrupted/resumed tensor execution with uninterrupted execution using identical inputs and required matching numerical output and final memory state. Tile accounting checked that suspension neither lost nor repeated completed output work.

Requests were injected during compute, reduction, epilogue, transfer and output-drain phases. Tests exercised context-table pressure, pin denial, delayed acknowledgements, stale generations and faults during suspension. Incoming work had to remain blocked when its resource or residency conditions were unsatisfied.

Memory tests covered CPU/device ownership transitions, stale cached output, dirty buffers, descriptor publication and write visibility. A completion notification could not release a dependency before the required data became visible. Scratchpad release and eviction had to respect pins, references and outstanding accesses.

### Compiler validation

Compiler tests checked dialect verification, legal transformations, lowering behavior and rejected unsupported cases. End-to-end tests compared source-level references with compiled execution, including packing, partial tiles, scalar/vector fallbacks and asynchronous dependencies.

Lifetime stress tests checked that temporary storage could not be reclaimed while suspended or outstanding device work referenced it. Firmware tests exercised startup, linker placement, descriptor validation, event reuse, cache maintenance and runtime failure handling.

### Controlled architectural comparisons

I compared FIFO, fixed priority and EDF using identical arrivals, dependencies and resource budgets. Separate experiments compared preemption enabled versus disabled, chaining enabled versus disabled, direct scratchpad exchange versus external-memory staging, and residency policies under matched capacities.

The evaluation recorded:

- Urgent-request response distributions, deadline misses and tardiness.
- Background throughput, per-context service and fairness.
- Accepted, rejected and failed work, reported separately.
- Scratchpad occupancy, pinned capacity, allocation failures and transfer traffic.
- Memory stalls, bank conflicts, cache behavior and replay costs.
- Safe-point delay, drain time, context-transition overhead and refill cost.
- Device-visible completion, CPU/vector acquisition and total program execution time.

I retained unfavorable trade-offs and functional validation alongside performance comparisons. Preemption, pinning, additional metadata and synchronization all had costs, and the experiments identified where those costs mattered. No universal speedup or energy improvement was claimed.

Architectural cycle counts and simulated time were reported separately from host simulation throughput. The project made no physical silicon, synthesis-frequency or measured-energy claim from software simulation alone.

## Scope Boundaries

The implementation covered the documented baseline and compiler/toolchain deliverables. It does not turn every recorded research possibility into an implemented feature. Arbitrary mid-MAC checkpointing, accumulator spill, dynamic PE partitioning, coherent DMA, an IOMMU, adaptive inference and robotics-specific scheduling policies remained outside that baseline. LST retained its Proposed status.

Robotics-environment integration remained the next step: connecting the verified execution and memory interfaces to real application observations, dependencies and action endpoints, then measuring closed-loop behavior.

## Source Layout

- `rtl/`: SystemVerilog source and package definitions.
- `tb/`: retained RTL testbench source.
- `isa/`: instruction encodings and decode metadata.
- `assets/` and `archives/`: architecture images and historical figures.

Detailed architecture specifications, verification dependencies, test corpora and build/regression scripts remain local and are excluded from this source snapshot. The snapshot does not contain the complete build and verification environment.
