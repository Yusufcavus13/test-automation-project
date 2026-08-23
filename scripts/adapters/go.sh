#!/usr/bin/env bash
# Adaptor: Go
ADAPTER_NAME="go"

step_setup()     { go mod download; }
step_fmt()       { gofmt -w .; }
step_fmt_check() { test -z "$(gofmt -l .)" || { gofmt -l .; return 1; }; }
step_lint()      { go vet ./...; }
step_build()     { go build ./...; }
step_test()      { go test ./...; }
step_e2e()       { go test -tags=e2e ./...; }
