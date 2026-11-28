---
name: voronoi-cell-charts
description: >-
  Builds organic biological data-visualization charts using area-preserving disk-clipped
  Laguerre/Power-Diagram Voronoi cells inside a smooth-union translucent membrane, supporting
  4 modes — Root Spent, exact time-reversed 1.90s Mitosis Drill-Down & Cytokinesis Cleavage,
  binary-search exact-area Budget Liquid-Fill vessels, and Full-Bleed Yearly Poster — for
  React/TypeScript/WebGL2 (with Canvas2D exact-SDF fallback) and SwiftUI [[stitchable]] Metal
  (macOS 14+ & iOS 17+, Swift 6, with pure-SwiftUI fallback). Use this skill whenever the user
  asks to build or customize cell charts, voronoi charts, weighted voronoi or power diagrams,
  laguerre voronoi treemaps, mitosis drill-down charts, organic bubble charts, liquid fill
  budget charts, area-preserving charts, biomorphic data visualizations, or SwiftUI/React
  voronoi charts.
---

# Organic Voronoi Cell Charts (`voronoi-cell-charts`)

Build living, area-preserving biological data visualizations where weighted Voronoi (Laguerre Power Diagram) cells pack seamlessly inside a smooth-union translucent membrane, breathe with continuous out-of-phase drift, split via 1-frame biological cytokinesis cleavage and exact time-reversed fusion, and fill horizontally to exact mathematical area fractions in Budget mode.

