#!/bin/bash

set -e

ROOT=${ROOT:-/opt/wasmfx}
OUT=${OUT:-./results/go-results.csv}
mkdir -p $(dirname $OUT)
echo > $OUT

make clean

PATH=../go/bin:$PATH \
    make \
    out/pi-wasmfx.wasm out/pi-baseline.wasm \
    out/itersum-wasmfx.wasm \
    out/itersum-baseline.wasm \
    out/treesum-wasmfx.wasm \
    out/treesum-baseline.wasm

which figlet && figlet pi
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/pi-wasmfx.wasm | sed 's/,language/,language,engine,style/' | sed 's/,go/,go,d8,wasmfx/' >> $OUT
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/pi-baseline.wasm | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,baseline/' >> $OUT
${ROOT}/wasmfxtime/target/release/wasmtime -W stack-switching ./out/pi-wasmfx.wasm | sed 's/,language/,language,engine,style/' | sed 's/,go/,go,wasmtime,wasmfx/' >> $OUT
${ROOT}/wasmfxtime/target/release/wasmtime -W stack-switching ./out/pi-baseline.wasm | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,wasmtime,baseline/' >> $OUT

which figlet && figlet itersum
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/itersum-wasmfx.wasm 10000000 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,wasmfx/' >> $OUT
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/itersum-baseline.wasm 10000000 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,baseline/' >> $OUT
${ROOT}/wasmfxtime/target/release/wasmtime -W stack-switching ./out/itersum-wasmfx.wasm 10000000 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,wasmtime,wasmfx/' >> $OUT
${ROOT}/wasmfxtime/target/release/wasmtime -W stack-switching ./out/itersum-baseline.wasm 10000000 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,wasmtime,baseline/' >> $OUT

which figlet && figlet treesum
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/treesum-wasmfx.wasm 24 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,wasmfx/' >> $OUT
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/treesum-baseline.wasm 24 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,baseline/' >> $OUT
${ROOT}/wasmfxtime/target/release/wasmtime -W stack-switching ./out/treesum-wasmfx.wasm 24 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,wasmtime,wasmfx/' >> $OUT
${ROOT}/wasmfxtime/target/release/wasmtime -W stack-switching ./out/treesum-baseline.wasm 24 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,wasmtime,baseline/' >> $OUT
