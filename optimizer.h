#pragma once
/*
 * optimizer.h — Code Optimization Phase
 *
 * Optimizations performed:
 *   1. Deduplicate properties within a rule (keep last occurrence).
 *   2. Remove empty selector blocks.
 *   3. Merge rules with identical property sets into one.
 */

#include "symbol_table.h"

class Optimizer {
public:
    /* Run all optimization passes; returns stats string */
    static std::string optimize(SymbolTable &st);

private:
    static int deduplicateProperties(SymbolTable &st);
    static int removeEmptyRules(SymbolTable &st);
    static int mergeIdenticalRules(SymbolTable &st);
};
