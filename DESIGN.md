# Design System

## Visual Direction

**World:** Airport wayfinding signage (Midnight Terminal)

**Thesis:** Script conversion is a journey between writing systems. This page uses the visual language of airport signage to make that navigation feel purposeful and directional.

## Palette

**Ground / Frame:** #10233a (deep navy)
**Panel:** #f7f2e7 (warm cream)
**Text:** #10233a on light panels, #f7f2e7 on navy
**Surface:** #ffffff (input cards)
**Output:** #e7f0f7 (ice blue for converted text)
**Action:** #ff5c3a (signal orange for Swap and Copy)
**Hover:** #ff7459 (raised orange for hover states)
**Secondary:** #495a6b (muted slate for placeholder text)

## Typography

**Display:** System humanist sans (Frutiger-inspired)
- Weight: 600-700 for headings
- Tracking: tight (-0.02em)
- Case: sentence case

**Body:** Same stack as display
- Weight: 400-500
- Leading: 1.5

## Signature Move

**Directional bands:** Script selectors render as overhead signage panels with monumental uppercase script names. A black Swap control sits between them, and the changed panel animates with a split-flap flip.

## Component Language

### Selectors
- Cream panels inside a navy frame with navy humanist type
- Script names in caps at monumental scale
- Signal-orange Swap control with opposing arrow icon between panels
- Hover uses an orange tint; focus uses a navy outline and white fill

### Text Areas
- Input uses a white card; converted output uses the ice-blue Output surface
- Clear border definition (2px solid navy)
- Subtle elevation shadow for depth
- Text areas fill the remaining viewport height and scroll vertically when needed
- Textarea content uses a system monospace stack for aligned characters
- Hovering a word highlights the matching word in both panes
- Clear and Copy controls sit in the editor headers

### Header
- Logo + uppercase Merkato wordmark
- One-line uppercase tagline naming the tool's function
- No navigation chrome needed (single-page tool)

## Spacing

**Rhythm:** 8px base unit
- Tight gaps: 8px
- Standard spacing: 16px
- Section separation: 24px

## Responsive Behavior

**Desktop:** Side-by-side textareas with overhead selector band
**Mobile:** Vertical stack; selectors become full-width bands with a full-width Swap bar

## Accessibility

- All text meets WCAG AA contrast (4.5:1 minimum)
- Focus states use navy outline on cream, orange outline on light surfaces, and cream outline on navy
- Clear and Copy controls meet the 44px touch-target minimum
- Concise debounced status region replaces live output announcements
- Dynamic `lang` attributes follow the selected source and target scripts