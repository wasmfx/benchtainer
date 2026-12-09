#!/bin/bash

set -e

if [ -z "${ROOT}" ];
then
    ROOT=/opt/wasmfx
fi

OUT=./results/go-results.csv
mkdir -p $(dirname $OUT)
echo > $OUT

# Hack to reset the /go dir to a mainline revision. Only needed because I've built the container with
# something random in /go. TODO: redo that!
cd /go
rm -rf *
rm -rf .git*
git init
git remote add origin https://go.googlesource.com/go
git pull origin master
git reset --hard e30e65f7a8bda0351d9def5a6bc91471bddafd3d
(cd src; ./make.bash)

cd /go-examples
rm out/* || true
BASELINE_GO=/go/bin/go EXPERIMENT_GO=/go-mine/bin/go CUSTOM_GO_ROOT=/go-mine/src \
    make out/pi.wasm \
         out/pi-baseline.wasm \
         out/itersum.wasm \
         out/itersum-baseline.wasm \
         out/treesum.wasm \
         out/treesum-baseline.wasm

which figlet && figlet pi
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/pi.wasm | sed 's/,language/,language,engine,style/' | sed 's/,go/,go,d8,wasmfx/' >> $OUT
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/pi-baseline.wasm | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,baseline/' >> $OUT

which figlet && figlet itersum
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/itersum.wasm 10000000 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,wasmfx/' >> $OUT
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/itersum-baseline.wasm 10000000 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,baseline/' >> $OUT

which figlet && figlet treesum
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/treesum.wasm 24 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,wasmfx/' >> $OUT
${ROOT}/v8/v8/out/x64.release/d8 --wasm-wasmfx ./load.mjs -- ./out/treesum-baseline.wasm 24 | sed 's/,language/,language,engine,style/'  | sed 's/,go/,go,d8,baseline/' >> $OUT
