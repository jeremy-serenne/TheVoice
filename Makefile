ifndef UNAME_S
UNAME_S := $(shell uname -s)
endif

ifndef UNAME_P
UNAME_P := $(shell uname -p)
endif

ifndef UNAME_M
UNAME_M := $(shell uname -m)
endif

GGML_METAL_PATH_RESOURCES := $(abspath )
BIN_DIR := bin
BUILD_DIR := build_go
MODELS_DIR := models
THIRD_PARTY_DIR := whisper.cpp-1.9.1
CMD_DIR := $(wildcard cmd/*)
INCLUDE_PATH := $(abspath $(THIRD_PARTY_DIR)/include):$(abspath $(THIRD_PARTY_DIR)/ggml/include)
LIBRARY_PATH := $(abspath $(THIRD_PARTY_DIR)/${BUILD_DIR}/src):$(abspath $(THIRD_PARTY_DIR)/${BUILD_DIR}/ggml/src)

ifeq ($(GGML_CUDA),1)
	LIBRARY_PATH := $(LIBRARY_PATH):$(CUDA_PATH)/targets/$(UNAME_M)-linux/lib/
	BUILD_FLAGS := -ldflags "-extldflags '-lcudart -lcuda -lcublas'"
endif

ifeq ($(UNAME_S),Darwin)
	LIBRARY_PATH := $(LIBRARY_PATH):$(abspath $(THIRD_PARTY_DIR)/${BUILD_DIR}/ggml/src/ggml-blas):$(abspath $(THIRD_PARTY_DIR)/${BUILD_DIR}/ggml/src/ggml-metal)
	EXT_LDFLAGS := -framework Foundation -framework Metal -framework MetalKit -lggml-metal -lggml-blas
endif

all: clean fetch-third-party whisper cmd

whisper: mkdir
	cmake -S $(THIRD_PARTY_DIR) -B $(THIRD_PARTY_DIR)/${BUILD_DIR} \
		-DCMAKE_BUILD_TYPE=Release \
		-DBUILD_SHARED_LIBS=OFF
	cmake --build $(THIRD_PARTY_DIR)/${BUILD_DIR} --target whisper

test: model-small whisper modtidy
ifeq ($(UNAME_S),Darwin)
	@C_INCLUDE_PATH=${INCLUDE_PATH} LIBRARY_PATH=${LIBRARY_PATH} GGML_METAL_PATH_RESOURCES=${GGML_METAL_PATH_RESOURCES} go test -ldflags "-extldflags '$(EXT_LDFLAGS)'" -v .
	@C_INCLUDE_PATH=${INCLUDE_PATH} LIBRARY_PATH=${LIBRARY_PATH} GGML_METAL_PATH_RESOURCES=${GGML_METAL_PATH_RESOURCES} go test -ldflags "-extldflags '$(EXT_LDFLAGS)'" -v ./pkg/whisper/...
else
	@C_INCLUDE_PATH=${INCLUDE_PATH} LIBRARY_PATH=${LIBRARY_PATH} go test -v .
	@C_INCLUDE_PATH=${INCLUDE_PATH} LIBRARY_PATH=${LIBRARY_PATH} go test -v ./pkg/whisper/...
endif

cmd: $(CMD_DIR)

model-small: mkdir cmd
	@${BUILD_DIR}/go-model-download -out models ggml-small.en.bin

$(CMD_DIR): mkdir whisper modtidy
	@echo Build cmd $(notdir $@)
ifeq ($(UNAME_S),Darwin)
	@C_INCLUDE_PATH=${INCLUDE_PATH} LIBRARY_PATH=${LIBRARY_PATH} GGML_METAL_PATH_RESOURCES=${GGML_METAL_PATH_RESOURCES} go build ${BUILD_FLAGS} -ldflags "-extldflags '$(EXT_LDFLAGS)'" -o ${BIN_DIR}/$(notdir $@) ./$@
else
	@C_INCLUDE_PATH=${INCLUDE_PATH} LIBRARY_PATH=${LIBRARY_PATH} go build ${BUILD_FLAGS} -o ${BIN_DIR}/$(notdir $@) ./$@
endif

mkdir:
	@echo Mkdir ${BIN_DIR}
	@install -d ${BIN_DIR}
	@echo Mkdir ${MODELS_DIR}
	@install -d ${MODELS_DIR}

modtidy:
	@go mod tidy

clean:
	@echo Clean
	@rm -fr $(BUILD_DIR)
	@rm -fr $(BIN_DIR)
	@go clean
	@rm -rf $(THIRD_PARTY_DIR)

fetch-third-party:
	curl -L -o v1.9.1.zip https://github.com/ggml-org/whisper.cpp/archive/refs/tags/v1.9.1.zip
	unzip v1.9.1.zip
	rm v1.9.1.zip
