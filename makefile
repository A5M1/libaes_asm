CC = gcc
AR = ar
CFLAGS = -Wall -O2 -Iinclude
DIST = dist

# Architecture selection: x86 (default) or arm
ARCH ?= x86

ifeq ($(ARCH),arm)
  ASM_SRC = asm/aesarm.s
  ASM_OBJ = $(DIST)/aesarm.o
else
  ASM_SRC = asm/aes.s
  ASM_OBJ = $(DIST)/aes_asm.o
endif

LIB = $(DIST)/libaes.a
OBJS = $(DIST)/aes.o $(ASM_OBJ)
TEST = $(DIST)/aes_test

all: $(DIST) $(LIB) $(TEST)

$(DIST):
	mkdir -p $(DIST)

$(LIB): $(OBJS)
	$(AR) rcs $@ $^

$(DIST)/aes.o: src/aes.c include/aes.h | $(DIST)
	$(CC) $(CFLAGS) -c src/aes.c -o $@

$(ASM_OBJ): $(ASM_SRC) | $(DIST)
	$(CC) -c $(ASM_SRC) -o $@

$(TEST): src/main.c $(LIB)
	$(CC) $(CFLAGS) -o $@ src/main.c -L$(DIST) -laes

clean:
	rm -rf $(DIST)

.PHONY: all clean