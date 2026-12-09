#!/bin/bash

set -eu

# dune doesn't seem to support building different executables from the same source file, so we will painstakingly
# copy the executables to different directories and run them from there.

# Engines and corresponding wasm_of_ocaml flags
declare -A engine_flags=(
    [d8]=""
    [wasmtime]="--enable wasi "
)

# Compilation styles and corresponding wasm_of_ocaml flags
declare -A style_flags=(
    [cps]="--effects=cps "
    [wasmfx]="--effects=native "
)
declare -A benchmarks=(
    [itersum]=""
    [treesum]=""
    [pi]=""
)

opt_levels=("--opt=3 ")

python3 build.py
mkdir results

for engine in "${!engine_flags[@]}"; do
  for style in "${!style_flags[@]}"; do
    for opt in "${opt_levels[@]}"; do
      mkdir -p ${engine}_${style}
      # Copy the contents of `src` to each new directory
      cp -r src/*.ml ${engine}_${style}
      # Add a dune file to that directory
      cp dune_template ${engine}_${style}/dune
      # Edit the dune file to use the right compilation flags
      sed -i "s/<FLAGS>/${engine_flags[$engine]}${style_flags[$style]}${opt}/" ${engine}_${style}/dune
      done
  done
done

export PATH="/opt/wasmfx/binaryen/bin:$PATH"
source ~/.bashrc
dune build

# Run benchmarks for each of the executables in their respective directories
cd _build/default

for engine in "${!engine_flags[@]}"; do
  for style in "${!style_flags[@]}"; do
    for benchmark in "${!benchmarks[@]}"; do
      if [ "${engine}" != "d8" -a "${benchmark}" == "pi" ];
      then continue;
      fi
      cd ${engine}_${style}
      hyperfine --warmup 1 --runs 11 \
        --export-json ../../../results/results_${benchmark}_${engine}_${style}.json \
        -L benchmark "${benchmark}" \
        -L engine "${engine}" \
        -L style "${style}" \
        ../../../run-scripts/{benchmark}_{engine}.sh
      cd ..
    done
  done
done

python3 ../../plot_benchmarks.py results/* --benchmarks itersum treesum --engines d8 wasmtime

# Clean up
dune clean
