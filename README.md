# `voronoi-cell-charts`

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![Antigravity Skill](https://img.shields.io/badge/Antigravity-Skill-blue)](./SKILL.md)
[![WebGL2 & SwiftUI Metal](https://img.shields.io/badge/Targets-WebGL2%2FReact%20%7C%20SwiftUI%20Metal%20(Swift%206)-111111)](./examples)

<div align="center">

![Organic Voronoi Cell Charts Preview](./assets/preview.gif)

*Captured live from our clean-room WebGL2 [`examples/web/demo.html`](./examples/web/demo.html) demonstrating 1.90 s Mitosis Drill-Down & Cytokinesis Cleavage, binary-search Exact-Area Budget Liquid-Fill vessels, and the 11-month Full-Bleed Yearly Poster.*

</div>

An **Antigravity Skill** and verified cross-platform reference implementation for building **Organic Area-Preserving Voronoi Cell Charts** in **React / TypeScript / WebGL2 (+ Canvas2D exact-SDF fallback)** and **SwiftUI `[[stitchable]]` Metal `.colorEffect` (macOS 14+ & iOS 17+, Swift 6, + pure-SwiftUI fallback)**.

Every cell starts as a disk-clipped **Laguerre Power Diagram** (`w_i = r_i²`) calibrated on **post-inset, post-rounding rendered areas** (`R² ≥ 0.999`) inside a smooth-union translucent membrane (`#1E211A` cavity + `#404833` inward rim glow) with an exact quadratic SDF inner bevel `(1 - d/W)²` (`#BACCA4 → #97A886`, hue `87°`). Tapping a parent category executes a crisp 1-frame biological **cytokinesis cleavage** (`u = 0.357`) and exact time-reversed **`1.90 s`** fusion (`f_fwd + f_rev = 672`), while **Budget** mode bisects razor-flat horizontal waterlines on rounded contours for **exact area fractions** (`< 0.02 pp` max error — not naive linear height).

> **Attribution & Clean-Room Scope:** Inspired by `@KelvinAdithya` ([`"cell charts"`, X post `2126434575584985157`](https://x.com/KelvinAdithya/status/2126434575584985157), confirmed 100% silent 1200×1698 @ 60fps video + 3× 2896×4096 stills). This skill, its mathematical/shader specification, and all bundled React/WebGL2 and SwiftUI/Metal implementations are independent **clean-room reconstructions** derived from 601-frame FFmpeg + 4K still pixel forensics and verified independently on headless Chrome WebGL2 and Apple Silicon Metal GPUs.

---

## Verified Cross-Platform Metrics

Independently audited across headless Chrome CDP (`ANGLE/Metal`, `DPR = 2`), live `esbuild` React client mount, Node React SSR (`renderToString` across all 4 modes), `tsc --strict --noUnusedLocals --noUnusedParameters`, `xcrun metal -Wall -Wextra -Werror` (`macosx` + `iphonesimulator`), Swift 6 `-warnings-as-errors` (`macOS 14+` + `iOS 17+ Simulator`), and Apple Silicon GPU `ImageRenderer` pixel forensics:

| Verification Metric | Reference Media (`@KelvinAdithya`) | WebGL2 + React | SwiftUI + Metal (Swift 6) |
| :--- | :---: | :---: | :---: |
| **Strict Static Checks** | `60 fps` MP4 + `3× 4K` stills | `tsc --strict`: **0 errors** · SSR: **4/4 modes** | Dual-SDK Metal & Swift 6 `-Werror`: **0 warn/err** |
| **Runtime Perf / Churn** | `60.00 fps` (`10.017 s`) | **`60.16 fps` (`0.153 ms` draw)** · **`0` 60Hz re-renders** | O(1) lock cache: **`0.073 ms/frame`** · Exact IEC sRGB |
| **Root Spent (7 cells)** | `R² = 0.999` (`$4,112`) | API `1.000000` · **Pixel `R² = 0.999936`** | Solver `1.000000` · **Pixel `R² = 1.000000`** (`CV 0.13%`) |
| **Mitosis (5 daughters)** | `R² = 0.9995`, `~4.4×` | **Pixel `R² = 0.999836`** (**`4.391×`** expansion) | **Pixel `R² = 0.999944`** (**`4.397×`** expansion) |
| **Budget Liquid Fill** | `< 0.6 pp` area error, flat | **`0.0152 pp` max err** · **`0 px`** meniscus flatness | **`0.0000 pp` max err** · **`0 px`** meniscus flatness |
| **Yearly Poster (11 mo)** | `R² = 0.9988`, `CV 0.35%` | Static `0.999976` · Live drifting `0.9917` (`CV 0.87%`) | **Pixel `R² = 0.999987`** (`CV 0.03%`) |
| **Cleavage & Symmetry** | 1-frame `u = 0.357` · `1.90 s` | **`1 → 5`** (`+0.29%` delta) · `maxMirrorDiff = 0.0` | **`1 → 5`** (`-2.49%` delta) · `maxSymErr = 2.22e-16` |

---

## Quick Preview (Zero Build)

Open the standalone interactive WebGL2 & Canvas2D playground directly in your browser or via a local static server:

```bash
# macOS quick open
open examples/web/demo.html

# Or serve locally
python3 -m http.server 8000
# Visit http://localhost:8000/examples/web/demo.html
```

Useful URL flags for visual inspection and deterministic verification:
- `?mode=spent` | `?mode=mitosis` | `?mode=budget` | `?mode=yearly` — jump directly into any of the 4 chart modes
- `?demo=1` — play the full `10.017 s` mitosis & reverse-fusion showcase choreography loop (pair with `&clean=1` to hide the studio control bar)
- `?u=0.34` / `?u=0.37` — pin the master mitosis scalar right before (`1` fused 5-lobe blob) or after (`5` cleaved daughter cells) the `u = 0.357` cytokinesis split
- `?t=2.70` — freeze deterministically at any timestamp in the `10.017 s` timeline (`1.80` touch press, `2.70` cleavage, `8.50` fusion)
- `?renderer=canvas2d` — compare the software Canvas2D exact-SDF fallback against WebGL2 (`auto`)
- `?reduced-motion=1` — preview calm static cells (`0 pt` drift) with shortened crossfade transitions

---

## Installation (Antigravity Skill)

Clone directly into your **workspace skills directory** (project-scoped, recommended for team repos) or your **global skills directory** (available across all workspaces):

### Workspace Install (Project-Specific)

```bash
mkdir -p .agents/skills
git clone https://github.com/Rea1Felix/voronoi-cell-charts.git .agents/skills/voronoi-cell-charts
```

### Global Install (Machine-Local)

```bash
mkdir -p ~/.gemini/config/skills
git clone https://github.com/Rea1Felix/voronoi-cell-charts.git ~/.gemini/config/skills/voronoi-cell-charts
```

Because `SKILL.md` sits at the repository root and matches the folder name `voronoi-cell-charts`, Antigravity discovers it automatically on the next turn without extra setup.

---

## Repository Structure

```text
voronoi-cell-charts/
├── SKILL.md                                         # Antigravity skill entrypoint, 4-mode workflow & verified pitfalls
├── assets/
│   └── preview.gif                                  # Live clean-room WebGL2 preview rendered from examples/web/demo.html
├── references/
│   ├── geometry-shader-spec.md                      # Disk-clipped Laguerre math, SDF membrane/bevel, liquid bisection & kinematics
│   └── platform-pitfalls.md                         # WebGL2/React + Canvas2D/a11y & SwiftUI/Metal/lock-cache/Reduce Motion guides
├── examples/
│   ├── web/
│   │   ├── VoronoiCellCharts.tsx                    # Production SSR-safe React + TypeScript + WebGL2 + Canvas2D exact-SDF component
│   │   └── demo.html                                # Zero-build interactive WebGL2/Canvas2D 4-mode playground & debug harness
│   └── swiftui/
│       ├── CellChartsShader.metal                   # SwiftUI [[stitchable]] .colorEffect SDF shader & shared compute kernel
│       └── VoronoiCellChartsView.swift              # Production Swift 6 SwiftUI component, O(1) lock cache & pure-SwiftUI fallback
├── scripts/
│   └── verify_skill_examples.sh                     # Automated frontmatter, link, leak, Metal, Swift 6, TSX & demo.html verifier
├── LICENSE                                          # MIT License
└── README.md
```

Key documentation links:
- [Skill Entrypoint (`SKILL.md`)](./SKILL.md)
- [Geometry, Shader, Kinematics & Forensic Specification](./references/geometry-shader-spec.md)
- [Platform Implementation, Shader Caching & Accessibility Pitfalls](./references/platform-pitfalls.md)
- [React + WebGL2 Component (`VoronoiCellCharts.tsx`)](./examples/web/VoronoiCellCharts.tsx)
- [Interactive WebGL2 Playground (`demo.html`)](./examples/web/demo.html)
- [SwiftUI Metal Shader (`CellChartsShader.metal`)](./examples/swiftui/CellChartsShader.metal)
- [SwiftUI Swift 6 Component (`VoronoiCellChartsView.swift`)](./examples/swiftui/VoronoiCellChartsView.swift)

---

## Verification

Run the bundled validation script from the repository root:

```bash
./scripts/verify_skill_examples.sh
```

The script validates:
1. `SKILL.md` YAML frontmatter (`name: voronoi-cell-charts`), all relative Markdown links across `SKILL.md`, `README.md`, and `references/` (including `./assets/preview.gif`), and zero leaked local/ephemeral workspace paths or UUIDs.
2. Metal shader compilation (`xcrun metal -Wall -Wextra -Werror`) on `examples/swiftui/CellChartsShader.metal` for both **macOS** (`macosx`) and **iOS Simulator** (`iphonesimulator`) when Xcode Metal tools are installed.
3. Swift 6 strict typechecking (`-swift-version 6 -warnings-as-errors -parse-as-library -typecheck`) on `examples/swiftui/VoronoiCellChartsView.swift` for both **macOS 14+ (`arm64-apple-macosx14.0`)** and **iOS 17+ Simulator (`arm64-apple-ios17.0-simulator`)**.
4. Strict TypeScript checking (`--strict --noUnusedLocals --noUnusedParameters --noEmit`) on `examples/web/VoronoiCellCharts.tsx` when `tsc` and `@types/react` are available.
5. Structural accessibility/debug markers and inline JavaScript syntax (`node --check`) on `examples/web/demo.html`.

---

## License

MIT License — Copyright (c) 2026 [Rea1Felix](https://github.com/Rea1Felix). See [LICENSE](./LICENSE).
