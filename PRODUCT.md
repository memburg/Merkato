# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Esperanto community members converting their own writing or reading text in an unfamiliar script, in everyday use. Secondary audience: linguistic and technical users interested in script systems, for whom conversion is an analytical step.

## Product Purpose

Real-time bidirectional conversion between Esperanto and three alternative writing systems (Cyrillic, Georgian, X-system). No submit buttons, no page reloads — conversion happens as the user types. Success is repeat usage by the Esperanto community: the tool earns bookmark status and becomes part of regular reading and writing practice.

## Positioning

Instant, lossless conversion between any pair of the four supported scripts, in one page with no accounts. All four alphabets are equally supported with full conversion between any pair.

## Operating Context

Single-page web tool used inline while writing or reading Esperanto. Users type or paste into the source pane and read the converted result in the destination pane. No workflow beyond selecting a script pair and typing.

## Capabilities and Constraints

- Confirmed: real-time conversion on input, four scripts (Esperanto, Cyrillic, Georgian, X-system), full pairwise conversion, source and target selectable independently.
- Confirmed constraint: must stay a static, dependency-free page — no accounts, no ads, no build-time framework, hostable anywhere. Build compiles CoffeeScript (`src/app.coffee` → `src/app.js`); the shipped page runs plain JS.
- Undecided: UI language and localization. The interface is currently English only.
- Confirmed: Georgian uses sound-aligned transliteration with case-preserving Mkhedruli lowercase and Mtavruli uppercase round trips.

## Brand Commitments

Name is Merkato. Logo asset at `src/assets/logo.svg`. No confirmed voice, tone, or personality constraints.

## Evidence on Hand

Live implementation at `index.html` and `src/app.coffee`. No real user research, testimonials, analytics, or usage data. Absences noted so future work does not fabricate them.

## Product Principles

- Conversion is instant: nothing interrupts the user's typing.
- Every script is a first-class target, not an afterthought.
- The page stays static and dependency-free forever.
- Earn the bookmark: usefulness in everyday writing is the measure, not novelty.