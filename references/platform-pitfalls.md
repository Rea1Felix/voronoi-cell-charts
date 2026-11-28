# Platform Implementation, Shader Caching & Accessibility Pitfalls

Production engineering guide covering verified architectural patterns, rendering fallbacks, React lifecycle traps, Metal/Swift 6 concurrency & caching rules, and accessibility checklists for **Web (React + TypeScript + WebGL2 / Canvas2D)** and **Apple Native (SwiftUI + `[[stitchable]]` Metal, macOS 14+ & iOS 17+, Swift 6)**.

---

## 1. Web Architecture (React + TypeScript + WebGL2 & Canvas2D Fallback)

Reference files: [examples/web/VoronoiCellCharts.tsx](../examples/web/VoronoiCellCharts.tsx) and [examples/web/demo.html](../examples/web/demo.html).

### 1.1 Single-Pass Analytic WebGL2 SDF + Canvas2D Exact-SDF Fallback

- **Why analytic Log-Sum-Exp Laguerre SDF on WebGL2:** Instead of tessellating polygons and re-uploading vertex buffers every frame, `WebGLCellRenderer` passes just two fixed `Float32Array(MAX_SHADER_CELLS * 4)` uniform arrays (`uPosRad[0]` = `(x, y, r, cornerK)`, `uStyle[0]` = `(litFactor, groupId, liquidCutY, bevelW)`) to a fullscreen single-triangle fragment shader (`gl_VertexID`, zero VBO).
- **Exact CPU↔GPU parity:** Both the WebGL2 fragment shader (`evalCellSdf`) and the TypeScript area/waterline solver (`evalSingleCellSdf`) evaluate the **identical** `C∞` Log-Sum-Exp Laguerre disk+radical-axis equation — guaranteeing pixel-verified area accuracy (`R² = 0.999936` Spent, `0.999836` Mitosis, `0.0152 pp` max Budget liquid error) and `0 px` waterline flatness.
- **Logical coordinate alignment:** Convert `gl_FragCoord` directly to top-down logical CSS points (`p = vec2(gl_FragCoord.x / uDpr, uResolution.y - gl_FragCoord.y / uDpr)`) with `aa = 0.85 / max(uDpr, 1.0)` so `DPR = 1` and `DPR = 2` produce identical bevel widths, membrane offsets, and pixel-snapped Canvas2D/DOM label overlay alignment.
- **Software Canvas2D exact-SDF fallback (`rendererPreference="canvas2d"` or `?renderer=canvas2d`):** When WebGL2 is unavailable, lost, or forced off, `Canvas2DCellRenderer` evaluates the exact same SDF on an offscreen `ImageData` buffer and blits crisply beneath the text overlay — preserving identical visual parity across all 4 modes.
- **Verified headless Chrome CDP (`ANGLE/Metal`, `DPR = 2`) telemetry:** **`60.16 fps`**, **`0.153 ms` avg draw** (`max = 0.300 ms`), `0` console/JS/WebGL errors.

### 1.2 Persistent `<canvas>` Context-Loss Recovery & Zero 60Hz React Re-Renders

- **Keep `<canvas>` mounted across context loss & mode switches:** Register `webglcontextlost` (`e.preventDefault()`) and `webglcontextrestored` directly on the live `<canvas>` element; fall back seamlessly to `Canvas2DCellRenderer` during loss without unmounting the WebGL canvas node, and re-initialize `WebGLCellRenderer` cleanly on restore.
- **Zero 60Hz `setState` churn:** Drive the entire 60fps simulation (`requestAnimationFrame` with clamped `dt`), WebGL2/Canvas2D drawing, dynamic cell labels, and smooth `u`-driven header/copy opacity transitions via mutable refs (`simRef`). Verified via live `esbuild` React client mount in headless Chrome: **`0` React re-renders during the entire 1.90 s mitosis morph** (`reactRenderCount: 3 → 3`).

### 1.3 Keyed `useEffect` Prop Sync (Render-Body Clobber Bug — Verified Fixed)

**Defect caught in live React client audit:** Writing `simRef.current.demoAutoPlay = demoAutoPlay` (and `pinnedDemoTimeSec` / `pinnedMitosisU`) unconditionally in the **React render body** breaks interactive controls whenever `<VoronoiCellCharts demoAutoPlay={true} />` re-renders: clicking `Eating out`, `<`, or `Budget` sets `sim.demoAutoPlay = false` and updates semantic mode state → React re-renders → the render body immediately overwrites `sim.demoAutoPlay = true` and causes the next `requestAnimationFrame` tick to jump back into the demo loop, swallowing the user's click!

