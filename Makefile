GOPATH ?= ~/go
GO_BUILD_CMD = go build
GO_BUILD_OPTS = -trimpath -ldflags="-s -w" -buildvcs=false

.PHONY: build-mac
build-mac:
	# Linux ARM 64-bit
	cd src/ && env GOOS=linux GOARCH=arm64 $(GO_BUILD_CMD) $(GO_BUILD_OPTS) -o ../bin/bootstrap .
