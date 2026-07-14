GRAMMAR := tree-sitter-hyperscript
SRC     := $(GRAMMAR)/src
OUT     := parser/hyperscript.so
QDST    := queries/hyperscript

UNAME := $(shell uname -s)
ifeq ($(UNAME),Darwin)
  SOFLAGS := -bundle -undefined dynamic_lookup
else
  SOFLAGS := -shared
endif
SCANNER := $(wildcard $(SRC)/scanner.c)

all: $(OUT) queries

$(OUT): $(SRC)/parser.c $(SCANNER)
	@mkdir -p parser
	$(CC) -o $(OUT) $(SOFLAGS) -I$(SRC) $(SRC)/parser.c $(SCANNER) -Os -fPIC

queries:
	@mkdir -p $(QDST)
	@cp $(GRAMMAR)/queries/*.scm $(QDST)/

.PHONY: all queries clean
clean:
	rm -f $(OUT)
	rm -rf $(QDST)
