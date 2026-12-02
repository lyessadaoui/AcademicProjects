NVCC   = nvcc
CFLAGS = -O3 -std=c++14 -arch=sm_70 -Iinclude
LDLIBS = -lcurand

SRC = $(wildcard src/*.cu) main.cu
OBJ = $(SRC:.cu=.o)
BIN = bin/projet

all: $(BIN)

$(BIN): $(OBJ)
	@mkdir -p bin
	$(NVCC) $(CFLAGS) -o $@ $^ $(LDLIBS)

%.o: %.cu
	$(NVCC) $(CFLAGS) -c $< -o $@

vgdataset: scripts/generate_vg_dataset.cu $(filter-out main.cu,$(OBJ))
	@mkdir -p bin
	$(NVCC) $(CFLAGS) -o bin/vgdataset $^ $(LDLIBS)

clean:
	rm -rf bin obj $(OBJ)

.PHONY: all clean vgdataset