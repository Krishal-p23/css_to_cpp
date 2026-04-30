/*
 * main.cpp — CSS → C++ Compiler Driver
 *
 * Pipeline:
 *   1. Open input.css  (or file supplied as argv[1])
 *   2. Run Flex + Bison to populate the global SymbolTable
 *   3. Display the raw symbol table
 *   4. Run the optimizer
 *   5. Display the optimized symbol table
 *   6. Run the code generator → output.cpp
 */

#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>

#include "symbol_table.h"
#include "optimizer.h"
#include "codegen.h"

/* Symbols defined / populated by the Bison-generated parser */
extern int  yyparse();
extern FILE *yyin;
extern SymbolTable gSymbolTable;

/* ─────────────────────────────────────────────────────────────── */
int main(int argc, char *argv[]) {
    /* ── Determine input file ──────────────────────────────────── */
    std::string inputFile  = (argc > 1) ? argv[1] : "input.css";
    std::string outputFile = (argc > 2) ? argv[2] : "output.cpp";

    std::cout << "╔══════════════════════════════════════════════╗\n"
              << "║      CSS → C++ Compiler  (Mini Project)      ║\n"
              << "╚══════════════════════════════════════════════╝\n\n";

    /* ── Open CSS input ────────────────────────────────────────── */
    yyin = fopen(inputFile.c_str(), "r");
    if (!yyin) {
        std::cerr << "[Error] Cannot open input file: " << inputFile << "\n";
        return 1;
    }
    std::cout << "[1/4] Lexing & parsing: " << inputFile << " ...\n";

    /* ── Lex + Parse ───────────────────────────────────────────── */
    int parseResult = yyparse();
    fclose(yyin);

    if (parseResult != 0) {
        std::cerr << "[Error] Parsing failed with errors.\n";
        /* Don't abort — show partial symbol table and try to generate */
    } else {
        std::cout << "      Parsing completed successfully.\n";
    }

    /* ── Symbol Table (raw) ────────────────────────────────────── */
    std::cout << "\n[2/4] Symbol Table (before optimization):\n";
    gSymbolTable.display();

    /* ── Optimization ──────────────────────────────────────────── */
    std::cout << "[3/4] Optimization phase:\n";
    std::string optLog = Optimizer::optimize(gSymbolTable);
    std::cout << optLog;

    std::cout << "\n      Symbol Table (after optimization):\n";
    gSymbolTable.display();

    /* ── Code Generation ───────────────────────────────────────── */
    std::cout << "[4/4] Code generation → " << outputFile << " ...\n";
    if (CodeGen::generate(gSymbolTable, outputFile)) {
        std::cout << "      Done! C++ output written to: " << outputFile << "\n\n";
    } else {
        std::cerr << "      Code generation failed.\n";
        return 1;
    }

    std::cout << "Compilation pipeline finished successfully.\n";
    return 0;
}
