// ============================================================================
//  Design doc preamble. 
// ============================================================================

#set page(paper: "us-letter", margin: (x: 1in, y: 0.9in), numbering: "1 / 1")
#set text(lang: "en", size: 10.5pt, font: ("Courier", "AnonymicePro Nerd Font"))
#set par(justify: true, leading: 0.72em)

#set heading(numbering: "1.1")
#show heading.where(level: 1): set block(above: 1.5em, below: 0.9em)
#show heading.where(level: 1): set text(size: 14pt, weight: "bold")
#show heading.where(level: 2): set text(size: 11.5pt, weight: "bold")
#show heading.where(level: 3): set text(size: 10.5pt, style: "italic")

#set math.equation(numbering: "(1)")
#show link: set text(fill: rgb("#2a5db0"))

// Inline code: grey box, monospace, slightly smaller
#show raw.where(block: false): it => box(
  fill: luma(242), inset: (x: 2pt, y: 0pt), radius: 2pt,
  text(size: 9.5pt, it),
)
// Block code: background block, no indent
#show raw.where(block: true): it => block(
  fill: luma(246), inset: 8pt, radius: 3pt, width: 100%,
  text(size: 9pt, it),
)

#set figure.caption(separator: [ — ])
#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: image): set figure.caption(position: bottom)

// Diagrams are drawn inline with fletcher (no external SVG to keep in sync).
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge, shapes
#let dn(pos, body, ..args) = node(
  pos, body, corner-radius: 3pt, inset: 4pt,
  stroke: 0.5pt + luma(150), fill: luma(250), ..args,
)



// ============================================================================
//  Document
// ============================================================================

#set page(header: context {
  if counter(page).get().first() > 1 [
    #set text(size: 8.5pt, fill: luma(110))
    R3 Design — v0.1 (Algorthmic Levels)
    #h(1fr)
    #datetime.today().display("[month repr:long] [day], [year]")
  ]
})

#align(center)[
  #text(size: 17pt, weight: "bold")[R3: Algorithmic Levels of Analysis]
  #v(0.6em)
  #text(size: 10pt, fill: luma(90))[Yoni Friedman and Mario Belledonne]
]

#v(1em)

// ----------------------------------------------------------------------------
= Abstract
How should a resource-limited visual system organize its representations to support selective, incremental, and flexible computation in a dynamic environment?

How do we keep track of an object when the information we need about it
changes from moment to moment? We propose that visual working memory
(VWM) lets us compute *selectively*, *incrementally*, and *flexibly* on
a changing scene. 

By _selective_, you have the ability to focus on a particular detail of an object at the expense of other details, or focus on a specific object at the expense of others. 

Computation is _incremental_ to the extent that we can maintain dynamic, up-to-date representations of objects. 

And it is _flexible_ to the degree that we can specify arbitrary objectives to simulate, store, and retrieve in visual working memory. 

(more generally, what happens in visual working memory when you play 3-card monte?)

= Goals and Phenomena


== Phenomena to model


=== Cohesion violations

- People are less likely to report a color change when splitting an object without a visual "seam".

- When there is a seam, perhaps the mind represents two parts, which get reused after the split. 

*Question*: Did they look at a control where the two parts where seperated by a gap ? (Should be similar to the seam condition).
Another modification would be splitting orthogonal to the split (should be similar to the no-seam condition)

References:@balaban-2017-online-resetting@balaban-2018-selective-reset@balaban-2019-object-based-pointer.

=== Grouping

- Distinct levels of reference for groups, objects, and properties. Properties seem bound to and gated by object reference. Objects are bound to but not gated by groups. @balaban-2023-dissociable-integration.


=== Occlusion
 
- *Expectations gate the reset.* Violations of object permanence (an object
  magically created or vanished behind an occluder) reset pointers even when
  nothing perceptually salient changes; if the event is explained (a hole behind
  the occluder), no reset occurs and the vanished item stays in memory
  @balaban-2024-intuitive-physics.

