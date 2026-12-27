#!/usr/bin/env python3
"""Generate AI-readable JSON manifest of all @lisp functions."""

import os
import json
import re
import datetime
import subprocess
from collections import OrderedDict

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.join(ROOT_DIR, "src")


def _top_level_defun_lines(lines):
    """Return 0-based line indexes of top-level (defun / defun-q forms.

    Tracks string literals, ; comments and paren depth so nested defuns
    (e.g. (defun enc-key ...) inside json:encode) are not exposed as public
    APIs; only defuns at depth 0 are collected.
    """
    content = "\n".join(lines)
    out = []
    depth = 0
    line = 0
    in_str = False
    escape = False
    i = 0
    n = len(content)
    while i < n:
        c = content[i]
        if in_str:
            if escape:
                escape = False
            elif c == "\\":
                escape = True
            elif c == '"':
                in_str = False
            elif c == "\n":
                line += 1
            i += 1
            continue
        if c == ";":
            j = content.find("\n", i)
            if j < 0:
                break
            line += 1
            i = j + 1
            continue
        if c == '"':
            in_str = True
            i += 1
            continue
        if c == "(":
            if depth == 0:
                snippet = content[i:i + 200]
                if re.match(r"\(\s*defun(?:-q)?\s+[\w-]+:[^\s\"(]+", snippet, re.I):
                    out.append(line)
            depth += 1
        elif c == ")":
            if depth > 0:
                depth -= 1
        elif c == "\n":
            line += 1
        i += 1
    return out


def _extract_dependencies(lines):
    require_re = re.compile(r"""\(require\s+(?:\(quote\s+)?[']?([^)]+)\)""")
    deps = []
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith(";") or stripped.startswith('"'):
            continue
        rm = require_re.search(stripped)
        if rm:
            dep_raw = rm.group(1).strip()
            if dep_raw.startswith("("):
                dep_raw = dep_raw[1:].strip()
            deps.append(dep_raw)
    return deps


def parse_func_file(filepath):
    """Parse all top-level namespaced defuns in a .lsp file."""
    with open(filepath, "r", encoding="utf-8", errors="replace") as f:
        content = f.read()
    lines = content.split("\n")
    relpath = os.path.relpath(filepath, SRC_DIR)
    deps = _extract_dependencies(lines)
    results = []

    # Pattern for defun: (defun or defun-q, case-insensitive
    # Function name can contain ->, +, ^, -, etc.
    defun_re = re.compile(
        r"^\s*\(defun(?:-q)?\s+([\w-]+):([^\s\"(]+)\s*(.*)",
        re.IGNORECASE
    )

    for i in _top_level_defun_lines(lines):
        stripped = lines[i].strip()
        m = defun_re.match(stripped)
        if not m:
            continue

        result = {
            "file": relpath,
            "function": None,
            "category": None,
            "original_name": None,
            "params": [],
            "locals": [],
            "description": "",
            "returns": "",
            "examples": [],
            "dependencies": list(deps),
        }

        category = m.group(1).lower()
        name = m.group(2)
        rest = m.group(3).rstrip()

        result["category"] = category
        result["original_name"] = f"{m.group(1)}:{name}"
        result["function"] = f"{category}:{name.lower()}"

        # Check for inline docstring on defun line
        inline_doc = None
        params_part = rest
        if '"' in rest:
            idx = rest.index('"')
            params_part = rest[:idx].strip()
            doc_match = re.search(r'"((?:[^"\\]|\\.)*)"', rest[idx:])
            if doc_match:
                inline_doc = doc_match.group(1)

        # Parse parameter list
        if params_part.startswith("nil") or params_part.startswith("("):
            param_match = re.match(r"\(([^)]*)\)", params_part)
            if param_match:
                param_content = param_match.group(1)
                if "/" in param_content:
                    p, l = param_content.split("/", 1)
                    result["params"] = [x.strip() for x in p.split() if x.strip()]
                    result["locals"] = [x.strip() for x in l.split() if x.strip()]
                else:
                    result["params"] = [
                        x.strip() for x in param_content.split() if x.strip()
                    ]
                    result["locals"] = []
            elif params_part.startswith("nil"):
                result["params"] = []
                result["locals"] = []

        # Collect docstrings from subsequent lines
        if inline_doc is not None:
            result["description"] = inline_doc
            extra = _collect_docstrings(lines, i + 1)
            if extra:
                result["returns"] = extra[0]
                result["examples"] = extra[1:]
        else:
            docs = _collect_docstrings(lines, i + 1)
            if docs:
                result["description"] = docs[0]
            if len(docs) >= 2:
                result["returns"] = docs[1]
            if len(docs) >= 3:
                result["examples"] = docs[2:]

        results.append(result)

    return results


def _manifest_date():
    """Deterministic snapshot date: last commit touching src/, else latest mtime.

    Prevents daily 'make docs' from dirtying functions.json when src is unchanged.
    """
    try:
        out = subprocess.check_output(
            ["git", "-C", ROOT_DIR, "log", "-1", "--format=%cs", "--", "src"],
            text=True, stderr=subprocess.DEVNULL, timeout=5,
        ).strip()
        if out:
            return out
    except Exception:
        pass
    latest = 0.0
    for root, _dirs, files in os.walk(SRC_DIR):
        for f in files:
            if f.endswith(".lsp"):
                try:
                    latest = max(latest, os.path.getmtime(os.path.join(root, f)))
                except OSError:
                    pass
    return (datetime.date.fromtimestamp(latest).isoformat()
            if latest else datetime.date.today().isoformat())