**Attribution & Clean-Room Scope:** Inspired by `@KelvinAdithya` ([`"cell charts"`, X status `2126434575584985157`](https://x.com/KelvinAdithya/status/2126434575584985157), confirmed 100% silent 60fps video + 3× 4K stills). All specifications, shaders, geometry solvers, and bundled React/WebGL2 and SwiftUI/Metal implementations are independent **clean-room reconstructions** derived from 601-frame FFmpeg and 4K still pixel forensics and independently verified on Chrome CDP WebGL2 (`ANGLE/Metal`) and dual-SDK Apple Silicon Swift 6 + Metal builds.

---

## Four Presentation Modes & Verified Quantitative Targets

| Mode | Dataset & Visual Role | Area / Liquid Law | Verified Clean-Room Telemetry |
| --- | --- | --- | --- |
| **`spent`** (Root) | 7 November spending categories (`$4,112` total) in `#BACCA4` active sage cells over `#0A0A08` OLED canvas | Exact linear area proportionality (`A_i ∝ spent_i`) | Web pixel **`R² = 0.999936`** · SwiftUI pixel **`R² = 1.000000`** (`CV 0.13%`) |
| **`mitosis`** (Drill-Down) | Tapping `Eating out` (`$438`) cleaves into 5 restaurant daughters (`~4.4×` area expansion) while 6 siblings dim to `#0B0B09` and invert text `#030700 → #F3F6EC` | Continuous 11-cell solver; 1-frame cleavage at **`u = 0.357`**; exact **`1.90 s`** time-reversed fusion (`f_fwd + f_rev = 672`) | Web **`R² = 0.999836`** (`4.391×`, `+0.29%` split delta) · SwiftUI **`R² = 0.999944`** (`4.397×`, `-2.49%` split delta) |
| **`budget`** (Liquid-Fill) | 7 dark `#0B0B09` vessels sized strictly by budget (`$4,540` total) with razor-flat `#BACCA4` horizontal liquid representing remaining budget (`$428` left) | Area-exact bisection on **rounded contours**: `A_liq / A_tot = clamp(left / budget, 0, 1)` (NOT linear height) | Max area error: Web **`0.0152 pp`**, SwiftUI **`0.0000 pp`** · Pixel meniscus flatness **`0 px`** |
| **`yearly`** (Poster) | Full-bleed `#070707` dark poster displaying 11 monthly cells (`Jan`–`Nov 2026`, `$46,676` YTD) in a quasi-hexagonal honeycomb | Area-exact Power Diagram with scale-proportional membrane & bevel | Web static **`R² = 0.999976`** (live drifting `0.9917`, `CV 0.87%`) · SwiftUI pixel **`R² = 0.999987`** (`CV 0.03%`) |

---

## Core Geometric & Shader Laws

1. **Disk-Clipped Laguerre Power Diagram (`w_i = r_i²`):** Every cell begins as a circle `D(p_i, r_i)` clipped by neighbor radical axes shifted inward by `gap / 2`, producing circular exposed exterior arcs and straight interior seams. Calibrate `r_i` iteratively against **post-inset, post-rounding rendered areas** to preserve `R² ≥ 0.999` across 15:1 value ratios (`Rent $2,150` vs. `Health $142`).
2. **Smooth-Union Translucent Membrane:** Compute `d_mem = smin_i(d_i, k_mem) - offset` with a razor-sharp 1 px anti-aliased outer edge against `#0A0A08`/`#070707` and an inward rim gradient from `#404833` decaying to cavity fill `#1E211A`.
3. **Quadratic SDF Inner-Edge Bevel (`RMSE = 0.0145`):** Shade cell walls from the outer cell SDF `d_cell` using `edgeT = clamp(1 + d_cell / W, 0, 1)²` — darkening bright `#BACCA4 → #97A886` (preserving hue `87°`) and lifting dark vessels `#0B0B09 → #3D4434` under one unified pass.
4. **Exact-Area Rounded-Contour Liquid Waterline:** Solve `y_cut` via binary search on the **actual rounded cell contour/SDF** (keep `y >= y_cut` in Y-down coordinates), keeping `y = y_cut` razor-flat (`0 px` meniscus curve) with **zero bevel along `y == y_cut`** and nudging light `#F4F7EE` labels into the dark upper cavity above `y_cut`.
5. **Time-Reversible 1.90 s Mitosis & Continuous Living Drift:** Drive all transitions from one smoothstep scalar `u ∈ [0, 1]` (`T = 1.90 s`, `smoothstep(t) = 3t² - 2t³`), switching topology in 1 frame at `u = 0.357` between a pinhole-free 5-lobe `smin` union (`u < 0.357`) and 5 individual daughter cells (`u ≥ 0.357`), layered over out-of-phase ambient drift (`~0.6–1.9 pt`, frozen under Reduce Motion).

```text
spent (7 sage cells, $4,112) ──[toggle Budget]──▶ budget (7 dark vessels, $4,540, exact-area flat liquid)
  │                                                         ▲
  └─[tap Eating out]─▶ u: 0 → 0.357 (5-lobe smin union, 6 siblings dim #BACCA4→#0B0B09, text inverts)
                         └─[u = 0.357, 1 frame]─▶ cytokinesis cleavage (1 blob → 5 separate rounded cells)
                                                    └─▶ mitosis (u = 1.0, 4.4× expansion, 5 SF restaurants)
                                                          └─[tap < back]─▶ exact 1.90 s reverse fusion (u: 1 → 0)
yearly (full-bleed #070707 poster, 11 monthly cells Jan–Nov 2026, $46,676 YTD)
```

Read [references/geometry-shader-spec.md](./references/geometry-shader-spec.md) for the complete Laguerre equations, 601-frame choreography table, color/typography tokens, and 4K forensic provenance.

---

## Implementation Workflow

1. **Start from the verified clean-room platform references:**
   - **Web (React + TypeScript + WebGL2 SDF + Canvas2D exact-SDF fallback):** [examples/web/VoronoiCellCharts.tsx](./examples/web/VoronoiCellCharts.tsx) and zero-build interactive playground [examples/web/demo.html](./examples/web/demo.html).
   - **Apple Native (SwiftUI + `[[stitchable]]` Metal `.colorEffect`, macOS 14+ & iOS 17+, Swift 6, + pure-SwiftUI fallback):** [examples/swiftui/CellChartsShader.metal](./examples/swiftui/CellChartsShader.metal) and [examples/swiftui/VoronoiCellChartsView.swift](./examples/swiftui/VoronoiCellChartsView.swift).
2. **Solve disk-clipped Power Diagram layouts on post-rounded areas:**
   - Run soft packing + Laguerre radical-axis clipping with radius feedback evaluated on **post-inset, post-rounding cell areas** (`R² ≥ 0.999`), caching static base layouts off the render hot path.
3. **Wire the 4-mode state machine & continuous 11-cell mitosis solver:**
   - Keep the organism bounding envelope constant (`~305 × 320 pt` on phone) as 5 daughters expand `~4.4×` and 6 dimmed siblings contract proportionally; trigger single-frame cleavage/coalescence at `u = 0.357` with contrast-adaptive press dots (`rgba(0,0,0,0.28)` on bright sage; `rgba(255,255,255,0.29)` on dark `<`).
4. **Render the 4-layer SDF compositor & pixel-snapped dynamic typography:**
   - Composite OLED background → smooth-union membrane → solid/dimmed/liquid cell fills → quadratic inner-edge bevel in a single fragment pass (WebGL2 analytic Log-Sum-Exp Laguerre SDF or Metal `sdPolygon - cornerRadius` in IEC Linear RGB), overlaid with `clamp(k · r_eq)` dynamic labels snapped to device pixels.
5. **Harden lifecycle, caching, and accessibility:**
   - Apply [references/platform-pitfalls.md](./references/platform-pitfalls.md) for keyed `useEffect` prop sync, zero 60Hz React re-renders, persistent `<canvas>` context-loss recovery, `OSAllocatedUnfairLock` O(1) Swift layout caching, Reduce Motion auto-pause, WAI-ARIA keyboard navigation, WCAG 2.2.2 Pause/Play, and VoiceOver frames.
6. **Validate builds, shaders, links, and cleanliness:** Run `./scripts/verify_skill_examples.sh` and confirm every check passes.

---

## Verified Engineering Pitfalls (Caught & Solved During Audit)

Avoid these concrete defects surfaced and resolved across multi-pass independent verification:

### Geometry, Liquid-Fill & Shader Pitfalls
1. **Box-clipped Voronoi walls & uncalibrated small cells:**
   - Starting Power Diagram cells from a rectangular bounding box creates flat exterior walls, and calibrating weights on sharp pre-inset polygons shrinks tiny cells (`Health`, `Transit`) after gap inset and corner rounding.
   - **Fix:** Initialize every cell as a disk `D(p_i, r_i)` clipped by neighbor radical axes shifted inward by `gap / 2`, and optimize `r_i` directly against **post-inset, post-rounding rendered areas** (`R² ≥ 0.999` verified on pixel audits).
2. **Sharp-polygon liquid bisection, meniscus bevel, and white-on-sage text:**
   - Bisecting `y_cut` on unrounded vertices under-fills curved bottoms by `2–4 pp`; applying inner shadow to the clipped liquid mask adds a fake dark shadow along `y == y_cut`; centering labels vertically drops `#F4F7EE` text onto bright `#BACCA4` liquid.
   - **Fix:** Bisect `y_cut` on the **actual rounded cell contour/SDF** (`< 0.02 pp` max error), compute quadratic bevel `(1 - d_cell / W)²` strictly from the **outer cell SDF `d_cell`** (zero bevel along `y == y_cut`), and nudge light text cleanly into the dark upper cavity above `y_cut`.
3. **Mitosis teleport pops, triple-junction pinholes, and `+20.8%` cleavage area jump:**
   - Switching solvers or skipping Laguerre radius polish on the pre-cleavage side (`u < 0.357`) creates visible boundary pops (`+20.8%` bright-area jump caught in initial SwiftUI audit) or dark pinholes inside the 5-lobe amoeboid union.
   - **Fix:** Drive **one continuous 11-cell solver** across `u ∈ [0, 1]` using identical pre/post-cleavage radius polish and corner radii; for `u < 0.357`, set internal daughter-to-daughter gap to `0` and merge daughters via `smin_daughters(d_i, k_fuse)`, switching cleanly to 5 separate rounded cells at `u ≥ 0.357` (`+0.29%` Web / `-2.49%` SwiftUI pixel continuity).
4. **Hardcoding 4K poster membrane/bevel pixel constants onto compact phone cards:**
   - Full-bleed poster measurements (`73 px` membrane = `3.0%` of cluster width, `W = 128 px` ≈ `0.39 · r_eq`) overwhelm a `393 pt` mobile card if applied verbatim.
   - **Fix:** Scale membrane offset (`~3.0%` of cluster width, `~9–12 pt` on phone) and bevel width `W` proportionally to cluster/cell scale across compact phone vs. full-bleed poster modes.

### Web / React Lifecycle Pitfalls
5. **Render-body `simRef` prop clobbering & 60Hz React churn:**
   - Writing `simRef.current.demoAutoPlay = demoAutoPlay` (or pinned time/`u` refs) directly inside the component render body causes any React re-render after clicking `Eating out`, `<`, or `Budget` on `<VoronoiCellCharts demoAutoPlay={true} />` to reset `demoAutoPlay = true` and hijack the interactive transition!
   - **Fix:** Synchronize discrete props (`demoAutoPlay`, `paused`, `reducedMotion`, `pinnedDemoTimeSec`, `pinnedMitosisU`) exclusively inside **keyed `useEffect` hooks**, clear `simRef.current.demoAutoPlay = false` in interactive click handlers, and keep 60fps simulation/canvas updates strictly in refs (`0` React re-renders during the 1.90 s morph).

### SwiftUI + Metal Pitfalls
6. **Unwritten `@State` layout cache, dual-SDK Metal parity, and stuck Reduce Motion `TimelineView`:**
   - Leaving a layout cache inside an unwritten `@State` variable forces SwiftUI to re-run all 585 Power Diagram iterations every `TimelineView` tick on the main thread; omitting `ShaderLibrary(url:)` breaks headless `ImageRenderer` testing; and failing to clear expired transitions leaves `TimelineView` spinning indefinitely after a Reduce Motion tap.
   - **Fix:** Cache solved layouts inside an `OSAllocatedUnfairLock`-backed static store (`VoronoiPowerSolver.cachedLayout(for:)`, measured **`0.073 ms/frame`**), compile `[[stitchable]]` Metal shaders cleanly for both `macosx` and `iphonesimulator` returning premultiplied IEC sRGB `half4(rgb * a, a)`, compute immutable frame snapshots before entering `Canvas`, and clear expired transitions/touches via `.task(id:)` so `TimelineView` cleanly re-pauses after the `0.22 s` Reduce Motion crossfade.

---

## Validation Checklist

Run the bundled automated verifier from the skill directory:

```bash
./scripts/verify_skill_examples.sh
```

Confirm all checks pass:
- **Skill integrity:** `SKILL.md` frontmatter matches `voronoi-cell-charts`, all relative Markdown links across `SKILL.md`, `README.md`, and `references/` (including `./assets/preview.gif`) resolve, and zero local/ephemeral paths or UUIDs exist.
- **Metal shaders (`macosx` & `iphonesimulator`):** Zero warnings and zero errors under `xcrun metal -Wall -Wextra -Werror`.
- **SwiftUI (`macOS 14+` & `iOS 17+ Simulator`):** Zero warnings and zero errors under `swiftc -swift-version 6 -warnings-as-errors -parse-as-library -typecheck`.
- **WebGL2 React TSX & Demo HTML:** Zero strict TypeScript errors (`--strict --noUnusedLocals --noUnusedParameters --noEmit`) when `tsc` + `@types/react` are installed; `demo.html` passes structural marker & `node --check` checks and runs at 60fps (`~0.15 ms` avg WebGL2 draw, `window.__CELL_CHARTS_DEBUG__` API).

---

## Bundled Files

- [references/geometry-shader-spec.md](./references/geometry-shader-spec.md) — Verified disk-clipped Laguerre Power Diagram math, smooth-union membrane, quadratic SDF bevel, binary-search exact-area liquid algorithm, 11-cell mitosis kinematics, 4-mode palettes/typography, and FFmpeg/4K forensic provenance.
- [references/platform-pitfalls.md](./references/platform-pitfalls.md) — Web (WebGL2 + Canvas2D fallback, persistent `<canvas>`, keyed `useEffect` sync, WAI-ARIA & WCAG 2.2.2) and SwiftUI (`ShaderLibrary`, `OSAllocatedUnfairLock` cache, `useMetal: false` fallback, Reduce Motion re-pause, VoiceOver) guides.
- [examples/web/VoronoiCellCharts.tsx](./examples/web/VoronoiCellCharts.tsx) — Production SSR-safe React + TypeScript + WebGL2 + Canvas2D exact-SDF component.
- [examples/web/demo.html](./examples/web/demo.html) — Zero-build interactive WebGL2 & Canvas2D playground with 4-mode switcher, URL test flags, and `window.__CELL_CHARTS_DEBUG__`.
- [examples/swiftui/CellChartsShader.metal](./examples/swiftui/CellChartsShader.metal) — SwiftUI `[[stitchable]]` `.colorEffect` SDF shader and shared compute verification kernel (IEC sRGB↔Linear).
- [examples/swiftui/VoronoiCellChartsView.swift](./examples/swiftui/VoronoiCellChartsView.swift) — Production Swift 6 SwiftUI component (`VoronoiPowerSolver`, `OSAllocatedUnfairLock` cache, Metal + pure-SwiftUI fallback, Reduce Motion, VoiceOver).
- [scripts/verify_skill_examples.sh](./scripts/verify_skill_examples.sh) — Automated frontmatter, link, leak, Metal, Swift 6, TypeScript, and `demo.html` verifier.
