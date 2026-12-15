ROOT?=/opt/wasmfx
BINARYEN?=$(ROOT)/binaryen
WASM_INTERP?=$(ROOT)/stack-switching/interpreter/wasm
BINARYEN_ARGS=--enable-nontrapping-float-to-int --enable-multimemory --enable-exception-handling --enable-reference-types --enable-multivalue --enable-bulk-memory --enable-gc --enable-stack-switching
WASM_MERGE=$(BINARYEN)/bin/wasm-merge $(BINARYEN_ARGS)
WASM_OPT=$(BINARYEN)/bin/wasm-opt $(BINARYEN_ARGS)

BASELINE_GO?=/root/benchtainer/go/bin/go
EXPERIMENT_GO?=/root/benchtainer/go/bin/go

all: out/itersum-wasmfx.wasm out/itersum-baseline.wasm out/treesum-wasmfx.wasm out/treesum-baseline.wasm out/pi-wasmfx.wasm out/pi-baseline.wasm


out/%-wasmfx.wasm: %.go
	GOOS=wasip1 GOARCH=wasm GOWASM=stackswitch $(EXPERIMENT_GO) build -o $@ $<

out/%-baseline.wasm: %.go
	GOTOOLCHAIN=local GOOS=wasip1 GOARCH=wasm GOWASM='' $(BASELINE_GO) build -o $@ $<

out/%.pre.js.wasm: %.go
	GOOS=js GOARCH=wasm /go/bin/go build -o $@ $<

out/%-baseline.js.wasm: %.go
	GOTOOLCHAIN=local GOOS=js GOARCH=wasm $(BASELINE_GO) build -o $@ $<

clean:
	rm out/*.wasm || true