def _ends_with_unescaped_quote(line):
    """True if `line` ends a string literal (last `"` is not escaped by an odd
    number of backslashes).

    Docstring lines like `"example:(f \\"x\\"` end with `\\"` — the final quote
    is *escaped*, so the string continues on the next line. A plain
    endswith('"') check truncates such multi-line examples at the first line
    (350 个示例中 29 个因此被截断，2026-10-26 修复)."""
    if not line.endswith('"'):
        return False
    backslashes = 0
    i = len(line) - 2
    while i >= 0 and line[i] == "\\":
        backslashes += 1
        i -= 1
    return backslashes % 2 == 0


def _collect_docstrings(lines, start):
    """Collect consecutive string literal lines starting from index `start`."""
    docs = []
    j = start
    while j < len(lines):
        ls = lines[j].strip()
        if not ls:
            j += 1
            continue
        # Starts with a double-quote anywhere on line
        if ls.startswith('"'):
            # Single-line string
            if _ends_with_unescaped_quote(ls):
                docs.append(ls[1:-1])
                j += 1
            else:
                # Multi-line string
                full = ls[1:]
                j += 1
                while j < len(lines):
                    inner = lines[j].strip()
                    if _ends_with_unescaped_quote(inner):
                        full += "\n" + inner[:-1]
                        j += 1
                        break
                    else:
                        full += "\n" + inner
                        j += 1
                docs.append(full)
        else:
            break
    return docs


def generate_manifest():
    """Generate the complete JSON manifest."""
    categories = {}
    all_functions = {}
    stats = {"total_files": 0, "total_functions": 0,
             "total_with_docs": 0, "total_without_docs": 0}

    for root, dirs, files in os.walk(SRC_DIR):
        for fname in sorted(files):
            if not fname.endswith(".lsp"):
                continue

            filepath = os.path.join(root, fname)
            stats["total_files"] += 1
            infos = parse_func_file(filepath)
            if not infos:
                # Keep one placeholder for a file without a namespaced top-level defun
                infos = [{
                    "file": os.path.relpath(filepath, SRC_DIR),
                    "function": None, "category": None, "original_name": None,
                    "params": [], "locals": [], "description": "", "returns": "",
                    "examples": [], "dependencies": _extract_dependencies(
                        open(filepath, "r", encoding="utf-8", errors="replace").read().split("\n")),
                }]

            for info in infos:
                cat = info["category"] or "uncategorized"
                if cat not in categories:
                    categories[cat] = {"functions": []}

                func_entry = OrderedDict([
                    ("name", info["function"] or fname.replace(".lsp", "")),
                    ("original_name", info.get("original_name") or info["function"]),
                    ("file", info["file"]),
                    ("params", info["params"]),
                    ("locals", info["locals"]),
                    ("description", info["description"]),
                    ("returns", info["returns"]),
                    ("examples", info["examples"]),
                    ("dependencies", info["dependencies"]),
                ])

                categories[cat]["functions"].append(func_entry)
                stats["total_functions"] += 1

                if info["function"]:
                    all_functions[info["function"]] = func_entry

                if info["description"]:
                    stats["total_with_docs"] += 1
                else:
                    stats["total_without_docs"] += 1

    # Add category-level metadata
    for cat_key, cat_data in categories.items():
        cat_data["count"] = len(cat_data["functions"])

    # Sort categories by name
    sorted_categories = OrderedDict(
        sorted(categories.items(), key=lambda x: x[0])
    )

    # Determine category descriptions from readme functions
    cat_descriptions = {}
    for cat_key, cat_data in sorted_categories.items():
        for func in cat_data["functions"]:
            if func["name"].endswith(":readme"):
                cat_descriptions[cat_key] = func["description"]
                break

    manifest = OrderedDict([
        ("_meta", OrderedDict([
            ("generated", _manifest_date()),
            ("total_categories", len(sorted_categories)),
            ("total_functions", stats["total_functions"]),
            ("total_with_documentation", stats["total_with_docs"]),
            ("total_without_documentation", stats["total_without_docs"]),
            ("description", "@lisp 函数库 - AI Agent 可读清单"),
            ("naming_convention", "category:function-name (e.g. m:gcd, entity:getdxf)"),
            ("dependency_syntax", "(require 'category:*) 或 (require '(cat1:* cat2:*))"),
        ])),
        ("categories", {}),
        ("all_functions", OrderedDict(sorted(all_functions.items()))),
    ])

    # Build categories section with descriptions
    cat_section = OrderedDict()
    for cat_key, cat_data in sorted_categories.items():
        cat_section[cat_key] = OrderedDict([
            ("description", cat_descriptions.get(cat_key, "")),
            ("count", cat_data["count"]),
            ("functions", cat_data["functions"]),
        ])

    manifest["categories"] = cat_section

    return manifest


if __name__ == "__main__":
    manifest = generate_manifest()
    output_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "functions.json")
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)
    print(f"Manifest generated: {output_path}")
    print(f"  Categories: {manifest['_meta']['total_categories']}")
    print(f"  Functions:  {manifest['_meta']['total_functions']}")
    print(f"  With docs:  {manifest['_meta']['total_with_documentation']}")
    print(f"  Without:    {manifest['_meta']['total_without_documentation']}")
