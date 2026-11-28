#include <metal_stdlib>
using namespace metal;

namespace CellCharts {

// Verified sRGB color palette from forensic analysis (analysis.md §4.2)
constant float3 kBrightCoreSrgb  = float3(186.0f, 204.0f, 164.0f) / 255.0f; // #BACCA4 (hue 87 deg)
constant float3 kBrightEdgeSrgb  = float3(151.0f, 168.0f, 134.0f) / 255.0f; // #97A886
constant float3 kDarkCoreSrgb    = float3(11.0f,  11.0f,  9.0f)   / 255.0f; // #0B0B09
constant float3 kDarkRimSrgb     = float3(61.0f,  68.0f,  52.0f)  / 255.0f; // #3D4434
constant float3 kMemCavitySrgb   = float3(30.0f,  33.0f,  26.0f)  / 255.0f; // #1E211A
constant float3 kMemRimSrgb      = float3(64.0f,  72.0f,  51.0f)  / 255.0f; // #404833

constant int kCellStride = 12;
constant int kMaxCells   = 24;

// Exact IEC 61966-2-1 sRGB -> Linear transfer function
inline float srgbToLinearChannel(float c) {
    float x = clamp(c, 0.0f, 1.0f);
    return (x <= 0.04045f) ? (x / 12.92f) : pow((x + 0.055f) / 1.055f, 2.4f);
}

inline float3 srgbToLinear(float3 srgb) {
    return float3(
        srgbToLinearChannel(srgb.r),
        srgbToLinearChannel(srgb.g),
        srgbToLinearChannel(srgb.b)
    );
}

// Exact IEC 61966-2-1 Linear -> sRGB transfer function
inline float linearToSrgbChannel(float c) {
    float x = clamp(c, 0.0f, 1.0f);
    return (x <= 0.0031308f) ? (x * 12.92f) : (1.055f * pow(x, 1.0f / 2.4f) - 0.055f);
}

inline float3 linearToSrgb(float3 lin) {
    return float3(
        linearToSrgbChannel(lin.r),
        linearToSrgbChannel(lin.g),
        linearToSrgbChannel(lin.b)
    );
}

// Polynomial smooth minimum for organic outer membrane & pre-cleavage daughter fusion
inline float sminPoly(float a, float b, float k) {
    if (k <= 1e-4f) {
        return min(a, b);
    }
    float h = clamp(0.5f + 0.5f * (b - a) / k, 0.0f, 1.0f);
    return mix(b, a, h) - k * h * (1.0f - h);
}

// Exact Euclidean signed distance to a closed 2D polygon (negative inside, positive outside)
inline float sdPolygon(
    float2 p,
    device const float *verts,
    int startPair,
    int vertCount,
    int polyVertsCount
) {
    if (vertCount < 3) {
        return 1e5f;
    }
    int base = startPair * 2;
    if (base < 0 || base + vertCount * 2 > polyVertsCount) {
        return 1e5f;
    }

    int lastIdx = base + (vertCount - 1) * 2;
    float2 vPrev = float2(verts[lastIdx], verts[lastIdx + 1]);
    float2 diff0 = p - vPrev;
    float d2 = dot(diff0, diff0);
    float s = 1.0f;

    for (int i = 0; i < vertCount; ++i) {
        int idx = base + i * 2;
        float2 vCurr = float2(verts[idx], verts[idx + 1]);
        float2 e = vPrev - vCurr;
        float2 w = p - vCurr;
        float ee = dot(e, e);
        float t = (ee > 1e-8f) ? clamp(dot(w, e) / ee, 0.0f, 1.0f) : 0.0f;
        float2 b = w - e * t;
        d2 = min(d2, dot(b, b));

        bool c0 = (p.y >= vCurr.y);
        bool c1 = (p.y < vPrev.y);
        bool c2 = (e.x * w.y > e.y * w.x);
        if ((c0 && c1 && c2) || (!c0 && !c1 && !c2)) {
            s = -s;
        }
        vPrev = vCurr;
    }

    return s * sqrt(max(d2, 0.0f));
}

// Core 4-layer Organic Voronoi Cell Chart evaluator returning linear RGB
inline float3 evaluateCellChartsLinear(
    float2 position,
    float4 params0,
    float4 params1,
    float4 params2,
    float4 touchGeom,
    device const float *cellMeta,
    int cellMetaCount,
    device const float *polyVerts,
    int polyVertsCount
) {
    int rawCount = int(params0.x + 0.5f);
    int maxByBuf = cellMetaCount / kCellStride;
    int cellCount = clamp(min(rawCount, maxByBuf), 0, kMaxCells);

    float bevelWidth      = max(params0.y, 1.0f);
    float membraneOffset  = max(params0.z, 1.0f);
    float membraneSmoothK = max(params0.w, 0.0f);

    bool  cleavageActive  = (params1.x >= 0.5f);
    float fusionSmoothK   = max(params1.y, 0.0f);
    float aa              = max(params1.z, 0.25f);
    float3 bgSrgb         = float3(params1.w, params2.x, params2.y);

    bool  touchActive     = (params2.z >= 0.5f);
    float touchAlpha      = clamp(params2.w, 0.0f, 1.0f);

    float dMem = 1e5f;
    bool hasMem = false;

    float bestD = 1e5f;
    float bestLitFactor = 1.0f;
    float bestLiquidCutY = -1e5f;
    float bestIsLiquidMode = 0.0f;
    float bestEdgeScale = 1.0f;

    float dFusedDaughters = 1e5f;
    bool hasFusedDaughter = false;
    float fusedLitFactor = 1.0f;
    float fusedEdgeScale = 1.0f;

    float cullPad = membraneOffset + membraneSmoothK + fusionSmoothK + 12.0f;

    for (int i = 0; i < cellCount; ++i) {
        int off = i * kCellStride;
        float2 center      = float2(cellMeta[off + 0], cellMeta[off + 1]);
        float boundRadius  = cellMeta[off + 2];
        float cornerRadius = cellMeta[off + 3];
        int vertStart      = int(cellMeta[off + 4] + 0.5f);
        int vertCount      = int(cellMeta[off + 5] + 0.5f);
        float litFactor    = cellMeta[off + 6];
        float liquidCutY   = cellMeta[off + 7];
        float isLiquidMode = cellMeta[off + 8];
        float isDaughter   = cellMeta[off + 9];
        float edgeScale    = max(cellMeta[off + 10], 0.35f);

        float distCenter = length(position - center);
        float dCell;
        if (distCenter > boundRadius + cullPad) {
            dCell = distCenter - boundRadius;
        } else {
            dCell = sdPolygon(position, polyVerts, vertStart, vertCount, polyVertsCount) - cornerRadius;
        }

        if (!cleavageActive && isDaughter >= 0.5f) {
            if (!hasFusedDaughter) {
                dFusedDaughters = dCell;
                hasFusedDaughter = true;
            } else {
                dFusedDaughters = sminPoly(dFusedDaughters, dCell, fusionSmoothK);
            }
            fusedLitFactor = litFactor;
            fusedEdgeScale = edgeScale;
        } else {
            dMem = hasMem ? sminPoly(dMem, dCell, membraneSmoothK) : dCell;
            hasMem = true;

            if (dCell < bestD) {
                bestD = dCell;
                bestLitFactor = litFactor;
                bestLiquidCutY = liquidCutY;
                bestIsLiquidMode = isLiquidMode;
                bestEdgeScale = edgeScale;
            }
        }
    }

    // Fold unified 5-lobe pre-cleavage daughter blob into outer membrane and active cell test
    if (!cleavageActive && hasFusedDaughter) {
        dMem = hasMem ? sminPoly(dMem, dFusedDaughters, membraneSmoothK) : dFusedDaughters;
        hasMem = true;

        if (dFusedDaughters < bestD) {
            bestD = dFusedDaughters;
            bestLitFactor = fusedLitFactor;
            bestLiquidCutY = -1e5f;
            bestIsLiquidMode = 0.0f;
            bestEdgeScale = fusedEdgeScale;
        }
    }

    // Layer 0: OLED / Poster background in linear space
    float3 linColor = srgbToLinear(bgSrgb);

    // Layer 2: Translucent outer biological membrane (#1E211A cavity + #404833 inward rim glow)
    if (hasMem) {
        float dMemEdge = dMem - membraneOffset;
        float memAlpha = 1.0f - smoothstep(-aa, aa, dMemEdge);
        if (memAlpha > 0.0005f) {
            float rimRamp = clamp(1.0f + dMemEdge / max(membraneOffset * 0.92f, 1.0f), 0.0f, 1.0f);
            float rimT = pow(rimRamp, 1.65f);
            float3 memSrgb = mix(kMemCavitySrgb, kMemRimSrgb, rimT);
            linColor = mix(linColor, srgbToLinear(memSrgb), memAlpha);
        }
    }

    // Layer 3 & 4: Per-cell fill (solid / dimmed / area-exact horizontal liquid)
    //              + verified quadratic SDF inner-edge bevel (1 - d/W)^2
    if (cellCount > 0) {
        float cellAlpha = 1.0f - smoothstep(-aa, aa, bestD);
        if (cellAlpha > 0.0005f) {
            float wEff = max(bevelWidth * bestEdgeScale, 1.0f);
            float edgeLinear = clamp(1.0f + bestD / wEff, 0.0f, 1.0f);
            float edgeQuad = edgeLinear * edgeLinear;

            // Bright sage cell & liquid: #BACCA4 plateau -> #97A886 perimeter (hue 87 deg)
            float3 brightSrgb = mix(kBrightCoreSrgb, kBrightEdgeSrgb, edgeQuad);

            // Dark vessel / dimmed sibling: #0B0B09 core -> #3D4434 subtle olive inner rim
            float darkLinear = clamp(1.0f + bestD / max(wEff * 0.95f, 1.0f), 0.0f, 1.0f);
            float darkQuad = darkLinear * darkLinear;
            float3 darkSrgb = mix(kDarkCoreSrgb, kDarkRimSrgb, darkQuad * 0.92f);

            float litMask;
            if (bestIsLiquidMode >= 0.5f) {
                // Razor-sharp horizontal waterline (zero meniscus curve, post-clip cell bevel)
                litMask = smoothstep(bestLiquidCutY - aa * 0.65f, bestLiquidCutY + aa * 0.65f, position.y);
            } else {
                litMask = clamp(bestLitFactor, 0.0f, 1.0f);
            }

            float3 cellSrgb = mix(darkSrgb, brightSrgb, litMask);
            linColor = mix(linColor, srgbToLinear(cellSrgb), cellAlpha);
        }
    }

    // Optional contrast-adaptive synthetic touch indicator dot
    if (touchActive && touchAlpha > 0.001f) {
        float2 touchCenter = touchGeom.xy;
        float touchRadius  = max(touchGeom.z, 1.0f);
        float dTouch = length(position - touchCenter) - touchRadius;
        float touchMask = (1.0f - smoothstep(-aa, aa, dTouch)) * touchAlpha;
        float3 touchLin = (touchGeom.w >= 0.5f) ? float3(1.0f) : float3(0.0f);
        linColor = mix(linColor, touchLin, touchMask);
    }

    return linColor;
}

} // namespace CellCharts

