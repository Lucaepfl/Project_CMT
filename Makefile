CC = gcc
CFLAGS = -Wall -O2 -I./data -I./src
LIBS = -lm

SCENARIO ?= 0
SCENARIO_PAD := $(shell printf "%02d" $(SCENARIO))

SRC = src/main.c src/puff.c src/emissions.c src/traffic.c data/params_scenario_$(SCENARIO_PAD).c
HDR = $(wildcard src/*.h) data/params.h
TARGET = bin/simulation_$(SCENARIO_PAD)

all: $(TARGET)

$(TARGET): $(SRC) $(HDR)
	mkdir -p bin
	$(CC) $(CFLAGS) $(SRC) -o $(TARGET) $(LIBS)

clean:
	rm -rf bin

clean-all:
	rm -rf bin
	rm -f results/simulation_output/scenario_*.csv

run-all: clean-all
	@mkdir -p results/simulation_output
	@for i in $$(seq 0 31); do \
		echo "=== Scenario $$i ==="; \
		make SCENARIO=$$i; \
		./bin/simulation_$$(printf "%02d" $$i); \
	done
	@echo "All scenarios completed. CSV files are in results/simulation_output/."
	
.PHONY: all clean clean-all run-all