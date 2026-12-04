CC = gcc
CFLAGS = -Wall -O2 -I./data -I./src
LIBS = -lm

SRC = src/main.c src/puff.c src/emissions.c src/traffic.c data/params.c
TARGET = bin/simulation

all: $(TARGET)

$(TARGET): $(SRC)
	mkdir -p bin
	$(CC) $(CFLAGS) $(SRC) -o $(TARGET) $(LIBS)

clean:
	rm -rf bin
	rm -f matlab/Results/output.csv

.PHONY: all clean