ROOT?=/opt/wasmfx
BINARYEN?=$(ROOT)/binaryen
WASM_INTERP?=$(ROOT)/stack-switching/interpreter/wasm
BINARYEN_ARGS=--enable-nontrapping-float-to-int --enable-multimemory --enable-exception-handling --enable-reference-types --enable-multivalue --enable-bulk-memory --enable-gc --enable-stack-switching
WASM_MERGE=$(BINARYEN)/bin/wasm-merge $(BINARYEN_ARGS)
WASM_OPT=$(BINARYEN)/bin/wasm-opt $(BINARYEN_ARGS)

PACKAGED_GO=/usr/lib/go-1.25/bin/go
BASELINE_GO?=/go/bin/go
EXPERIMENT_GO?=/go-mine/bin/go

CUSTOM_GO_ROOT?=/go-mine/src
ASM_WASM_FILE=$(CUSTOM_GO_ROOT)/runtime/asm_wasm

$(ASM_WASM_FILE).wasm: $(ASM_WASM_FILE).wat
	$(WASM_INTERP) -d -i $< -o $@ > out.log

out/%.wasm: out/%.pre.wasm $(ASM_WASM_FILE).wasm
	$(WASM_MERGE) $(@:.wasm=.pre.wasm) "main" $(ASM_WASM_FILE).wasm "wasmfx" -o $@.unopt
	$(WASM_OPT) -O3 $(BINARYEN_ARGS) $@.unopt -o $@
	#cp $@.unopt $@

out/%.pre.wasm: %.go
	GOOS=wasip1 GOARCH=wasm $(EXPERIMENT_GO) build -o $@ $<

out/%-baseline.wasm: %.go
	GOTOOLCHAIN=local GOOS=wasip1 GOARCH=wasm $(BASELINE_GO) build -o $@ $<

out/%.js.wasm: %.pre.js.wasm out/$(ASM_WASM_FILE).wasm
	$(WASM_MERGE) $(@:.js.wasm=.pre.js.wasm) "main" $(ASM_WASM_FILE).wasm "wasmfx" -o $@

out/%.pre.js.wasm: %.go
	GOOS=js GOARCH=wasm /go/bin/go build -o $@ $<

out/%-baseline.js.wasm: %.go
	GOTOOLCHAIN=local GOOS=js GOARCH=wasm $(BASELINE_GO) build -o $@ $<
