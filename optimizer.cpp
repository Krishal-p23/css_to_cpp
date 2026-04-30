/*
 * optimizer.cpp — Implementation of CSS Optimization Passes
 */

#include "optimizer.h"
#include <map>
#include <sstream>
#include <algorithm>

/* ── Pass 1: Remove duplicate properties (keep LAST occurrence) ── */
int Optimizer::deduplicateProperties(SymbolTable &st) {
    int removed = 0;
    for (auto &rule : st.rules()) {
        /* Walk backwards, recording last-seen index for each prop name */
        std::map<std::string, int> lastIdx;
        for (int i = (int)rule.props.size() - 1; i >= 0; --i)
            lastIdx.emplace(rule.props[i].name, i); /* emplace only first (= last) */

        std::vector<CSSProperty> deduped;
        for (int i = 0; i < (int)rule.props.size(); ++i) {
            if (lastIdx[rule.props[i].name] == i)
                deduped.push_back(rule.props[i]);
            else
                ++removed;
        }
        rule.props = std::move(deduped);
    }
    return removed;
}

/* ── Pass 2: Remove empty rules ─────────────────────────────────── */
int Optimizer::removeEmptyRules(SymbolTable &st) {
    auto &rules = st.rules();
    int before = (int)rules.size();
    rules.erase(
        std::remove_if(rules.begin(), rules.end(),
            [](const CSSRule &r){ return r.props.empty(); }),
        rules.end());
    return before - (int)rules.size();
}

/* ── Pass 3: Merge rules with identical property sets ────────────
 * When two selectors have exactly the same properties & values,
 * keep only the first and annotate its selector name to include both.
 * (Simple demonstration — works for identical blocks.)
 */
int Optimizer::mergeIdenticalRules(SymbolTable &st) {
    auto &rules = st.rules();
    int merged = 0;

    /* Build a canonical key for each rule's property set */
    auto makeKey = [](const CSSRule &r) -> std::string {
        std::string key;
        for (const auto &p : r.props)
            key += p.name + ":" + p.value + ";";
        return key;
    };

    std::map<std::string, size_t> seen; /* key → index in rules */
    std::vector<bool> dead(rules.size(), false);

    for (size_t i = 0; i < rules.size(); ++i) {
        std::string key = makeKey(rules[i]);
        auto it = seen.find(key);
        if (it != seen.end()) {
            /* Append selector name to surviving rule */
            rules[it->second].selector += "_" + rules[i].selector;
            dead[i] = true;
            ++merged;
        } else {
            seen[key] = i;
        }
    }

    /* Remove dead entries */
    std::vector<CSSRule> surviving;
    for (size_t i = 0; i < rules.size(); ++i)
        if (!dead[i]) surviving.push_back(rules[i]);
    rules = std::move(surviving);

    return merged;
}

/* ── Public entry point ─────────────────────────────────────────── */
std::string Optimizer::optimize(SymbolTable &st) {
    std::ostringstream log;
    log << "\n[Optimizer] Running optimization passes...\n";

    int dup  = deduplicateProperties(st);
    log << "  Pass 1 — Duplicate properties removed : " << dup  << "\n";

    int empty = removeEmptyRules(st);
    log << "  Pass 2 — Empty rules removed          : " << empty << "\n";

    int merged = mergeIdenticalRules(st);
    log << "  Pass 3 — Identical blocks merged      : " << merged << "\n";

    log << "[Optimizer] Done. Rules remaining: " << st.size() << "\n";
    return log.str();
}
