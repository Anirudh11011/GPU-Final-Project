#!/usr/bin/env python3
"""Generate benchmark SVG charts without third-party dependencies.

Reads images/results/results_combined.csv and writes SVG charts into Documentation.
"""

from __future__ import annotations

import csv
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATA_FILE = ROOT / "images" / "results" / "results_combined.csv"
OUT_DIR = ROOT / "Documentation"

VERSION_ORDER = ["Serial", "OpenMP", "CUDA naive", "CUDA optimized"]
VERSION_COLORS = {
    "Serial": "#4C566A",
    "OpenMP": "#2E86AB",
    "CUDA naive": "#F18F01",
    "CUDA optimized": "#C73E1D",
}


def read_rows() -> list[dict[str, str]]:
    rows: list[dict[str, str]] = []
    with DATA_FILE.open("r", newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            if row.get("Version") == "MPI":
                continue
            if row.get("Speedup") == "N/A":
                continue
            rows.append(row)
    return rows


def to_float(val: str) -> float:
    try:
        return float(val)
    except ValueError:
        return 0.0


def collect_speedups(rows: list[dict[str, str]], flt: str, approach: str) -> dict[str, dict[str, float]]:
    grouped: dict[str, dict[str, float]] = {"Small": {}, "Large": {}}
    for row in rows:
        if row["Filter"] != flt or row["Approach"] != approach:
            continue
        version = row["Version"]
        sample = row["Sample"]
        grouped[sample][version] = to_float(row["Speedup"])
    return grouped


def svg_bar_chart(
    title: str,
    subtitle: str,
    grouped: dict[str, dict[str, float]],
    out_file: Path,
) -> None:
    width = 1180
    height = 700
    margin_left = 90
    margin_right = 30
    margin_top = 95
    margin_bottom = 140

    chart_w = width - margin_left - margin_right
    chart_h = height - margin_top - margin_bottom

    samples = ["Small", "Large"]
    versions = VERSION_ORDER

    max_val = 1.0
    for s in samples:
        for v in versions:
            max_val = max(max_val, grouped.get(s, {}).get(v, 0.0))
    max_val *= 1.15

    group_gap = 120
    total_gap = group_gap * (len(samples) - 1)
    group_w = (chart_w - total_gap) / len(samples)
    inner_gap = 20
    bar_w = (group_w - inner_gap * (len(versions) - 1)) / len(versions)

    parts: list[str] = []
    parts.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">')
    parts.append('<rect width="100%" height="100%" fill="#FCFCFD"/>')

    parts.append(f'<text x="{margin_left}" y="40" font-family="Arial, sans-serif" font-size="30" font-weight="700" fill="#121417">{title}</text>')
    parts.append(f'<text x="{margin_left}" y="68" font-family="Arial, sans-serif" font-size="17" fill="#4A5568">{subtitle}</text>')

    x0 = margin_left
    y0 = margin_top
    x1 = margin_left + chart_w
    y1 = margin_top + chart_h

    parts.append(f'<line x1="{x0}" y1="{y1}" x2="{x1}" y2="{y1}" stroke="#3B4252" stroke-width="2"/>')
    parts.append(f'<line x1="{x0}" y1="{y0}" x2="{x0}" y2="{y1}" stroke="#3B4252" stroke-width="2"/>')

    ticks = 6
    for i in range(ticks + 1):
        val = (max_val / ticks) * i
        y = y1 - (val / max_val) * chart_h
        parts.append(f'<line x1="{x0}" y1="{y:.2f}" x2="{x1}" y2="{y:.2f}" stroke="#E2E8F0" stroke-width="1"/>')
        parts.append(f'<text x="{x0 - 12}" y="{y + 5:.2f}" text-anchor="end" font-family="Arial, sans-serif" font-size="12" fill="#4A5568">{val:.1f}x</text>')

    # Baseline at 1.0x
    baseline_y = y1 - (1.0 / max_val) * chart_h
    parts.append(f'<line x1="{x0}" y1="{baseline_y:.2f}" x2="{x1}" y2="{baseline_y:.2f}" stroke="#7A7A7A" stroke-dasharray="6,6" stroke-width="1.5"/>')
    parts.append(f'<text x="{x1 - 5}" y="{baseline_y - 8:.2f}" text-anchor="end" font-family="Arial, sans-serif" font-size="12" fill="#666">1.0x baseline</text>')

    for sidx, sample in enumerate(samples):
        gx = x0 + sidx * (group_w + group_gap)
        vals = grouped.get(sample, {})

        parts.append(f'<text x="{gx + group_w / 2:.2f}" y="{y1 + 34}" text-anchor="middle" font-family="Arial, sans-serif" font-size="20" font-weight="700" fill="#1A202C">{sample}</text>')

        for vidx, version in enumerate(versions):
            v = vals.get(version, 0.0)
            bh = (v / max_val) * chart_h
            bx = gx + vidx * (bar_w + inner_gap)
            by = y1 - bh
            color = VERSION_COLORS[version]

            parts.append(
                f'<rect x="{bx:.2f}" y="{by:.2f}" width="{bar_w:.2f}" height="{bh:.2f}" '
                f'fill="{color}" rx="4"/>'
            )
            parts.append(
                f'<text x="{bx + bar_w / 2:.2f}" y="{by - 8:.2f}" text-anchor="middle" '
                f'font-family="Arial, sans-serif" font-size="12" fill="#222">{v:.2f}x</text>'
            )

            # angled bar label
            parts.append(
                f'<text x="{bx + bar_w / 2:.2f}" y="{y1 + 72}" text-anchor="end" '
                f'transform="rotate(-35 {bx + bar_w / 2:.2f} {y1 + 72})" '
                f'font-family="Arial, sans-serif" font-size="12" fill="#4A5568">{version}</text>'
            )

    # Legend
    lx = x1 - 340
    ly = 28
    for i, version in enumerate(versions):
        cx = lx + i * 84
        parts.append(f'<rect x="{cx}" y="{ly}" width="14" height="14" fill="{VERSION_COLORS[version]}" rx="2"/>')
        parts.append(f'<text x="{cx + 19}" y="{ly + 12}" font-family="Arial, sans-serif" font-size="12" fill="#2D3748">{version}</text>')

    parts.append("</svg>")
    out_file.write_text("\n".join(parts), encoding="utf-8")


def write_summary(rows: list[dict[str, str]]) -> None:
    # Build a compact summary chart for best backend by scenario.
    scenarios = [
        ("Sobel", "End-to-End"),
        ("Sobel", "Compute-Only"),
        ("Gaussian", "End-to-End"),
        ("Gaussian", "Compute-Only"),
    ]
    samples = ["Small", "Large"]

    width = 1180
    height = 560
    out = OUT_DIR / "benchmark_summary.svg"

    card_w = 250
    card_h = 180
    gap_x = 30
    gap_y = 28
    start_x = 50
    start_y = 80

    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">']
    parts.append('<rect width="100%" height="100%" fill="#FAFBFC"/>')
    parts.append('<text x="50" y="42" font-family="Arial, sans-serif" font-size="30" font-weight="700" fill="#111">Best Backend Snapshot</text>')
    parts.append('<text x="50" y="66" font-family="Arial, sans-serif" font-size="16" fill="#4A5568">Highest speedup in each filter/approach for Small vs Large samples</text>')

    for ridx, (flt, approach) in enumerate(scenarios):
        row = ridx // 2
        col = ridx % 2
        x = start_x + col * ((card_w * 2) + gap_x * 2)
        y = start_y + row * (card_h + gap_y)

        parts.append(f'<rect x="{x}" y="{y}" width="{card_w * 2 + gap_x}" height="{card_h}" fill="#FFFFFF" stroke="#D8DEE9" rx="10"/>')
        parts.append(f'<text x="{x + 16}" y="{y + 28}" font-family="Arial, sans-serif" font-size="18" font-weight="700" fill="#1A202C">{flt} | {approach}</text>')

        for sidx, sample in enumerate(samples):
            sx = x + 16 + sidx * (card_w + gap_x)
            sy = y + 50

            best_v = "N/A"
            best_sp = -1.0
            for row_data in rows:
                if row_data["Filter"] != flt or row_data["Approach"] != approach or row_data["Sample"] != sample:
                    continue
                speed = to_float(row_data["Speedup"])
                if speed > best_sp:
                    best_sp = speed
                    best_v = row_data["Version"]

            color = VERSION_COLORS.get(best_v, "#999")
            parts.append(f'<rect x="{sx}" y="{sy}" width="{card_w}" height="{card_h - 64}" fill="#F8FAFC" stroke="#E2E8F0" rx="8"/>')
            parts.append(f'<text x="{sx + 12}" y="{sy + 24}" font-family="Arial, sans-serif" font-size="15" font-weight="700" fill="#2D3748">{sample} Sample</text>')
            parts.append(f'<rect x="{sx + 12}" y="{sy + 34}" width="12" height="12" fill="{color}" rx="2"/>')
            parts.append(f'<text x="{sx + 30}" y="{sy + 45}" font-family="Arial, sans-serif" font-size="14" fill="#1F2937">Best: {best_v}</text>')
            parts.append(f'<text x="{sx + 12}" y="{sy + 74}" font-family="Arial, sans-serif" font-size="30" font-weight="700" fill="#111">{best_sp:.2f}x</text>')

    parts.append("</svg>")
    out.write_text("\n".join(parts), encoding="utf-8")


def main() -> None:
    if not DATA_FILE.exists():
        raise SystemExit(f"Missing data file: {DATA_FILE}")

    rows = read_rows()

    chart_specs = [
        ("Sobel", "End-to-End", "sobel_end_to_end_speedup.svg"),
        ("Sobel", "Compute-Only", "sobel_compute_only_speedup.svg"),
        ("Gaussian", "End-to-End", "gaussian_end_to_end_speedup.svg"),
        ("Gaussian", "Compute-Only", "gaussian_compute_only_speedup.svg"),
    ]

    for flt, approach, fname in chart_specs:
        grouped = collect_speedups(rows, flt, approach)
        subtitle = "Speedup relative to serial baseline (higher is better)"
        svg_bar_chart(
            title=f"{flt} - {approach} Speedup",
            subtitle=subtitle,
            grouped=grouped,
            out_file=OUT_DIR / fname,
        )

    write_summary(rows)
    print("Generated charts:")
    for p in [
        OUT_DIR / "sobel_end_to_end_speedup.svg",
        OUT_DIR / "sobel_compute_only_speedup.svg",
        OUT_DIR / "gaussian_end_to_end_speedup.svg",
        OUT_DIR / "gaussian_compute_only_speedup.svg",
        OUT_DIR / "benchmark_summary.svg",
    ]:
        print(f"- {p}")


if __name__ == "__main__":
    main()
