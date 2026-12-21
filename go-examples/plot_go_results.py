#!/usr/bin/env python3
"""Plot Go benchmark medians and p20–p80 ranges (times in milliseconds).

Examples:
    python3 plot_go_results.py
    python3 plot_go_results.py results/go-results.csv -o results/go-results.png
    grep , results/go-results.csv | python3 plot_go_results.py - -o results.png
"""

import argparse
import csv
import math
from pathlib import Path
import sys

import matplotlib.pyplot as plt
from matplotlib.patches import Patch


def read_results(lines):
    """Ignore log lines and repeated CSV headers emitted by the runner."""
    results = []
    header = None
    for number, line in enumerate(lines, 1):
        if "," not in line:
            continue
        fields = [field.strip() for field in next(csv.reader([line]))]
        if fields[0] == "median":
            header = fields
            required = {"median", "p20", "p80", "language", "engine", "style", "benchmark"}
            if not required.issubset(header):
                raise ValueError(f"line {number}: missing required CSV columns")
            continue
        if header is None:
            raise ValueError(f"line {number}: result appears before a CSV header")
        if len(fields) != len(header):
            raise ValueError(f"line {number}: expected {len(header)} CSV columns")
        row = dict(zip(header, fields))
        for name in ("median", "p20", "p80"):
            try:
                row[name] = float(row[name])
            except ValueError:
                raise ValueError(f"line {number}: invalid {name} value") from None
            if not math.isfinite(row[name]) or row[name] < 0:
                raise ValueError(f"line {number}: {name} must be finite and nonnegative")
        if not row["p20"] <= row["median"] <= row["p80"]:
            raise ValueError(f"line {number}: expected p20 <= median <= p80")
        results.append(row)
    if not results:
        raise ValueError("no benchmark results found")
    return results


def plot_results(results):
    benchmarks = list(dict.fromkeys(row["benchmark"] for row in results))
    engines = list(dict.fromkeys((row["language"], row["engine"]) for row in results))
    styles = list(dict.fromkeys(row["style"] for row in results))
    indexed = {}
    for row in results:
        key = (row["benchmark"], row["language"], row["engine"], row["style"])
        if key in indexed:
            raise ValueError(f"duplicate result for {' / '.join(key)}")
        indexed[key] = row

    columns = min(3, len(benchmarks))
    rows = math.ceil(len(benchmarks) / columns)
    fig, axes = plt.subplots(rows, columns, figsize=(4.5 * columns, 4 * rows), squeeze=False)
    colors = plt.rcParams["axes.prop_cycle"].by_key()["color"]
    width = 0.8 / len(styles)
    multiple_languages = len({language for language, _ in engines}) > 1

    for ax, benchmark in zip(axes.flat, benchmarks):
        for style_index, style in enumerate(styles):
            for engine_index, (language, engine) in enumerate(engines):
                row = indexed.get((benchmark, language, engine, style))
                if row is None:
                    continue
                position = engine_index + (style_index - (len(styles) - 1) / 2) * width
                ax.bar(
                    position, row["median"], width=width,
                    color=colors[style_index % len(colors)],
                    yerr=[[row["median"] - row["p20"]], [row["p80"] - row["median"]]],
                    capsize=4,
                )
        ax.set_title(benchmark)
        ax.set_ylabel("Runtime (ms)")
        ax.set_xticks(range(len(engines)))
        ax.set_xticklabels([
            f"{language} / {engine}" if multiple_languages else engine
            for language, engine in engines
        ])
        ax.set_ylim(bottom=0)
        ax.set_axisbelow(True)
        ax.grid(axis="y", alpha=0.25)

    for ax in list(axes.flat)[len(benchmarks):]:
        ax.set_visible(False)
    fig.suptitle("Benchmark runtimes: median with p20–p80 range (lower is better)")
    fig.legend(
        handles=[Patch(color=colors[i % len(colors)], label=style) for i, style in enumerate(styles)],
        loc="lower center", ncol=len(styles), frameon=False,
    )
    fig.tight_layout(rect=(0, 0.08, 1, 0.92))
    return fig


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument(
        "input", nargs="?", default=Path(__file__).parent / "results" / "go-results.csv",
        help="results file, or - for stdin (default: results/go-results.csv beside this script)",
    )
    parser.add_argument("-o", "--output", type=Path, help="save to an image or PDF instead of opening a window")
    args = parser.parse_args()
    try:
        if args.input == "-":
            results = read_results(sys.stdin)
        else:
            with open(args.input, encoding="utf-8") as source:
                results = read_results(source)
        fig = plot_results(results)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    if args.output:
        fig.savefig(args.output, dpi=180, bbox_inches="tight")
        plt.close(fig)
    else:
        plt.show()


if __name__ == "__main__":
    main()
