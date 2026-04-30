# ─────────────────────────────────────────────────────────────────
#  Makefile — CSS → C++ Compiler Mini Project
#
#  Targets:
#    all      — build the compiler binary
#    run      — build + compile input.css → output.cpp
#    clean    — remove generated files
# ─────────────────────────────────────────────────────────────────

CXX      := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -g

# Tools
FLEX  := flex
BISON := bison

# Generated intermediates
LEX_SRC    := lex.yy.c
PARSER_SRC := parser.tab.c
PARSER_HDR := parser.tab.h

# C++ translation units
CXX_SRCS := main.cpp symbol_table.cpp optimizer.cpp codegen.cpp

# All objects (mix of C and C++ here; g++ handles both)
OBJS := $(LEX_SRC:.c=.o) \
        $(PARSER_SRC:.c=.o) \
        $(CXX_SRCS:.cpp=.o)

TARGET := compiler

# ─── Primary build target ────────────────────────────────────────
.PHONY: all
all: $(TARGET)

$(TARGET): $(PARSER_HDR) $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $(OBJS) -ll
	@echo "Build complete → ./$(TARGET)"

# ─── Bison: generate parser.tab.c + parser.tab.h ─────────────────
$(PARSER_SRC) $(PARSER_HDR): parser.y
	$(BISON) -d parser.y

# ─── Flex: generate lex.yy.c (depends on parser header for tokens) ─
$(LEX_SRC): lexer.l $(PARSER_HDR)
	$(FLEX) lexer.l

# ─── Pattern rule for C files ────────────────────────────────────
%.o: %.c $(PARSER_HDR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

# ─── Pattern rule for C++ files ──────────────────────────────────
%.o: %.cpp $(PARSER_HDR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

# ─── Run the compiler on input.css ────────────────────────────────
.PHONY: run
run: all
	./$(TARGET) input.css output.cpp

# ─── Clean ───────────────────────────────────────────────────────
.PHONY: clean
clean:
	rm -f $(TARGET) $(OBJS) $(LEX_SRC) $(PARSER_SRC) $(PARSER_HDR) output.cpp
	@echo "Clean complete."