**Verified fix (`VoronoiCellCharts.tsx`):**
1. Synchronize each discrete prop/state into `simRef.current` inside its own **keyed `useEffect`** (`[demoAutoPlay]`, `[paused]`, `[isReducedMotion]`, `[pinnedDemoTimeSec]`, `[pinnedMitosisU]`) so unrelated mode/focus/announcement re-renders never clobber live interactions or `debugApi` overrides.
2. Explicitly clear `simRef.current.demoAutoPlay = false` inside all interactive handlers (`Eating out` drill-down, `<` back fusion, and `Spent` / `Budget` segmented pill clicks).
3. Keep SSR completely clean (`ReactDOMServer.renderToString` verified across all 4 modes: `spent`, `mitosis`, `budget`, `yearly` with zero `window`/`document` accesses during render).

### 1.4 WAI-ARIA Keyboard Drill-Down, Reduced Motion & WCAG 2.2.2

- **Semantic chart structure:** Wrap the canvas in `role="graphics-document"` with an `aria-live="polite"` status announcer and a screen-reader-accessible data `<table>` mirroring the active dataset (`Spent`, `Mitosis`, `Budget`, or `Yearly`).
- **Full keyboard drill-down:** Expose focusable cell controls with directional spatial navigation (`ArrowLeft` / `ArrowRight` / `ArrowUp` / `ArrowDown` selecting the nearest neighbor centroid in that direction, e.g., `eating-out → transit`), `Enter` / `Space` triggering mitosis drill-down, and `Escape` triggering reverse fusion.
- **WCAG 2.2.2 Pause / Play control:** Provide an explicit `Pause motion` / `Play motion` button for ambient living drift and auto-demo loops. **Do not** combine `aria-pressed` with a button whose accessible label toggles between `"Pause motion"` and `"Play motion"` (mixing toggled labels with `aria-pressed` creates contradictory screen-reader announcements like *"Play motion, pressed"*).
- **`prefers-reduced-motion: reduce` (`?reduced-motion=1`):** Freezes ambient living drift (`t_drift = 0`), replaces the 1.90 s amoeboid morph with a crisp crossfade, and preserves full interactive mode switching.

---

## 2. SwiftUI + Metal Architecture (`macOS 14+` & `iOS 17+`, Swift 6)

Reference files: [examples/swiftui/CellChartsShader.metal](../examples/swiftui/CellChartsShader.metal) and [examples/swiftui/VoronoiCellChartsView.swift](../examples/swiftui/VoronoiCellChartsView.swift).

### 2.1 `[[stitchable]]` Metal `.colorEffect`, IEC sRGB Parity & Dual-SDK Compilation

- **Shared linear-light evaluator (`CellCharts::evaluateCellChartsLinear`):** Both `[[stitchable]] half4 cellChartsSDF(...)` (for SwiftUI `.colorEffect`) and `kernel void cellChartsVerifyKernel(...)` (for headless Apple Silicon compute pixel tests) call the exact same 4-layer SDF evaluator, guaranteeing zero divergence between production UI and automated GPU verification.
- **Premultiplied IEC 61966-2-1 sRGB ↔ Linear discipline:** `cellChartsSDF` decodes palette colors via exact IEC `srgbToLinear`, composites background, translucent outer membrane, per-cell liquid/bevel fill, and contrast-adaptive touch dot in Linear RGB, then re-encodes via exact `linearToSrgb` and returns premultiplied `half4(half3(srgb * alpha), half(alpha))`. Independently verified exact pixel match on Apple Silicon GPU & `ImageRenderer`: Rent core `sRGB = (186, 204, 164)` = exact `#BACCA4`, OLED canvas `(10, 10, 8)` = exact `#0A0A08` (zero double-gamma drift).
- **Standalone `ShaderLibrary(url:)` support:** In app targets, `VoronoiCellChartsView` defaults to `ShaderLibrary.default`. In Swift CLI harnesses or SwiftUI `ImageRenderer` verification without a `.app` bundle, pass a compiled `.metallib` via `shaderLibrary: ShaderLibrary(url: metallibURL)` so real Metal GPU shaders execute identically outside Xcode app bundles.
- **Dual-SDK `-Wall -Wextra -Werror` compliance:** Both `xcrun -sdk macosx metal -Wall -Wextra -Werror` and `xcrun -sdk iphonesimulator metal -Wall -Wextra -Werror` compile `CellChartsShader.metal` with `0` warnings and `0` errors; `VoronoiCellChartsView.swift` typechecks cleanly under `swiftc -swift-version 6 -warnings-as-errors` for both `arm64-apple-macosx14.0` and `arm64-apple-ios17.0-simulator`.

### 2.2 `OSAllocatedUnfairLock` O(1) Layout Cache (`0.073 ms/frame`)

**Defect caught in SwiftUI audit:** Storing a solved `LayoutCache` inside an unwritten `@State private var cachedLayout` forced every `TimelineView(.animation)` frame to re-run `VoronoiPowerSolver.LayoutCache(size:)` across all 4 modes (585 Power Diagram iterations!) on the main thread — and mutating `@State` directly inside `body` triggers SwiftUI runtime warnings.