=== Representational Decay
Perception provides a continuous stream of input to support maintaining representations of object properties in VWM. When perceptual input is interrupted (via occlusion, disappearance, etc), maintenance is still possible, but requires more work. For example, Charlie Wu and Jeremy Wolfe's Multiple Object Awareness paradigm showed people could guess above random chance when looking for a random target in an identity tracking paradigm. This suggests a combination of discrete and continuous representations (ie; the discrete existence of some identity, with a graded representation of its position).  
@wu2018new

=== Query-able
Working memory should be query-able, with some confidence. I should be able to arbitrarily index into "the red item", or "the item in the top left corner". Support for cue-ing is a core part of how behavioral experiments are run. 


== Correspondence with R3

#figure(
  {
    set par(justify: false)
    table(
    columns: (1.1fr, 1.4fr),
    align: (left + horizon, left + horizon),
    stroke: none,
    table.hline(),
    table.header([*Phenomenon*], [*R3 structure*]),
    table.hline(),
    [Pointer: content-free index, one-to-one with an object],
    [Spec entry plus property pointer `{store_index, w[M_k]}`; the weights
      hold the object's occupancy of the kind's lattice, the index holds no
      feature values],
    [Per-object content, bound as an integrated item],
    [Virtual conditional GP for the object: the reservoir field restricted
      by the pointer $w_o$],
    [Compression: two objects, one pointer],
    [One Spec carrying a single pointer vector, or two pointers into the
      same reservoir with one shared support],
    [Reset on cohesion violation],
    [Invalidation of the Spec and its pointers; a new Spec and new $w_o$
      allocated, with the old representation discarded (cf. the split
      event)],
    [Expectations gate the reset],
    [The GM's program determines when a pointer stays valid; invalidation is
      an explicit model-side decision, not a perceptual one],
    table.hline(),
    )
  },
  caption: [Balaban's constructs and their R3 counterparts],
) <tab-phenomena>

The memory layer does not model perception, and hence does not reproduce
the signatures themselves (reaction times, CDA). What it must reproduce is
the representational structure the signatures are evidence for: pointers
that are allocated, invalidated and reallocated independently of content;
content that is per object yet shares one marginal over all objects; and
the query and update operations of the GFI acting through a pointer.

#text(size: 9pt)[
*Sources.* Balaban, H., & Luria, R. (2025). Visual working memory's
pointer system: Past, present, and future. _Neuroscience & Biobehavioral
Reviews_. Balaban, H., Drew, T., & Luria, R. (2023). Dissociable online
integration processes in visual working memory. _Cerebral Cortex_ 33(23),
11420–11436. Balaban, H., et al. (2024). Electrophysiology reveals that
intuitive physics guides visual tracking and working memory. _Open Mind_
8, 1425. Balaban, H., & Luria, R. (2017); Balaban, H., et al. (2018,
2019) — reset on object separation and replacement.
]

== Why this is a good way to compute

The memory is a set of Gaussian-process energy functions over fixed
inducing lattices, and inference is sampling plus regression on sampled
energies. Three properties follow:

- *No partition function.* A kind's marginal is stored unnormalised,
  $p_k (v) prop exp(-E_k (v))$, with $E_k$ a GP; sampling is a
  categorical over $M_k$ lattice weights (plus optional within-cell
  refinement), absorbing evidence is an additive update in energy, and
  the normaliser is never formed.
- *Bounded cost.* Every array is sized by the kind's fixed $M_k$; per
  object the sampling work is $O(M_k)$; the factorisation
  $(K_(M M) + sigma^2 I)^(-1)$ is computed once per kind.
- *Separation of memory from models.* Models are Gen-style programs
  (explicit addresses, `choose`, `generate`, `update`); the memory knows
  kinds, inducing points and pointers, and nothing about addresses,
  models or object semantics. An episode can be discarded while what it
  established about objects remains.

