#!/bin/bash

opam update
PATH=/opt/wasmfx/binaryen/bin:$PATH
opam install -y dune js_of_ocaml js_of_ocaml-compiler js_of_ocaml-ppx wasm_of_ocaml-compiler