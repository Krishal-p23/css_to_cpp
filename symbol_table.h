#pragma once
/*
 * symbol_table.h — Symbol Table for CSS → C++ Compiler
 *
 * Stores every CSS rule encountered during parsing:
 *   selector name, selector type (class / id / element), and
 *   an ordered list of property-value pairs.
 */

#include <string>
#include <vector>
#include <map>
#include <iostream>

/* ── Selector type tag ─────────────────────────────────────────── */
enum class SelectorType { ELEMENT, CLASS, ID };

/* ── One CSS property-value pair ───────────────────────────────── */
struct CSSProperty {
    std::string name;   /* e.g. "color"   */
    std::string value;  /* e.g. "red"     */
};

/* ── One CSS rule block ────────────────────────────────────────── */
struct CSSRule {
    std::string   selector;          /* raw name, without . or #        */
    SelectorType  type;
    std::vector<CSSProperty> props;  /* ordered property list           */
};

/* ── Symbol Table ──────────────────────────────────────────────── */
class SymbolTable {
public:
    /* Insert a rule (or merge into existing one with same selector) */
    void insert(const CSSRule &rule);

    /* Look up by selector name; returns nullptr if not found */
    CSSRule *lookup(const std::string &selector);

    /* Pretty-print every entry to stdout */
    void display() const;

    /* Return all rules (for optimizer / codegen) */
    std::vector<CSSRule> &rules() { return rules_; }
    const std::vector<CSSRule> &rules() const { return rules_; }

    /* Number of rules stored */
    size_t size() const { return rules_.size(); }

    static std::string typeStr(SelectorType t) {
        switch (t) {
            case SelectorType::ELEMENT: return "element";
            case SelectorType::CLASS:   return "class";
            case SelectorType::ID:      return "id";
        }
        return "unknown";
    }

private:
    std::vector<CSSRule>            rules_;       /* insertion-order list */
    std::map<std::string, size_t>   index_;       /* selector → rules_ idx */
};