At most about 10 objects are live in Realm and Registry at any time.

#figure(
  table(
    columns: (auto, 1fr),
    align: (left, left),
    stroke: none,
    table.hline(),
    table.header([*Layer*], [*Role*]),
    table.hline(),
    [*Realm*], [Execution layer: distributions, addresses, site-handler protocol,
      static choice maps, `Map` and `Unfold` combinators; drives the GFI. Two
      handlers: a choice-map backend (per-address independent traces, Gen
      semantics) and the R3 backend.],
    [*Registry*], [Byte arena of Specs. A Spec is `{kinds, property pointers,
      part pointers}`; a property pointer is `{store_index, w[M_k]}` with `w`
      inline in the Spec body. Part pointers reference other Specs (the
      registry is a DAG: a crease object has the two lobes as parts).],
    [*Reservoir*], [One store per property kind: an IP-SVGP with fixed
      inducing set $Z_k$, energy values over $Z_k$, and kernel matrices
      computed once at kind registration.],
    table.hline(),
  ),
  caption: [Layers of R3],
) <tab-layers>

#figure(
  diagram(
    spacing: (2.4em, 2.4em),
    dn((0, 0), [Virtual GP: object 5]),
    dn((1.25, 0), [Virtual GP: object 9]),
    dn((3.0, 0), [Simulation]),
    dn((0, 1.2), [Object 5 → $w_5$]),
    dn((1.25, 1.2), [Object 9 → $w_9$]),
    dn((3.0, 1.2), [Object 2 → $w_2$]),
    dn((0.3, 2.4), [ECS: position]),
    dn((1.9, 2.4), [ECS: colour]),
    node((-0.9, 0), text(size: 7pt, fill: luma(110))[Layer 3], stroke: none, fill: none),
    node((-0.9, 1.2), text(size: 7pt, fill: luma(110))[Layer 2], stroke: none, fill: none),
    node((-0.9, 2.4), text(size: 7pt, fill: luma(110))[Layer 1], stroke: none, fill: none),
    edge((0, 1.2), (0, 0), "->", [virtual GP request]),
    edge((1.25, 1.2), (1.25, 0), "->", [virtual GP request]),
    edge((3.0, 0), (3.0, 1.2), "->", [fold back]),
    edge((0.3, 2.4), (0, 1.2), "->", [marginal over objects], stroke: (dash: "dashed", thickness: 0.5pt)),
    edge((1.9, 2.4), (3.0, 1.2), "->", stroke: (dash: "dashed", thickness: 0.5pt)),
    edge((-0.9, 2.4), (-0.9, 1.2), "<->", [shift inducing points], stroke: (dash: "dashed", thickness: 0.5pt), shift: 8pt),
    edge((-0.9, 1.2), (-0.9, 2.4), "->", [update $theta$], shift: -8pt),
  ),
  caption: [Layer stack with object-level cross-links. Layer 3 holds one
    virtual GP per object and the simulation; each is fed by a virtual GP
    request on the object's pointer in Layer 2. Mental simulation folds its
    results back into Layer 2. Dashed edges are the per-kind marginal over
    objects (Layer 1 → Layer 2) and the shift of inducing points
    (attention, memory routines); Layer 2 writes the updated weights back
    to Layer 1.],
) <fig-layerstack>

== Scope and non-goals

No `@gen` macro, no static IR, no automatic differentiation, no trace
translators, no variational training. Models are written with explicit
addresses and combinators. The GFI is preserved (`choose`, `generate`,
`update`). The Reservoir is property-oriented: it knows kinds and
inducing points, not models, addresses or objects.

// ----------------------------------------------------------------------------
= Interface

The API that must be implemented, per layer.

== Kinds (Registry → Reservoir)

