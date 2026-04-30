/*
 * symbol_table.cpp — Implementation of SymbolTable
 */

#include "symbol_table.h"
#include <iomanip>

/* ── insert ────────────────────────────────────────────────────── */
void SymbolTable::insert(const CSSRule &rule) {
    auto it = index_.find(rule.selector);
    if (it == index_.end()) {
        /* New selector: append and record its index */
        index_[rule.selector] = rules_.size();
        rules_.push_back(rule);
    } else {
        /* Duplicate selector: merge properties (append; optimizer dedupes) */
        CSSRule &existing = rules_[it->second];
        for (const auto &p : rule.props)
            existing.props.push_back(p);
    }
}

/* ── lookup ────────────────────────────────────────────────────── */
CSSRule *SymbolTable::lookup(const std::string &selector) {
    auto it = index_.find(selector);
    if (it == index_.end()) return nullptr;
    return &rules_[it->second];
}

/* ── display ───────────────────────────────────────────────────── */
void SymbolTable::display() const {
    std::cout << "\n╔══════════════════════════════════════════════╗\n";
    std::cout <<   "║           SYMBOL TABLE CONTENTS              ║\n";
    std::cout <<   "╚══════════════════════════════════════════════╝\n";

    if (rules_.empty()) {
        std::cout << "  (empty)\n";
        return;
    }

    for (size_t i = 0; i < rules_.size(); ++i) {
        const auto &r = rules_[i];
        std::cout << "\n  [" << i << "] Selector : "
                  << (r.type == SelectorType::CLASS ? "." :
                      r.type == SelectorType::ID    ? "#" : "")
                  << r.selector
                  << "  (" << typeStr(r.type) << ")\n";
        std::cout << "      Properties (" << r.props.size() << "):\n";
        for (const auto &p : r.props)
            std::cout << "        " << std::left << std::setw(22)
                      << p.name << ": " << p.value << "\n";
    }
    std::cout << "\n";
}
