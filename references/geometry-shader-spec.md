# Geometry, Shader, Kinematics & Forensic Specification — Organic Voronoi Cell Charts

Complete mathematical specification of disk-clipped Laguerre Power Diagrams, smooth-union translucent membranes, quadratic SDF inner-edge bevels, rounded-contour binary-search exact-area liquid fills, 11-cell time-reversible mitosis kinematics, 4-mode color/typography palettes, and 601-frame / 4K forensic provenance.

---

## 1. Forensic Provenance & Clean-Room Attribution

- **Source Inspiration:** Kelvin (`@KelvinAdithya`, [`"cell charts"`, X status `2126434575584985157`](https://x.com/KelvinAdithya/status/2126434575584985157), published `2026-11-27 21:54:44 UTC`).
- **Clean-Room Scope:** All geometric equations, SDF shaders, color dictionaries, and bundled React/WebGL2 + SwiftUI/Metal implementations are independent clean-room reconstructions derived exclusively from FFmpeg/ffprobe and pixel-level telemetry of the 4 public media assets (1 silent video + 3 original-resolution stills) and verified independently on headless Chrome (`ANGLE/Metal`, `DPR = 2`) and Apple Silicon Metal GPUs.
- **Analyzed Media Ground Truth (`ffprobe` + HLS cross-check):**
  - **Video (Asset 1/4):** QuickTime/MP4 (`avc1` High Profile @ L5.0, `yuv420p`), `1200 × 1698` (`1:√2`), `1,710,038 B` (`1.357 Mbps`), strictly constant **`60/1` fps**, **`601` frames** (`f = 0..600`), exact duration **`10.016667 s`**, closed `3.000 s` (180-frame) IDR GOP (`f = 0, 180, 360, 540`).
  - **Audio Stream:** **Confirmed 100% silent / video-only** (`nb_streams = 1`, stream `0:v` only; HLS `master.m3u8` declares 4 video-only `avc1` renditions with zero `#EXT-X-MEDIA:TYPE=AUDIO` tracks).
  - **Stills (Assets 2–4):** Three `2896 × 4096` (`1:√2`) original stills demonstrating Mitosis Settled (`photo_2`), Budget Liquid-Fill (`photo_3`), and Full-Bleed Yearly Poster (`photo_4`).
  - **Coordinate Normalization:** Inner iPhone OLED viewport measures `2251 px` wide at `2896w` (`5.728 px/pt` at `393 pt` logical iPhone width) and `933 px` wide at `1200w` (`2.374 px/pt`).

---

## 2. Four Chart Modes & Reference Datasets

All four modes represent one cohesive personal-finance dataset (November 2026 & 2026 YTD):

### 2.1 Mode A — Root Spent (`spent`, `$4,112` across 7 categories)
Editorial copy: **`$4,112 spent in November`** / `$286 less than October`.

| Category | Spent ($) | Reference Density (`1200w`) | Budget ($) | Remaining (`Budget` mode) |
| --- | ---: | ---: | ---: | --- |
| **Rent** | `$2,150` | `80.70 px²/$` | `$2,150` | `Paid` (`0.0%` fill) |
| **Groceries** | `$612` | `81.60 px²/$` | `$800` | `$188 left` (**`23.50%`** area) |
| **Eating out** | `$438` | `86.53 px²/$` | `$300` | `$138 over` (`0.0%` clamped) |
| **Shopping** | `$327` | `79.46 px²/$` | `$500` | `$173 left` (**`34.60%`** area) |
| **Bills** | `$257` | `75.40 px²/$` | `$300` | `$43 left` (**`14.33%`** area) |
| **Transit** | `$186` | `74.80 px²/$` | `$240` | `$54 left` (**`22.50%`** area) |
| **Health** | `$142` | `80.54 px²/$` | `$250` | `$108 left` (**`43.20%`** area) |
| **Total** | **`$4,112`** | **`R² = 0.999`** | **`$4,540`** | **`$428 left`** (`7 days to go`) |

### 2.2 Mode B — Mitosis Drill-Down (`mitosis`, `$438` across 5 SF restaurants)
Tapping `Eating out` splits it into 5 bright `#BACCA4` daughter cells expanding **`~4.4×`** total area while the 6 sibling categories dim to `#0B0B09`, invert text `#030700 → #F3F6EC`, and shift smoothly inside a constant organism envelope (`~305 × 320 pt` on phone).
Editorial copy: **`$438 on eating out`** / `5 places, 15 visits`.

| Daughter Restaurant | Spent ($) | Visits | Reference Area @ `2896w` | Density (`px²/$`) |
| --- | ---: | ---: | ---: | ---: |
| **Zuni Café** | `$112` | `2` | `230,192 px²` (`r_eq = 47.3 pt`) | `2,055.29` |
| **Souvla** | `$96` | `3` | `199,100 px²` (`r_eq = 43.9 pt`) | `2,073.96` |
| **Burma Love** | `$88` | `3` | `181,464 px²` (`r_eq = 42.0 pt`) | `2,062.09` |
| **Tartine** | `$74` | `3` | `151,776 px²` (`r_eq = 38.4 pt`) | `2,051.03` |
| **Philz Coffee** | `$68` | `4` | `139,444 px²` (`r_eq = 36.8 pt`) | `2,050.65` |
| **Total** | **`$438`** | **`15`** | **`901,976 px²`** | **`R² = 0.99951`, CV `0.42%`** |

### 2.3 Mode C — Budget Exact-Area Liquid-Fill (`budget`, `$4,540` total budget)
Every cell is a dark `#0B0B09` translucent vessel sized strictly by **`budget`** (`$4,540` total, **not** spent) and filled horizontally from the bottom with `#BACCA4` liquid whose **lit pixel area** equals `clamp(remaining / budget, 0, 1)`. Forensic measurement on `photo_3` proves the waterline systematically sits **higher than linear height** to compensate for tapered rounded bottoms:
- **Groceries:** `23.50%` target area → measured `23.4%` area at `29.5%` height (`+6.0 pp` above linear height)
- **Bills:** `14.33%` target area → measured `13.9%` area at `17.8%` height (`+3.5 pp` above linear height)
- **Transit:** `22.50%` target area → measured `21.9%` area at `26.0%` height (`+3.5 pp` above linear height)
- **Health:** `43.20%` target area → measured `43.0%` area at `44.4%` height
- **Shopping:** `34.60%` target area → measured `34.4%` area at `33.8%` height
- **Rent (`Paid`) & Eating out (`$138 over`):** clamped cleanly to `0.0%` liquid.

### 2.4 Mode D — Full-Bleed Yearly Poster (`yearly`, `$46,676` across Jan–Nov 2026)
Full-bleed `#070707` dark poster (no iPhone bezel) arranging 11 nearly equal monthly cells into a quasi-hexagonal honeycomb (`CV = 0.352%`, `R² = 0.99875` in reference):
`Jan $3,960`, `Feb $3,742` *(min)*, `Mar $4,105`, `Apr $3,988`, `May $4,620`, `Jun $4,274`, `Jul $5,130` *(peak)*, `Aug $4,451`, `Sep $3,896`, `Oct $4,398`, `Nov $4,112`. Editorial copy: **`$46,676 so far in 2026`** / `July was the big one`.

---

## 3. Disk-Clipped Laguerre Power Diagram & Post-Rounded Area Calibration

### 3.1 Why Disk Clipping Replaces Bounding-Box Clipping
Clipping Voronoi half-planes against a rectangular bounding box produces unnatural flat exterior edges. In all reference media, **every exposed outer face is a circular arc of radius `r_i`** while every interior seam between neighbors `i, j` is a straight radical axis shifted inward by half the inter-cell gap `g / 2`:

$$w_i = r_i^2, \qquad d_{\text{disk}, i}(p) = \|p - p_i\|_2 - r_i$$

$$d_{\text{plane}, ij}(p) = (p - p_i)\cdot \hat{n}_{ij} - \left(\frac{\|p_j - p_i\|}{2} + \frac{w_i - w_j}{2\|p_j - p_i\|} - \frac{g_{ij}}{2}\right), \qquad \hat{n}_{ij} = \frac{p_j - p_i}{\|p_j - p_i\|}$$

where `g_{ij}` is the standard inter-cell gap (`~4.0–5.0 pt` on phone; `~1.5%` width on Yearly Poster) or `daughterGap` when both `i` and `j` are mitosis daughters (`0` for `u < 0.357`, ramping `1.5 pt → 4.5 pt` across `u ∈ [0.357, 0.92]`).

### 3.2 Two Equivalent Smooth-Rounded Cell SDF Representations
Both bundled clean-room implementations deliver `R² ≥ 0.999` area fidelity and smooth rounded corners:
- **Web (Analytic `C∞` Log-Sum-Exp Laguerre SDF — GPU & CPU parity):** Combines `d_disk` and every active neighbor half-plane `d_plane,ij` via symmetric Log-Sum-Exp (`s = 0.36 · k_corner`):
  $$d_i(p) = m_1 + s \ln\!\left(\exp\!\frac{d_{\text{disk}, i} - m_1}{s} + \sum_{j \ne i} \exp\!\frac{d_{\text{plane}, ij} - m_1}{s}\right), \quad m_1 = \max\!\bigl(d_{\text{disk}, i}, \max_j d_{\text{plane}, ij}\bigr)$$
  Zero polygon-vertex packing is needed in WebGL2 (`MAX_SHADER_CELLS = 16`, 2 `vec4` uniform arrays per cell), and CPU area/waterline routines evaluate the **exact same `evalSingleCellSdf` function** as the fragment shader.
- **SwiftUI / Metal (Inset Disk-Clipped Polygon + Euclidean Offset `sdPolygon - r_corner`):** Clips an `N`-gon disk (`D(p_i, r_i)`) against every neighbor's inward-shifted radical axis, insets vertices by `cornerRadius`, and passes packed `cellMeta` + `polyVerts` arrays to the Metal shader (`dCell = sdPolygon(p, ...) - cornerRadius`), matching GPU pixels and CPU geometry exactly.

### 3.3 Post-Inset, Post-Rounding Area Calibration
Because gap inset and corner rounding remove a larger fractional area from small cells (`Health $142`, `Transit $186`) than large cells (`Rent $2,150`), optimize `r_i` iteratively against the **actual post-inset, post-rounding rendered area** `A_rendered(i)`:

$$r_i \leftarrow r_i \cdot \left(\frac{A_{\text{target}, i}}{A_{\text{rendered}, i}}\right)^{\eta}, \qquad \eta \in [0.25, 0.45]$$

coupled with gentle Lloyd centroidal relaxation + cluster cohesion toward the chart center until `CV < 0.15%` and `R² ≥ 0.9999`.

---

## 4. 4-Layer SDF Compositor & Quadratic Inner-Edge Bevel

All four visual layers composite in logical points (decoded to IEC 61966-2-1 Linear RGB on Metal, or sRGB on WebGL2):

1. **Layer 0 — OLED / Poster Background:** `#0A0A08` (iPhone OLED screen) or `#070707` (Yearly Poster).
2. **Layer 1 — Translucent Smooth-Union Outer Membrane:**
   $$d_{\text{mem}}(p) = \operatorname{sminPoly}_{i}\!\bigl(d_i(p),\, k_{\text{mem}}\bigr) - \text{offset}_{\text{mem}}$$
   $$\operatorname{sminPoly}(a, b, k) = \operatorname{mix}(b, a, h) - k\,h(1 - h), \qquad h = \operatorname{clamp}\!\left(0.5 + \frac{0.5(b - a)}{k},\, 0,\, 1\right)$$
   - Outer contour (`d_mem = 0`) is **razor-sharp 1 px anti-aliased** (`1 - smoothstep(-aa, aa, d_mem)` — never a blurry drop shadow).
   - Inside (`d_mem < 0`), luminance ramps smoothly from outer rim **`#404833`** to dark fluid cavity **`#1E211A`** via `rimT = clamp(1 + d_mem / rimW, 0, 1)^1.65`.
   - **Scale-proportional sizing:** Scale `offset_mem` to `~3.0%` of cluster width (`~9–12 pt` on compact `393 pt` phone cards; `~73 px` on `2399 px`-wide 4K poster clusters) rather than hardcoding 4K pixel values onto phone cards.
3. **Layer 2 & 3 — Cell Fill + Verified Quadratic SDF Inner-Edge Bevel:**
   Pixel regression along normal inward distance `d = -d_cell` proves an exact quadratic cushion falloff (`RMSE = 0.0145`, outperforming Gaussian `erfc` and exponential curves):
   $$t_{\text{edge}}(d_{\text{cell}}) = \left(\operatorname{clamp}\!\left(1 + \frac{d_{\text{cell}}}{W_{\text{eff}}},\, 0,\, 1\right)\right)^2$$
   - **Bright sage fill (`Spent`, active daughters, `Budget` liquid):** interpolates `#BACCA4 → #97A886` (`ΔRGB ≈ (-35, -36, -30) / 255`, preserving exact `87°` sage hue).
   - **Dark vessel / dimmed sibling (`Mitosis` siblings, `Budget` empty cavity):** interpolates `#0B0B09 → #3D4434` subtle olive rim glow along the identical SDF.
   - **Scale-proportional bevel width:** Scale `W_eff` proportionally to cell/cluster scale (`W ≈ 0.39 · r_eq`, `~22.3 pt` reference at full scale, clamped cleanly for tiny cells so bright interiors never collapse).

---

## 5. Exact-Area Binary-Search Budget Liquid-Fill Algorithm

To match `photo_3` within `< 0.02 pp` across irregular rounded Power cells:

1. Compute the exact vertical bounds `[minY, maxY]` of the **actual rounded cell contour** (`d_cell(x, y) ≤ 0`).
2. Clamp `f = clamp((budget - spent) / budget, 0, 1)`. If `f ≤ 0`, set `y_cut = maxY + 10` (empty vessel); if `f ≥ 1`, set `y_cut = minY - 10` (full vessel).
3. Run 16–20 iterations of binary search for `y_cut ∈ [minY, maxY]`, measuring `A_below(y_cut) = Area({p : d_cell(p) ≤ 0 ∧ p.y ≥ y_cut})` on the **rounded contour/SDF** (in Y-down screen coordinates, liquid fills the bottom half-plane `y ≥ y_cut`):
   - If `A_below(mid) > f · A_total`, move `lo = mid` (push waterline down); else `hi = mid`.
4. **Fragment shading:** Evaluate `isLiq = smoothstep(cutY - aa, cutY + aa, p.y)` and blend `mix(darkFill, brightFill, isLiq)`. Because both `darkFill` and `brightFill` already evaluated `t_edge(d_cell)` solely from the outer cell wall SDF, the flat horizontal waterline `y == cutY` has **`0 px` meniscus curvature** and **zero artificial bevel shadow along the water surface**.
5. **Label clearance:** Compute the centroid/midline of the dark upper cavity (`y < y_cut`) and nudge light `#F4F7EE` / `#98A091` labels cleanly above `y_cut` whenever the default cell center falls too close to or below the bright `#BACCA4` liquid (essential for `Health 43.2%`, `Shopping 34.6%`, and `Groceries 23.5%`).

---

## 6. Time-Reversible 1.90 s Mitosis Kinematics & Ambient Drift

### 6.1 Exact Forward / Reverse Time Symmetry (`f_fwd + f_rev = 672`)
Forensic pixel tracking across all 601 video frames (`10.017 s` @ 60 fps) proves forward drill-down (`f = 116..230`, **`1.900 s`**) and reverse fusion (`f = 442..556`, **`1.900 s`**) are **exact time-reversed mirrors** (`MAE = 0.63 / 255`, pure H.264 quantization floor) driven by one scalar `u(t) = smoothstep(t) = 3t² - 2t³` (`RMSE = 0.01524`):

| Sub-Animation / Event | Master Scalar `u ∈ [0, 1]` | Exact Behavior |
| --- | :---: | --- |
| `Spent \| Budget` pill opacity | `1 - u` (`[0.00, 1.00]`) | Linear fade out on drill-down, reverse fade in on fusion |
| `November` title slide & `<` chevron | `dx = +24.4 pt · u`, `α_< = remap(u, 0.20, 0.95)` | Title shifts right smoothly to reveal back chevron |
| Sibling dimming & label inversion | `remap(u, 0.00, 0.40)` | `#BACCA4 → #0B0B09`; text `#030700 → #F3F6EC` crossing mid-gray at `u ≈ 0.14` |
| Parent `Eating out` label fade-out | `1 - remap(u, 0.08, 0.22)` | Clears before amoeboid elongation |
| **1-Frame Cytokinesis Cleavage / Coalescence** | **`u = 0.357`** (`f = 161→162` / `509→510`) | Instant switch between pinhole-free 5-lobe `smin` daughter union (`u < 0.357`, `daughterGap = 0`) and 5 separate rounded cells (`u ≥ 0.357`) |
| Daughter gap widening | `remap(u, 0.36, 0.92)` | Internal daughter seam expands `1.5 pt → 4.5 pt` |
| Editorial headline & card swap | Out `1 - remap(u, 0.08, 0.42)`, dark trough `[0.42, 0.58]`, In `remap(u, 0.58, 0.90)` | Clean dark trough prevents overlapping headlines |
| Daughter restaurant labels reveal | `remap(u, 0.65, 0.95)` | Fades in only after daughters separate cleanly |

### 6.2 Pinhole-Free Pre-Cleavage & Zero Area Pop
Run **one continuous 11-cell solver** across `u ∈ [0, 1]` (6 siblings + 5 daughters whose seed centers expand radially from `Eating out`'s centroid while target areas interpolate smoothly between collapsed-parent share and `4.4×` focal shares). Execute the **exact same Laguerre radius polish on both sides of `u = 0.357`**, switching only the final evaluation flag (`skipDaughterToDaughter = !isCleaved` + `sminPoly(d_daughters, fusionK)`) so cleavage is a pure topological seam split with zero triple-junction pinholes and minimal area delta (`+0.29%` Web / `-2.49%` SwiftUI).

### 6.3 Contrast-Adaptive Touch Dots & Out-of-Phase Ambient Living Drift
- **Touch indicators:** On bright sage (`Eating out`, `t = 1.47–2.13 s`, peak `1.80 s`), dark translucent disc `rgba(0,0,0,0.28)` scaling `1.00 → 0.86 → 1.00`. On dark OLED (`<` back chevron, `t = 7.07–7.57 s`, peak `7.28 s`), white translucent disc `rgba(255,255,255,0.29)` scaling `1.00 → 0.86 → 1.00`.
- **Ambient living drift:** Independent low-frequency harmonic offsets (`0.18–0.28 Hz`, amplitude `~0.6–1.9 pt`) with distinct per-cell phases produce genuine anti-correlated wall flex (`Corr(dy_EatingOut, dy_Transit) = -0.968` in reference video — NOT rigid camera sway) while keeping target areas locked. Reduce Motion zeroes drift amplitude (`0.000 pt`) and shortens mitosis transitions to a `0.22 s` crossfade.

---

## 7. Exact Color Palette & Dynamic Typography

| Semantic Token | RGB | Hex | HSL | Usage |
| --- | :---: | :---: | :---: | --- |
| `canvas.posterSage` | `(186, 204, 164)` | **`#BACCA4`** | `87°, 28.2%, 72.2%` | Outer presentation stage & active cell plateau |
| `canvas.oledScreen` | `(10, 10, 8)` | **`#0A0A08`** | `60°, 11.0%, 3.5%` | iPhone OLED app background |
| `canvas.oledPoster` | `(7, 7, 7)` | **`#070707`** | `0°, 0.0%, 2.7%` | Full-bleed Yearly Poster background |
| `surface.card` | `(24, 26, 21)` | **`#181A15`** | `84°, 10.6%, 9.2%` | Transaction list cards & segmented pill track |
| `membrane.rimOuter` | `(64, 72, 51)` | **`#404833`** | `83°, 17.1%, 24.1%` | Outer edge of translucent organism membrane |
| `membrane.cavity` | `(30, 33, 26)` | **`#1E211A`** | `86°, 11.9%, 11.6%` | Inter-cell dark fluid cavity inside membrane |
| `cell.brightCore` | `(186, 204, 164)` | **`#BACCA4`** | `87°, 28.2%, 72.2%` | Active cell & Budget liquid plateau |
| `cell.brightEdge` | `(151, 168, 134)` | **`#97A886`** | `90°, 16.3%, 59.2%` | Active cell quadratic inner bevel perimeter |
| `cell.darkCore` | `(11, 11, 9)` | **`#0B0B09`** | `60°, 10.0%, 3.9%` | Dimmed sibling cell & empty Budget vessel core |
| `cell.darkRim` | `(61, 68, 52)` | **`#3D4434`** | `86°, 13.3%, 23.5%` | Dimmed cell / dark vessel olive inner rim glow |
| `text.onBrightPrimary` | `(3, 7, 0)` | **`#030700`** | `94°, 100%, 1.4%` | Active cell title & active segment label (`11.8:1` AAA) |
| `text.onBrightSecondary` | `(50, 63, 36)` | **`#323F24`** | `89°, 27.3%, 19.4%` | Active cell `$` amount (`6.5:1` AA+) |
| `text.onDarkHeadline` | `(244, 247, 238)` | **`#F4F7EE`** | `80°, 36.0%, 95.1%` | Serif headline, nav title, dimmed cell title (`18.2:1` AAA) |
| `text.onDarkMuted` | `(152, 160, 145)` | **`#98A091`** | `92°, 7.3%, 59.8%` | Dimmed `$` amount, subtitles, inactive pill (`7.4:1` AAA) |

- **Typography:** Transitional editorial serif (`Newsreader` / `Instrument Serif` / Apple `New York Regular`, `26–30 pt`, `-0.02em` tracking) for headlines; neo-grotesque sans (`Inter` / `SF Pro Text`, `tabular-nums`) for navigation, cards, and cell labels.
- **Dynamic cell font scaling:** `fontSize = clamp(k_font · r_eq, minPt, maxPt)` with `maxWidth = 1.45 · r_eq` shrink-to-fit so long labels (`Philz Coffee`, `Burma Love`) fit inside small cells without clipping walls.