- *Register a kind* with its state space $X_k$ (the canonical domain:
  world frame $RR^2$ for position; object-centred, object-radius units
  for shape properties; $S^1$ for a radial profile), its kernel
  $kappa_k$ (e.g. Matérn-5/2 on $RR^2$, periodic on $S^1$), its
  inducing set $Z_k subset X_k$ of fixed size $M_k$ derived from a
  per-kind extent and resolution, and its quadrature volumes
  $Delta_k in RR^(M_k)$.
- The kind table is global and fixed at registration; a split adds a
  Registry allocation and does not add a kind. $M_k$ is a constant of
  the kind, never resized.

== Spec (GM → Registry)

Derived per task:

- kind table reference (kinds are global, fixed);
- object table `name -> {kinds, parts}`, where object ids are the GM's own names;
- address template: Gen address name to `(object, kind)`. Sites with no
  template entry are ephemeral and never reach the Reservoir.

A Spec is `{kinds, property pointers, part pointers}`. A property pointer
`{store_index, w_o}` carries the association vector
$w_o in [0, 1]^(M_k)$: entry $a$ marks whether inducing point $a$ is in
object $o$'s support; $w_(o,a) = 0$ excludes it. Part pointers reference
other Specs.

== Reservoir operations

- *Sample*: given an object's association vector and a kind, draw a
  property value (lattice draw plus optional within-cell refinement).
- *Absorb*: given a kind and a set of $(o, v_i, e_i)$ with $e_i = -log p_"site" (v_i)$,
  update $E_k (Z_k)$ by GP regression.
- *Initialise*: fit $E_k (Z_k)$ from the prior traces' routed pairs.
- *Fold back*: apply an additive energy update from surviving particles.

== GFI (Realm)

`choose`, `generate`, `update` over distributions and addresses; two
site handlers: a choice-map backend (per-address independent traces, Gen
semantics) and the R3 backend (sites with a template entry route to the
Registry). `Map` and `Unfold` combinators.

== Odin–Julia boundary

Odin exports a C-ABI shared library; Julia calls it with `ccall`. The
surface carries kinds and dense values, never addresses or model
structure:

#raw(block: true, "// exported C ABI\nr3_kinds(handle, out: []KindInfo) -> count   // id, dim, M_k\nr3_sample(handle, n, requests: []KindId, out: []f64) -> err\nr3_absorb(handle, n, kind: KindId, values: []f64) -> err")

Values are dense: $n times dim_k$ floats per request. The Julia side
holds the address template (`address -> kind`), which is the only bridge.

// ----------------------------------------------------------------------------
= Data Structures

== Kind

A kind is a property type — 2D position, colour, shape field, radial
profile — with, per kind $k$:

- state space $X_k$ (the canonical domain; the canonical frame is part
  of the kind);
- kernel $kappa_k$ on $X_k$;
- inducing set $Z_k subset X_k$ of size $M_k$ (e.g. polar lattice $3$
  rings $times 16$ angles, $M = 48$; $S^1$ uses $M approx 16$);
- quadrature volumes $Delta_k in RR^(M_k)$.

== Property field

The GP approximates an unnormalised energy function of the property's
marginal over all objects of that kind:

$ E_k : X_k -> RR, quad E_k ~ cal(G P)(0, kappa_k), quad p_k (v) prop e^(-E_k (v)) $

No partition function is formed. The store holds the $M_k$-vector
$E_k (Z_k)$ and the basis matrices

$ K_(M M) = [kappa_k (z_a, z_b)]_(a,b), quad K_(M M) + sigma^2 I_(M_k) = L L^top, quad K_(M Z) = [kappa_k (z_a, v_b)]_(a,b) $

all sized $M_k times M_k$ and allocated once per kind.

== Virtual conditional GP

The object's virtual conditional energy is

$ E_o (z_a) = E_k (z_a) - log w_(o,a) $ <eq-pointer>

so the object's density over the lattice is proportional to
$w_(o,a) e^(-E_k (z_a))$.