// Production SwiftUI [[stitchable]] colorEffect fragment shader.
// Composites physically in Linear RGB (via exact IEC 61966-2-1 sRGB->Linear) and encodes
// back to exact IEC sRGB premultiplied half4 matching SwiftUI's sRGB colorEffect pipeline.
[[stitchable]] half4 cellChartsSDF(
    float2 position,
    half4 currentColor,
    float4 params0,
    float4 params1,
    float4 params2,
    float4 touchGeom,
    device const float *cellMeta,
    int cellMetaCount,
    device const float *polyVerts,
    int polyVertsCount
) {
    float alpha = clamp(float(currentColor.a), 0.0f, 1.0f);
    if (alpha <= 1e-4f) {
        return half4(0.0h);
    }

    float3 linColor = CellCharts::evaluateCellChartsLinear(
        position,
        params0,
        params1,
        params2,
        touchGeom,
        cellMeta,
        cellMetaCount,
        polyVerts,
        polyVertsCount
    );

    float3 srgbColor = CellCharts::linearToSrgb(linColor);

    // Premultiplied IEC sRGB output
    return half4(half3(srgbColor * alpha), half(alpha));
}

// Standalone compute verification entry point sharing the exact same SDF evaluator.
// Encodes linear RGB back to exact IEC sRGB in RGBA8/float4 output for automated pixel tests.
struct CellChartsVerifyUniforms {
    float4 params0;
    float4 params1;
    float4 params2;
    float4 touchGeom;
    uint2  dimensions;
    int    cellMetaCount;
    int    polyVertsCount;
};

kernel void cellChartsVerifyKernel(
    constant CellChartsVerifyUniforms &u [[buffer(0)]],
    device const float *cellMeta         [[buffer(1)]],
    device const float *polyVerts        [[buffer(2)]],
    device float4 *outSrgbPixels         [[buffer(3)]],
    uint2 gid                            [[thread_position_in_grid]]
) {
    if (gid.x >= u.dimensions.x || gid.y >= u.dimensions.y) {
        return;
    }

    float2 pos = float2(float(gid.x) + 0.5f, float(gid.y) + 0.5f);
    float3 lin = CellCharts::evaluateCellChartsLinear(
        pos,
        u.params0,
        u.params1,
        u.params2,
        u.touchGeom,
        cellMeta,
        u.cellMetaCount,
        polyVerts,
        u.polyVertsCount
    );
    float3 srgb = CellCharts::linearToSrgb(lin);
    uint idx = gid.y * u.dimensions.x + gid.x;
    outSrgbPixels[idx] = float4(srgb, 1.0f);
}