**Verified fix (`VoronoiPowerSolver.cachedLayout(for:)`):**
- Use a `Sendable`, thread-safe static cache backed by `OSAllocatedUnfairLock(initialState: [LayoutCacheKey: LayoutCache]())` keyed by quantized `(Int(width.rounded()), Int(height.rounded()))` (bounded to 16 entries).
- Compute cache misses **outside** the lock, then insert under the lock so `body` stays 100% side-effect-free for both live SwiftUI and headless `ImageRenderer`.
- Independently benchmarked across 120 live frames (`cachedLayout` + `evaluateFrame`): **`0.073 ms/frame`** (`< 2.0 ms`, ample 120 Hz ProMotion headroom).

### 2.3 Unified Pre/Post-Cleavage Radius Polish (Eliminating `+20.8%` Area Pop)

**Defect caught in pixel audit:** Guarding the 4-step Laguerre radius equalization pass with `&& !skipD2D` caused the 5 daughter cells to skip radius polish for `u < 0.357` and suddenly jump `+20.8%` in bright pixel area (`45,260 → 54,664 px²`) on the cleavage frame `u = 0.357`.

**Verified fix:** Execute the **exact same** 4-step `skipDaughterToDaughter: false` radius polish on **both** sides of `u = 0.357`, flipping only the final geometry/shader evaluation flag (`skipDaughterToDaughter: !choreo.isCleaved` + `smin` fusion) for `u < 0.357`. Pixel continuity across `u = 0.345 → 0.375` improved from `+20.8%` to **`-2.49%`** (`55,964 → 54,568 px²`) with a rock-steady outer silhouette.

### 2.4 Reduce Motion Auto-Pause `TimelineView`, Pure-SwiftUI Fallback & VoiceOver

- **Reduce Motion `TimelineView` auto-pause (verified fixed):** Under `accessibilityReduceMotion`, `TimelineView(.animation(paused: isTimelinePaused))` unpauses briefly for a `0.22 s` tap crossfade or touch dot. Without explicit completion cleanup, `transition` and `activeTouch` remain non-nil after `elapsed >= duration`, leaving `TimelineView` spinning forever! `VoronoiCellChartsView` pairs `CellChartTimelineController` (`pruneExpired(at:)`) with cancellable `.task(id: timelineState.transition)` and `.task(id: timelineState.activeTouch)` cleanup tasks that nil out expired transitions right after completion (`before=true, during=true, after=true` verified).
- **Pure-SwiftUI `Canvas` fallback (`useMetal: false`):** Renders the smooth outer membrane, pre-cleavage fused daughter silhouette, rounded Voronoi cells, exact-area horizontal liquid clip, and inner-edge bevels directly via SwiftUI `Canvas` — ideal for previews or software-only environments without a `.metallib`.
- **Swift 6 snapshot purity & VoiceOver:** Compute the immutable `SolvedChartFrame` (`Sendable`) cleanly before entering `Canvas` or `.colorEffect`. Overlay semantic interactive buttons matching live solved cell bounding frames (`accessibilityCellButtons`), attach `overallAccessibilityLabel` per mode, and support `SpatialTapGesture` directly on the chart canvas.

---

## 3. Regression & Visual Audit Checklist

Before shipping customizations, confirm:
1. **Area proportionality (`R² ≥ 0.999`):** Measure rendered pixel areas (not only solver polygons) on `Spent` (7 cells), `Mitosis` (5 daughters, `~4.4×` expansion), `Budget` vessels (7 cells), and `Yearly` (11 months).
2. **Exact-area Budget liquid & text clearance:** Confirm `< 0.5 pp` max area error on rounded cells (bundled builds achieve `0.0152 pp` Web / `0.0000 pp` SwiftUI), `0 px` horizontal waterline flatness, zero dark bevel along `y == y_cut`, and light `#F4F7EE` text positioned cleanly above `y_cut` in `Health`, `Shopping`, and `Groceries`.
3. **Pinhole-free 1-frame cleavage & time mirror:** Inspect `u = 0.345` vs. `u = 0.375` — connected bright components must jump cleanly `1 → 5` with zero internal pinholes, minimal bright-area delta (`|Δ| < 5%`), and identical forward/reverse trajectories (`f_fwd + f_rev = 672`).
4. **Runtime lifecycle & accessibility:** Verify clicking `Eating out` / `<` / `Budget` under `demoAutoPlay={true}` triggers `0` 60Hz React re-renders without loop hijack, `OSAllocatedUnfairLock` cache hits stay `< 0.2 ms/frame`, Reduce Motion freezes drift (`0.000 pt`) and re-pauses SwiftUI `TimelineView` after tap completion, and keyboard/VoiceOver controls activate every drill-down cell.