#figure(
  diagram(
    dn((0, 0), [Weights $theta$]),
    dn((0, 1.2), [Reference vector $w$]),
    dn((0, 2.4), [Inducing points $Z_1 dots Z_M$]),
    dn((4.6, 1.2), [Virtual GP $theta_i = w dot theta$]),
    dn((-2.1, 1.2), [Attention]),
    dn((-2.1, 2.4), [Memory routines]),
    edge((0, 0), (4.6, 1.2), "->", [element-wise]),
    edge((0, 1.2), (4.6, 1.2), "->", [$w dot theta$]),
    edge((0, 2.4), (4.6, 1.2), "->", [support]),
    edge((-2.1, 1.2), (0, 1.2), "->", [scale $norm(w)$]),
    edge((-2.1, 2.4), (0, 2.4), "->", [reallocate]),
  ),
  caption: [Pointer mechanics: the virtual GP over one object combines the
    kind's weights and inducing points with the object's association vector
    $w$.],
) <fig-pointer>

#figure(
  diagram(
    dn((-1.9, 0), [Attention budget]),
    dn((0, 0), [Reference vector $w$]),
    dn((2.6, 0), [Virtual GP conditional]),
    dn((2.6, -1.5), [ECS position]),
    dn((2.6, 1.5), [ECS colour]),
    edge((-1.9, 0), (0, 0), "->", [$norm(w)$]),
    edge((0, 0), (2.6, 0), "->", [scale]),
    edge((2.6, -1.5), (2.6, 0), "->", [$w dot theta$], shift: 18pt, label-side: left),
    edge((2.6, 0), (2.6, -1.5), "->", [fold back], shift: 18pt, label-side: right),
    edge((2.6, 1.5), (2.6, 0), "->", [$w dot theta$], shift: -18pt, label-side: left),
    edge((2.6, 0), (2.6, 1.5), "->", [fold back], shift: -18pt, label-side: right),
  ),
  caption: [Object dataflow: one object, two property kinds. Each kind's
    virtual GP conditional reads $w dot theta$ and folds posterior updates
    back into that kind's weights.],
) <fig-dataflow>

== Allocation per kind

#figure(
  table(
    columns: (auto, auto),
    align: (left, left),
    stroke: none,
    table.hline(),
    table.header([*array*], [*shape*]),
    table.hline(),
    [`Z_k`], [$M_k times d$],
    [`E_k(Z_k)`], [$M_k$],
    [`L_k`], [$M_k times M_k$],
    [`K_(M Z)`], [$M_k times M_k$],
    [`Delta_k`], [$M_k$],
    [scratch `exp(-E_k(Z_k))`], [$M_k$],
    table.hline(),
  ),
  caption: [Reservoir allocation per kind],
) <tab-allocation>

Pointer vectors $w_o$ are inline in the Registry arena; no per-object
allocation in the Reservoir.

// ----------------------------------------------------------------------------
= Procedures

== Initialisation

1. Derive the spec from the GM.
2. Registry materialises Specs in the arena and allocates the inline
   pointer vectors.
3. Realm samples $n$ prior traces from the GM (no observations).
4. Each trace site with a kind template entry yields a pair $(v_i, e_i)$
   where $v_i in X_k$ is the property value in the kind's canonical frame
   and $e_i = -log p_"site" (v_i)$. Registry routes
   $(o, k, v_i, e_i)$ to the pointer and the kind's store.
5. Reservoir fits the kind's energy from all routed pairs by GP regression:

$ E_k (Z_k) = (K_(M M) + sigma^2 I_(M_k))^(-1) K_(M X) e, quad K_(M X) = [kappa_k (z_a, v_i)]_(a,i), quad e = (e_1, dots, e_n)^top $ <eq-init>

   The association vector $w_o$ is $1$ on the inducing points within the
   object's support.

== Sampling a world state

1. Weights over the lattice:

