CC = gcc
CFLAGS = -Wall -O2 -I./data -I./src
LIBS = -lm

SCENARIO ?= 0

# Format SCENARIO on 2 digits (0 -> 00, 1 -> 01, ..., 8 -> 08)
SCENARIO_PAD := $(shell printf "%02d" $(SCENARIO))

SRC = src/main.c src/puff.c src/emissions.c src/traffic.c data/params_scenario_$(SCENARIO_PAD).c
TARGET = bin/simulation_$(SCENARIO_PAD)

all: $(TARGET)

$(TARGET): $(SRC)
	mkdir -p bin
	$(CC) $(CFLAGS) $(SRC) -o $(TARGET) $(LIBS)

# Clean only the binaries (keep the CSV results)
clean:
	rm -rf bin

# Clean everything (binaries + CSV results)
clean-all:
	rm -rf bin
	rm -f matlab/Results/scenario_*.csv

.PHONY: all clean clean-all