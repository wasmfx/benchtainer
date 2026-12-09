#!/bin/bash

set -e

TIMESTAMP=$(date -I)

echo Runnning benchmark build and run at $(date) ($TIMESTAMP)

which figlet && figlet ocaml
(cd ocaml-examples; eval $(opam env); ./setup.sh; ./bench.sh)

which figlet && figlet c
(cd fiber-c; analysis/bench.py)

which figlet && figlet kotlin
(cd kotlin-examples; ./bench.sh)

which figlet && figlet go
sudo docker run \
    --mount type=bind,src=/home/ezra/gotainer/go,dst=/go-mine \
    --mount type=bind,src=/home/ezra/benchtainer/go-examples,dst=/go-examples \
    -it \
    gotainer \
    /go-examples/bench.sh

analysis/merge.sh  # Reconcile and tag data from all the languages into one pot.

mkdir -p results/${TIMESTAMP}
cp tmp/* results/${TIMESTAMP}

analysis/plot_crosslang.py
cp benchmark_comparison.* results/${TIMESTAMP}/

(cd fiber-c; analysis/c-results.py bench_results/results/results_*.json)
cp fiber-c/benchmark-results.* results/${TIMESTAMP}/
