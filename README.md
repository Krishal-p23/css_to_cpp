# CSS → C++ Compiler — Mini Project

A complete compiler pipeline built with **Flex**, **Bison**, and **C++17**
that reads a CSS file and generates equivalent C++ class definitions.

---

## Project Structure

```
css_compiler/
├── lexer.l           Flex lexical analyzer (tokenizer)
├── parser.y          Bison grammar / parser
├── symbol_table.h    Symbol table interface
├── symbol_table.cpp  Symbol table implementation
├── optimizer.h       Optimization pass interface
├── optimizer.cpp     Three optimization passes
├── codegen.h         C++ code generator interface
├── codegen.cpp       C++ code generator implementation
├── main.cpp          Compiler driver / pipeline
├── Makefile          Build system
├── input.css         Sample CSS input
└── README.md         This file
```

---

## Build & Run

### Prerequisites

```bash
sudo apt install flex bison g++   # Ubuntu / Debian
brew install flex bison           # macOS (then adjust Makefile PATH)
```

### Build

```bash
make          # generates the ./compiler binary
```

### Run

```bash
./compiler input.css output.cpp
# or simply:
make run
```

### Clean

```bash
make clean
```

---

## Compilation Pipeline

```
input.css
    │
    ▼
┌─────────────┐
│  Flex Lexer │  lexer.l  →  lex.yy.c
│  (tokens)   │
└──────┬──────┘
       │ token stream
       ▼
┌─────────────┐
│ Bison Parser│  parser.y  →  parser.tab.c / .h
│  (grammar)  │
└──────┬──────┘
       │ populates SymbolTable
       ▼
┌─────────────┐
│SymbolTable  │  symbol_table.cpp
│  (storage)  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Optimizer  │  optimizer.cpp (3 passes)
│             │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  CodeGen    │  codegen.cpp
│             │
└──────┬──────┘
       │
       ▼
   output.cpp
```

---

## Module Explanations

### 1. Lexer (`lexer.l`)
Uses Flex with two **start conditions**:
- `INITIAL` — selector context (`.class`, `#id`, element names, property keywords, braces)
- `VALUE_CTX` — entered after `:`, where `#rrggbb` is a hex color (not an id selector)

Tokens produced: `CLASS_SEL`, `ID_SEL`, `IDENT_TOK`, `PROPERTY`,
`VALUE_PX`, `VALUE_PCT`, `VALUE_EM`, `VALUE_REM`, `VALUE_VH`, `VALUE_VW`,
`NUMBER`, `HEX_COLOR`, `QUOTED_STR`, `LBRACE`, `RBRACE`, `COLON`, `SEMI`, `COMMA`.

### 2. Parser (`parser.y`)
Bison grammar handles:
- `stylesheet → rule*`
- `rule → selector_list '{' declaration_list '}'`
- `selector_list → selector (',' selector)*` — multi-selectors like `h1, h2 { … }`
- `declaration → PROPERTY ':' value_seq ';'`
- `value_seq → value_token+` — multi-token values like `1px solid #333`
- Error recovery via `error` token — skips bad rules/declarations and continues

### 3. Symbol Table (`symbol_table.h/.cpp`)
Data structure: `std::vector<CSSRule>` (insertion order) + `std::map<string, size_t>` index.

- **insert(rule)** — adds new rule or merges properties into existing same-selector entry
- **lookup(selector)** — O(log n) lookup by selector name
- **display()** — pretty-prints all entries with type and property count

### 4. Optimizer (`optimizer.h/.cpp`)
Three passes run in sequence:

| Pass | Action | Example |
|------|---------|---------|
| 1 | Remove duplicate properties, keep **last** | `color: blue; color: red;` → `color: red;` |
| 2 | Remove empty rule blocks | `.unused {}` → deleted |
| 3 | Merge rules with identical property sets | `h1` and `h2` with same props → `h1_h2` |

### 5. Code Generator (`codegen.h/.cpp`)
- Sanitizes selector names into valid C++ identifiers (hyphens → underscores)
- Infers C++ types:
  - Pure integer → `int`
  - Pure float → `double`
  - Everything else (px, %, hex, keywords) → `std::string`
- Emits one `class` per CSS rule with `public:` member variables
- Appends a `main()` that instantiates every generated class

### 6. Error Handling
| Phase | Error Type | Behavior |
|-------|-----------|----------|
| Lexer | Unknown character | Print line+char, continue |
| Parser | Bad rule block | Skip to `}`, continue |
| Parser | Missing `;` | Warn, still store declaration |
| Semantic | Duplicate properties | Optimizer resolves (keep last) |

---

## Sample Input → Output

**input.css snippet:**
```css
.box {
    color: blue;
    color: red;      /* duplicate — optimizer keeps last */
    width: 200px;
    height: 150px;
    border-radius: 8px;
    padding: 15px;
    background-color: #ffffff;
    box-shadow: none;
}
```

**output.cpp generated:**
```cpp
/* CSS rule: .box (class selector) */
class box {
public:
    std::string color = "red";
    std::string width = "200px";
    std::string height = "150px";
    std::string border_radius = "8px";
    std::string padding = "15px";
    std::string background_color = "#ffffff";
    std::string box_shadow = "none";
};
```

**Optimization log:**
```
[Optimizer] Running optimization passes...
  Pass 1 — Duplicate properties removed : 1
  Pass 2 — Empty rules removed          : 1
  Pass 3 — Identical blocks merged      : 1
[Optimizer] Done. Rules remaining: 8
```

---

## Extending the Project

- Add pseudo-selectors (`:hover`, `::before`) — extend `selector` rule in parser
- Support `@media` queries — add new grammar rule + code gen branch
- Generate getter/setter methods instead of raw members
- Output a header file (`.h`) alongside the `.cpp`
