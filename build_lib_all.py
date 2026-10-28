#!/usr/bin/env python3
"""从 lib/src/ 生成合并的 lib-all.lsp。

规则：
  1. 去掉所有注释（`;` 行注释、`#| |#` 块注释），保留字符串（docstring 保留）
  2. 只保留顶层 `(defun ...)` 形式，丢弃 `(vl-load-com)`、`(setq alias ...)` 等非函数定义
  3. 每个函数单独校验括号平衡，不平衡的跳过并报告
  4. 按 命名空间/文件名 排序输出，保证每次构建结果稳定

用法：
  python3 build_lib_all.py                 # 输出到 dist/lib-all.lsp
  python3 build_lib_all.py -o /tmp/x.lsp   # 指定输出
  python3 build_lib_all.py --check         # 只统计不写文件
"""

import argparse
import os
import re
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.join(ROOT, "src")
DEFAULT_OUT = os.path.join(ROOT, "dist", "lib-all.lsp")


def strip_comments(src):
    """移除行注释/块注释，字符串原样保留。"""
    out = []
    i, n = 0, len(src)
    in_str = esc = in_block = False
    while i < n:
        c = src[i]
        if in_block:
            if src.startswith("|#", i):
                in_block = False
                i += 2
                continue
            i += 1
            continue
        if in_str:
            out.append(c)
            if esc:
                esc = False
            elif c == "\\":
                esc = True
            elif c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if src.startswith("#|", i):
            in_block = True
            i += 2
            continue
        if c == ";":
            while i < n and src[i] != "\n":
                i += 1
            continue
        out.append(c)
        i += 1
    return "".join(out)


def top_level_forms(text):
    """返回 (顶层 form 列表, 结尾深度)。字符串已被正确处理。"""
    forms, depth, start = [], 0, None
    in_str = esc = False
    for i, c in enumerate(text):
        if in_str:
            if esc:
                esc = False
            elif c == "\\":
                esc = True
            elif c == '"':
                in_str = False
            continue
        if c == '"':
            in_str = True
            continue
        if c == "(":
            if depth == 0:
                start = i
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0 and start is not None:
                forms.append(text[start:i + 1])
                start = None
            elif depth < 0:
                depth = 0
    return forms, depth


# defun 与 defun-q 都是函数定义（后者用于把函数体存成表）
DEFUN_RE = re.compile(r"^\(\s*defun(?:-q)?\s+([^\s()]+)", re.I | re.S)


def tidy(form):
    """去掉行尾空白与多余空行。"""
    lines = [l.rstrip() for l in form.split("\n")]
    while lines and not lines[-1]:
        lines.pop()
    return "\n".join(lines)


def build(src_dir):
    entries, skipped, dropped = [], [], []
    for dirpath, _dirnames, filenames in os.walk(src_dir):
        for name in sorted(filenames):
            if not name.endswith(".lsp"):
                continue
            path = os.path.join(dirpath, name)
            rel = os.path.relpath(path, src_dir).replace(os.sep, "/")
            with open(path, encoding="utf-8") as f:
                src = f.read().lstrip("\ufeff")
            forms, depth = top_level_forms(strip_comments(src))
            kept = 0
            for form in forms:
                m = DEFUN_RE.match(form.lstrip())
                if not m:
                    dropped.append((rel, form.strip().split("\n")[0][:60]))
                    continue
                entries.append((rel, m.group(1), tidy(form)))
                kept += 1
            if kept == 0:
                skipped.append((rel, "无 defun 形式"))
            elif depth != 0:
                skipped.append((rel, "括号不平衡 depth=%+d" % depth))
    entries.sort(key=lambda e: (e[0], e[1]))
    return entries, skipped, dropped


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("-o", "--output", default=DEFAULT_OUT)
    ap.add_argument("-s", "--src", default=SRC_DIR)
    ap.add_argument("--check", action="store_true", help="只统计，不写文件")
    ap.add_argument("-q", "--quiet", action="store_true")
    args = ap.parse_args()

    entries, skipped, dropped = build(args.src)
    body = "\n\n".join(e[2] for e in entries) + "\n"

    if not args.check:
        os.makedirs(os.path.dirname(args.output), exist_ok=True)
        with open(args.output, "w", encoding="utf-8", newline="\n") as f:
            f.write(body)

    if not args.quiet:
        print(f"源目录      : {args.src}")
        print(f"函数数      : {len(entries)}")
        print(f"输出        : {len(body.encode('utf-8'))} bytes"
              + ("" if args.check else f" -> {args.output}"))
        print(f"丢弃的非 defun 形式: {len(dropped)}")
        for rel, head in dropped[:10]:
            print(f"    - {rel}: {head}")
        if len(dropped) > 10:
            print(f"    ... 其余 {len(dropped) - 10} 个")
        print(f"跳过的文件  : {len(skipped)}")
        for rel, why in skipped[:20]:
            print(f"    - {rel}: {why}")
        if len(skipped) > 20:
            print(f"    ... 其余 {len(skipped) - 20} 个")
    return 0


if __name__ == "__main__":
    sys.exit(main())
