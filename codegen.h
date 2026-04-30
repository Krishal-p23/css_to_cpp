#pragma once
/*
 * codegen.h — C++ Code Generator
 *
 * Converts the optimized SymbolTable into a valid .cpp file containing
 * one C++ class per CSS rule, with member variables for each property.
 */

#include "symbol_table.h"
#include <string>

class CodeGen {
public:
    /* Generate C++ source and write it to outPath.
     * Returns true on success. */
    static bool generate(const SymbolTable &st, const std::string &outPath);

private:
    /* Convert a CSS property value to C++ literal + type */
    struct TypedValue {
        std::string cppType;   /* "int", "double", "std::string" */
        std::string cppValue;  /* the literal to emit            */
    };
    static TypedValue inferType(const std::string &value);

    /* Sanitize a selector name into a valid C++ identifier */
    static std::string sanitize(const std::string &name);

    /* Emit one class for one rule */
    static void emitClass(std::ostream &out, const CSSRule &rule);
};
