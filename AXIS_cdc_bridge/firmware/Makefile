# Host (PC) build: compile-checks the firmware with strict warnings.
# The Nios II build will use the BSP-generated Makefile from Phase 2.

CC       := gcc
CFLAGS   := -std=c11 -Wall -Wextra -Werror -Wpedantic -Wconversion -Wshadow -g
CPPFLAGS := -Iinclude

SRCS := $(wildcard src/*.c)
OBJS := $(patsubst src/%.c,build/%.o,$(SRCS))
HDRS := $(wildcard include/*.h)

all: $(OBJS)

build/%.o: src/%.c $(HDRS) | build
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

build:
	mkdir -p build

clean:
	rm -rf build

.PHONY: all clean
