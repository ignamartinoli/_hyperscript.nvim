GRAMMAR := tree-sitter-hyperscript
SRC     := $(GRAMMAR)/src
OUT     := parser/hyperscript.so

UNAME := $(shell uname -s)
ifeq ($(UNAME),Darwin)
  SOFLAGS := -bundle -undefined dynamic_lookup
else
  SOFLAGS := -shared
endif

# Include scanner.c only if it exists (external scanner).
SCANNER := $(wildcard $(SRC)/scanner.c)

$(OUT): $(SRC)/parser.c $(SCANNER)
	@mkdir -p parser
	$(CC) -o $(OUT) $(SOFLAGS) -I$(SRC) $(SRC)/parser.c $(SCANNER) -Os -fPIC

.PHONY: clean
clean:
	rm -f $(OUT)