$ p_a = (exp(-E_o (z_a))) / (sum_b exp(-E_o (z_b))) = (w_(o,a) e^(-E_k (z_a))) / (sum_b w_(o,b) e^(-E_k (z_b))) $ <eq-weights>

  Numerically subtract $min_a E_o (z_a)$ before exponentiating.
  $exp(-E_k (z_a))$ is shared across all objects of the kind and computed
  once per kind per step; per object the work is a multiply, a
  normalisation, and a cumulative sum, $O(M_k)$.

2. $a tilde "Categorical"(p_1, dots, p_M)$: cumulative sum plus one
   uniform draw.

3. Within-cell refinement (optional). The conditional GP over $X_k$
   given $E_o (Z_k)$ has mean and variance

$ mu (x) = kappa_k (x, Z_k) (K_(M M) + sigma^2 I)^(-1) E_o (Z_k) $
$ sigma^2 (x) = kappa_k (x, x) - kappa_k (x, Z_k) (K_(M M) + sigma^2 I)^(-1) kappa_k (Z_k, x) $

   A continuous point is drawn by a categorical over a finer grid inside
   the cell weighted by $exp(-mu)$ (with the volume factor $Delta$ for
   non-uniform lattices), or by rejection with proposal uniform in the
   cell and acceptance $exp(-(mu (v) - mu (z_a)))$. Without refinement
   the draw is the lattice point $z_a$.

== Simulation step

The simulation is short-lived: particles are initialised from the R3
Reservoir, updated under standard Gen semantics, and surviving particles
are folded back.

1. `sample_ensemble(n)`: for each kind and each object carrying it, draw
   a property value from its virtual conditional GP; assemble the values
   into Spec property rows and a Gen assignment.
2. Present the assignment to `Gen.generate` / `Gen.update`, which
   conditions on the observation and returns weights.
3. Resample on the weights.
4. Read surviving choices back, filter to templated addresses, and absorb
   per $(o, k)$. For kind $k$ the energy update is additive,

$ E_k^"post" (v) = E_k (v) - log L (o | v) $

   realised as $E_k (Z_k) <- E_k (Z_k) + Delta E$ with $Delta E$ the
   regression of the survivors' energy contributions on $Z_k$.

#figure(
  diagram(
    dn((2, 0), [Visual observation]),
    dn((2, 1), [Forward simulation]),
    dn((2, 2), [Split event], shape: shapes.diamond),
    dn((2, 3), [Crease prior?], shape: shapes.diamond),
    dn((0, 4), [Hard reset]),
    dn((4, 4), [Partial link]),
    dn((2, 5), [Successor objects]),
    dn((2, 6), [Registry: $w$ pointers]),
    dn((2, 7), [ECS: $theta$]),
    dn((4.6, 7), [ECS: $Z$]),
    edge((2, 0), (2, 1), "->"),
    edge((2, 1), (2, 2), "->"),
    edge((2, 2), (2, 3), "->"),
    edge((2, 3), (0, 4), "->", [no]),
    edge((2, 3), (4, 4), "->", [yes]),
    edge((0, 4), (2, 5), "->", [recycled]),
    edge((4, 4), (2, 5), "->", [linked]),
    edge((2, 5), (2, 6), "->"),
    edge((2, 6), (2, 7), "->", [$w dot theta$]),
    edge((2, 7), (4.6, 7), "->", [marginal support]),
    edge((2, 1), (5.9, 1), (5.9, 6), (2, 6), "->", [fold back], label-pos: 0.35),
  ),
  caption: [Cycle of simulation and memory. A split is resolved by the crease
    prior into a hard reset or an info-conserving partial link; surviving
    particles fold back into the registry pointers.],
) <fig-cycle>

== Split event

A split adds a Registry entry for the new object (a new arena allocation,
`w_o` vectors of the same length $M_k$ for whichever kinds the new object
carries) and pointer dereferencing along the part pointers. No new kind,
no new Reservoir, no resize.


#bibliography("refs.bib", title: "References", style: "apa")
