#!/usr/bin/env python3
"""构建 server/data/funlib.json — @lisp 全源函数级功能说明数据（供 agent 意图匹配与执行）。

数据源（按覆盖优先级，同名函数后者胜）：
  base     lib/functions.json（底层函数库，lib/src 解析产物）
           + ~/www/@lisp/functions/fun.desc（393 条调用说明，冲突时 fun.desc 优先）
  kernel   kernel/src/**、kernel/modules/**（有 docstring/prompt 的 defun + pkgman 模块）
  package  packages/*/（85 个应用包：pkg.lsp 元数据 + 全部 defun + 菜单 + 配置 + 热键）

packages/base 是底层库的分发包（与 lib/src 同名函数），其函数已由 base 源覆盖，
不重复收集，只保留包元数据。

每个函数带 match_text（菜单路径+prompt+描述，中文优先）——语义/词法匹配共用的检索文本。
"""

import json
import os
import re
from datetime import datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACKAGES_DIR = os.path.join(ROOT, "packages")
KERNEL_DIR = os.path.join(ROOT, "kernel")
BASE_MANIFEST = os.path.join(ROOT, "lib", "functions.json")
FUN_DESC = os.path.expanduser("~/www/@lisp/functions/fun.desc")
OUT_PATH = os.path.join(ROOT, "server", "data", "funlib.json")

# 与 agent/src/package-catalog.js 同源的乱码检测：命中即丢弃该字段
MOJIBAKE_RE = re.compile(r"\ufffd|\?{3,}|[甯冨眬宸ュ锟烫屯鈥鎴鏄鐨勬]")

PROMPT_CALLS = {"@::prompt", "@:prompt", "@::help", "@:speak", "@::tip", "@::help-tip"}


def looks_mojibake(s):
    return bool(s) and bool(MOJIBAKE_RE.search(s))


def clean_field(v):
    """字段清洗：非字符串 → ''；乱码 → ''（与 agent/src/package-catalog.js 一致）；其余 strip。"""
    if not isinstance(v, str):
        return ""
    return "" if looks_mojibake(v) else v.strip()


# ------------------------------------------------------------ S-表达式读取

def _skip_ws_comments(s, i):
    n = len(s)
    while i < n:
        c = s[i]
        if c in " \t\r\n":
            i += 1
        elif c == ";":
            while i < n and s[i] != "\n":
                i += 1
        else:
            break
    return i


def _read_string(s, i):
    """s[i] == '"'，返回 (字符串, 新位置)。反斜杠转义，其余原样保留。"""
    n = len(s)
    buf = []
    i += 1
    while i < n:
        c = s[i]
        if c == "\\" and i + 1 < n:
            nxt = s[i + 1]
            buf.append({"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}.get(nxt, nxt))
            i += 2
        elif c == '"':
            return "".join(buf), i + 1
        else:
            buf.append(c)
            i += 1
    return "".join(buf), i


def _read_atom(s, i):
    """原子：读到空白/括号/引号为止。

    引号也是终止符——否则 i18n 包裹 (_"标题") 里的 _"标题 会被当成一个原子，
    拆不出里面的字符串。
    """
    n = len(s)
    start = i
    while i < n and s[i] not in " \t\r\n()\"":
        i += 1
    return s[start:i], i


def read_forms(text):
    """逐条产出顶层 S-表达式：list → Python list，字符串 → str，原子 → str（原样）。

    列表用迭代方式解析（stack 存外层、cur 存内层），深层嵌套的形式不会爆调用栈
    ——递归版在 dev-tools/project.lsp 这类 700+ 层嵌套处抛 RecursionError，
    parse_file 会静默丢掉该文件剩余的全部形式。
    顶层未配对的右括号（源文件括号不平衡，如 dev-tools/project.lsp）跳过而不是死循环。
    """
    s = text
    n = len(s)
    i = 0
    while True:
        i = _skip_ws_comments(s, i)
        if i >= n:
            break
        c = s[i]
        if c == "(":
            stack = []
            cur = []
            i += 1
            while True:
                i = _skip_ws_comments(s, i)
                if i >= n:
                    raise ValueError("unterminated list")
                c = s[i]
                if c == "(":
                    stack.append(cur)
                    cur = []
                    i += 1
                elif c == ")":
                    i += 1
                    if stack:
                        inner = cur
                        cur = stack.pop()
                        cur.append(inner)
                    else:
                        break  # 顶层列表完成
                elif c == '"':
                    v, i = _read_string(s, i)
                    cur.append(v)
                else:
                    a, i = _read_atom(s, i)
                    if a:
                        cur.append(a)
            yield cur
        elif c == '"':
            v, i = _read_string(s, i)
            yield v
        elif c == ")":
            # 顶层未配对的右括号：跳过而不是死循环
            i += 1
        else:
            a, i = _read_atom(s, i)
            if a:
                yield a


def parse_file(text):
    """解析整个文件，容错：遇到坏结构时保留已解析到的部分形式。"""
    out = []
    try:
        for form in read_forms(text):
            out.append(form)
    except (ValueError, RecursionError):
        pass
    return out


# ------------------------------------------------------------ 各构造子

SYM_RE = re.compile(r"^[A-Za-z@:][A-Za-z0-9:*_\-]*$")


def first_string_of(args):
    """取参数表里第一个真实字符串。

    处理：'("文本") 引号表、(_ "文本") i18n 标记、跳过 (strcat ...) 这类函数调用。
    """
    for idx, a in enumerate(args):
        if a == "'":
            if idx + 1 < len(args) and isinstance(args[idx + 1], list):
                sub = [x for x in args[idx + 1] if isinstance(x, str) and x != "'"]
                if sub:
                    return sub[0]
            continue
        t = i18n_unwrap(a)  # (_"文本") 包裹
        if t:
            return t
        if isinstance(a, str) and a:
            return a
        if isinstance(a, list) and a:
            # 跳过函数调用（首元素是符号且还有实参，如 (strcat ...)）
            if isinstance(a[0], str) and len(a) > 1 and SYM_RE.match(a[0]):
                continue
            strs = [x for x in a if isinstance(x, str) and x != "'"]
            if strs:
                return strs[0]
    return ""


def parse_defun(form):
    """(defun [-q] name (params / locals) body...) → dict 或 None。

    description：body 第一个形式是字符串（docstring）。
    prompt：body 前 10 个形式里 @::prompt / @:prompt / @::help 等调用的首个字符串
    （命令提示语，用户视角的"这个命令干什么"，意图匹配的主力信号）。
    """
    if not (isinstance(form, list) and form and isinstance(form[0], str)):
        return None
    if form[0].lower() not in ("defun", "defun-q"):
        return None
    if len(form) < 3 or not isinstance(form[1], str):
        return None
    name = form[1]
    if not isinstance(form[2], list):
        return None
    params = []
    for p in form[2]:
        if isinstance(p, str) and p == "/":
            break
        if isinstance(p, str) and p:
            params.append(p)
    body = form[3:]
    description = ""
    for b in body[:3]:
        # docstring：body 首个字符串（跳过 ' 引号原子，它不是文字）
        if isinstance(b, str) and b and not b.startswith("'"):
            description = b
            break
        t = i18n_unwrap(b)  # docstring 用 i18n 包裹: (_"说明")
        if t:
            description = t
            break
    prompt = ""
    for b in body[:10]:
        if isinstance(b, list) and b and isinstance(b[0], str) and b[0].lower() in PROMPT_CALLS:
            prompt = first_string_of(b[1:])
            if prompt:
                break
    return {"name": name, "params": params, "description": description, "prompt": prompt}


def norm_menu_cmd(cmd):
    """菜单项命令归一成函数名：符号 (@text:setup) 或字符串 "(@math:select-number)"。"""
    if isinstance(cmd, str):
        c = cmd.strip()
        if c.startswith("(") and c.endswith(")"):
            c = c[1:-1].strip()
        return c
    if isinstance(cmd, list) and cmd:
        return norm_menu_cmd(cmd[0])
    return ""


def _menu_item_cmd(item):
    """条目命令：("标签" cmd) / ("标签" '(cmd)) / ("标签" "(cmd)")。跳过 ' 前置原子。"""
    for x in item[1:]:
        if x == "'":
            continue
        return norm_menu_cmd(x)
    return ""


def parse_add_menus(form, menus, label_map):
    """(@:add-menus '("标题" ("标签" cmd) ...)) → menus 列表 + 扁平 标签→cmd。

    兼容结构：
      扁平:   '("标题" ("标签" cmd) ...)
      分组:   '(("标题1" ("标签" cmd) ...) ("标题2" ...))
      动态:   (list (strcat "标题" "2") 条目 ...) —— 标题运行时计算，
              只识别能静态算出的 strcat，否则整条跳过（不输出垃圾条目）
    标题/标签支持 i18n 包裹 (_"标题") / (_"标题 更多词")。
    """
    if not (isinstance(form, list) and form and isinstance(form[0], str)):
        return
    if form[0].lower() not in ("@:add-menus", "@::add-menus", "add-menus"):
        return
    arg = form[1]
    if isinstance(arg, str) and arg == "'":
        arg = form[2] if len(form) > 2 else None
    if not isinstance(arg, list) or not arg:
        return

    def add_items(items_src):
        items = []
        for item in items_src:
            if not (isinstance(item, list) and item):
                continue
            label = text_of(item[0])
            if not label or label == "'":
                continue
            cmd = _menu_item_cmd(item)
            if not cmd:
                continue
            items.append({"label": label, "command": cmd})
            label_map[label] = cmd
        return items

    # 动态菜单：首位是裸符号 list（CL 的 list 函数），不是静态标题。
    # 实数据里只有 (list (strcat (_"X") "2") 条目...) 一种，标题可静态拼接。
    first = arg[0]
    if isinstance(first, str) and first.lower() in ("list", "list*", "append"):
        title = ""
        if len(arg) > 1 and isinstance(arg[1], list) and arg[1] and arg[1][0] == "strcat":
            parts = []
            for p in arg[1][1:]:
                if isinstance(p, str):
                    parts.append(p)
                else:
                    t = i18n_unwrap(p)
                    if t:
                        parts.append(t)
            title = "".join(parts)
        if title:
            rest = arg[2:]
            items_src = []
            k = 0
            while k < len(rest):
                if rest[k] == "'":  # 有的源码把条目表整体引号化
                    k += 1
                    if k < len(rest) and isinstance(rest[k], list):
                        items_src.append(rest[k])
                elif isinstance(rest[k], list):
                    items_src.append(rest[k])
                k += 1
            items = add_items(items_src)
            if items:
                menus.append({"title": title, "items": items})
        return

    if isinstance(first, str) or (
            isinstance(first, list)
            and (len(first) == 1 or (first and first[0] == "_"))):
        # 扁平格式：arg[0] 是标题（字符串 / 单元素表 / (_"标题") i18n 包裹）
        groups = [arg]
    else:
        groups = [g for g in arg if isinstance(g, list) and g]

    for group in groups:
        if not (isinstance(group, list) and group):
            continue
        title = text_of(group[0])
        if not title:
            continue
        items = add_items(group[1:])
        if items:
            menus.append({"title": title, "items": items})


def parse_define_config(form, configs):
    """(@:define-config 'name 默认值 "说明") → {name, default, description}。"""
    if not (isinstance(form, list) and form and isinstance(form[0], str)):
        return
    if form[0].lower() not in ("@:define-config", "@::define-config", "define-config"):
        return
    rest = [x for x in form[1:] if x != "'"]
    if not rest or not isinstance(rest[0], str):
        return
    entry = {"name": norm_symbol_text(rest[0]), "default": "", "description": ""}
    for x in rest[1:]:
        if isinstance(x, str):
            if not entry["default"]:
                entry["default"] = x
            else:
                entry["description"] = x
                break
        elif isinstance(x, list):
            t = i18n_unwrap(x)  # 默认值用 i18n 包裹: (_"块名")
            entry["default"] = t if t else json.dumps(x, ensure_ascii=False)
    configs.append(entry)


def parse_cmd_aliases(form, aliases):
    """(setq x:cmds '(("中文标签" CAD命令) ...)) → 标签→命令（cmd-ext 这类命令扩展包）。"""
    if not (isinstance(form, list) and form and len(form) >= 3
            and isinstance(form[0], str) and form[0].lower() == "setq"):
        return
    name = form[1] if isinstance(form[1], str) else ""
    if not name.endswith(":cmds"):
        return
    val = form[2]
    if isinstance(val, str) and val == "'":
        val = form[3] if len(form) > 3 else None
    if not isinstance(val, list):
        return
    for el in val:
        if isinstance(el, list) and len(el) >= 2 and isinstance(el[0], str) and el[0].strip():
            cmd = norm_menu_cmd(el[1])
            if cmd:
                aliases[el[0].strip()] = cmd


def parse_define_hotkey(form, hotkeys):
    """(@:define-hotkey "tts" "(@text:menu-speak)")"""
    if not (isinstance(form, list) and form and isinstance(form[0], str)):
        return
    if form[0].lower() not in ("@:define-hotkey", "@::define-hotkey", "define-hotkey"):
        return
    if len(form) >= 3 and isinstance(form[1], str) and form[1]:
        hotkeys[form[1]] = norm_menu_cmd(form[2])


def norm_symbol_text(a):
    """归一符号/文本原子：去前置 ' 与 _（i18n 标记）、去包裹引号。"""
    if not isinstance(a, str):
        return ""
    s = a.strip()
    if s.startswith("'"):
        s = s[1:]
    if s.startswith("_"):
        s = s[1:]
    if len(s) >= 2 and s.startswith('"') and s.endswith('"'):
        s = s[1:-1]
    return s


def i18n_unwrap(a):
    """解包 i18n 包裹 (_ "文本" ...) → 文本；不是该形状返回 ''。

    源码里 (_"文本") 无空格：分词器把它切成原子 _ + 字符串 文本，
    形成列表 ['_', '文本']（多词标题是 ['_', '文本 更多词']）。
    """
    if isinstance(a, list) and len(a) >= 2 and a[0] == "_":
        parts = [x for x in a[1:] if isinstance(x, str) and x != "'"]
        return " ".join(parts)
    return ""


def text_of(x):
    """文本位归一成字符串：普通字符串 / (_ "…") i18n 包裹 / 单元素表（引号串）。
    认不出返回 ''。"""
    if isinstance(x, str):
        return norm_symbol_text(x)
    if isinstance(x, list):
        t = i18n_unwrap(x)
        if t:
            return t
        if len(x) == 1 and isinstance(x[0], str):
            return norm_symbol_text(x[0])
    return ""


def parse_def_pkg(form):
    """(@:def-pkg '((:NAME . "x") (:FILES "a" "b") ...)) → 小写连字符键 dict。"""
    if not (isinstance(form, list) and form and isinstance(form[0], str)):
        return None
    if form[0].lower() not in ("@:def-pkg", "@::def-pkg", "def-pkg"):
        return None
    arg = form[1]
    if isinstance(arg, str) and arg == "'":
        arg = form[2] if len(form) > 2 else None
    if not isinstance(arg, list):
        return None
    d = {}
    for el in arg:
        if not (isinstance(el, list) and el and isinstance(el[0], str) and el[0].startswith(":")):
            continue
        key = el[0].lstrip(":").lower()
        if len(el) >= 3 and el[1] == ".":
            d[key] = el[2]
        elif len(el) >= 2:
            d[key] = el[1:]
    return d


# ------------------------------------------------------------ 包

def build_package(pdir):
    """解析一个包目录 → (包元数据, 函数表 name→entry, 菜单, 配置, 热键)。"""
    name = os.path.basename(pdir)
    meta = {"name": name}
    lsp_files = [f for f in sorted(os.listdir(pdir)) if f.endswith(".lsp")]

    pkg_lsp = os.path.join(pdir, "pkg.lsp")
    if os.path.exists(pkg_lsp):
        try:
            with open(pkg_lsp, "r", encoding="utf-8", errors="replace") as fh:
                for form in parse_file(fh.read()):
                    d = parse_def_pkg(form)
                    if d:
                        for k, v in d.items():
                            meta[k.replace("_", "-")] = v
                        break
        except OSError:
            pass

    meta["full_name"] = clean_field(meta.get("full-name", "")) or name
    meta["description"] = clean_field(meta.get("description", ""))
    meta["category"] = clean_field(meta.get("category", ""))
    meta["version"] = clean_field(meta.get("version", ""))
    meta["author"] = clean_field(meta.get("author", ""))
    req = meta.get("required", "")
    meta["required"] = clean_field(req) if isinstance(req, str) else ""
    meta["files"] = [x for x in meta.get("files", []) if isinstance(x, str)]

    functions = {}
    menus = []
    configs = []
    hotkeys = {}
    aliases = {}
    label_map = {}

    for f in lsp_files:
        if f == "pkg.lsp":
            continue
        path = os.path.join(pdir, f)
        try:
            with open(path, "r", encoding="utf-8", errors="replace") as fh:
                text = fh.read()
        except OSError:
            continue
        for form in parse_file(text):
            if not isinstance(form, list):
                continue
            d = parse_defun(form)
            if d:
                n = d["name"]
                if n and n not in functions:
                    functions[n] = {
                        "name": n,
                        "file": f,
                        "params": d["params"],
                        "description": clean_field(d["description"]),
                        "prompt": clean_field(d["prompt"]),
                    }
            else:
                parse_add_menus(form, menus, label_map)
                parse_define_config(form, configs)
                parse_define_hotkey(form, hotkeys)
                parse_cmd_aliases(form, aliases)

    return meta, functions, menus, configs, hotkeys, label_map, aliases


# ------------------------------------------------------------ kernel

def build_kernel():
    """kernel/src + kernel/modules：有 docstring/prompt 的 defun，pkgman 模块全收。"""
    functions = {}
    for sub in ("src", "modules"):
        base = os.path.join(KERNEL_DIR, sub)
        if not os.path.isdir(base):
            continue
        for dp, _, fs in os.walk(base):
            for f in sorted(fs):
                if not f.endswith(".lsp"):
                    continue
                rel = os.path.relpath(os.path.join(dp, f), KERNEL_DIR)
                is_pkgman = "pkgman" in rel
                try:
                    with open(os.path.join(dp, f), "r", encoding="utf-8", errors="replace") as fh:
                        text = fh.read()
                except OSError:
                    continue
                for form in parse_file(text):
                    if not isinstance(form, list):
                        continue
                    d = parse_defun(form)
                    if not d or not d["name"]:
                        continue
                    if not (d["description"] or d["prompt"] or is_pkgman):
                        continue
                    if d["name"] not in functions:
                        functions[d["name"]] = {
                            "name": d["name"],
                            "file": rel,
                            "params": d["params"],
                            "description": clean_field(d["description"]),
                            "prompt": clean_field(d["prompt"]),
                        }
    return functions


# ------------------------------------------------------------ base

def parse_fun_desc():
    """fun.desc：CL 列表，每条 (name desc call params returns example) 六个字符串。"""
    out = {}
    if not os.path.exists(FUN_DESC):
        return out
    try:
        with open(FUN_DESC, "r", encoding="utf-8", errors="replace") as fh:
            text = fh.read()
    except OSError:
        return out
    for form in parse_file(text):
        if not isinstance(form, list):
            continue
        for entry in form:
            if not (isinstance(entry, list) and len(entry) >= 3
                    and all(isinstance(x, str) for x in entry[:6])):
                continue
            name = entry[0].lower()
            out[name] = {
                "description": clean_field(entry[1]) if len(entry) > 1 else "",
                "call": clean_field(entry[2]) if len(entry) > 2 else "",
                "params": parse_params_str(entry[3]) if len(entry) > 3 else [],
                "returns": clean_field(entry[4]) if len(entry) > 4 else "",
                "example": clean_field(entry[5]) if len(entry) > 5 else "",
            }
    return out


def parse_params_str(s):
    """'1 files  : 未明确定义;  2 sql  : 未明确定义;  ' → ['files', 'sql']。"""
    if not s:
        return []
    out = []
    for part in s.split(";"):
        m = re.match(r"\s*(\d+)\s+([A-Za-z0-9*:_\-]+)\s*:", part)
        if m:
            out.append(m.group(2))
    return out


def build_base():
    """lib/functions.json 全量 + fun.desc 覆盖（冲突时 fun.desc 优先）。"""
    out = {}
    try:
        with open(BASE_MANIFEST, "r", encoding="utf-8") as fh:
            manifest = json.load(fh)
    except (OSError, ValueError):
        manifest = {}
    for name, fn in (manifest.get("all_functions") or {}).items():
        out[name] = {
            "name": name,
            "file": "lib/src/" + fn.get("file", ""),
            "params": fn.get("params", []),
            "description": clean_field(fn.get("description", "")),
            "returns": clean_field(fn.get("returns", "")),
            "examples": fn.get("examples", []),
            "dependencies": fn.get("dependencies", []),
        }
    for name, e in parse_fun_desc().items():
        if name in out:
            fn = out[name]
            if e["description"]:
                fn["description"] = e["description"]
            if e["params"]:
                fn["params"] = e["params"]
            if e["returns"]:
                fn["returns"] = e["returns"]
            if e["example"]:
                fn["examples"] = [e["example"]]
            if e["call"]:
                fn["call"] = e["call"]
        else:
            out[name] = {
                "name": name,
                "file": "fun.desc",
                "params": e["params"],
                "description": e["description"],
                "returns": e["returns"],
                "examples": [e["example"]] if e["example"] else [],
                "call": e["call"],
            }
    return out


# ------------------------------------------------------------ 组装

def make_match_text(entry):
    """语义/词法匹配共用的检索文本：菜单路径 + prompt + 描述。"""
    parts = []
    if entry.get("menu"):
        parts.append(entry["menu"])
    if entry.get("prompt"):
        parts.append(entry["prompt"])
    if entry.get("description"):
        parts.append(entry["description"])
    return " ".join(parts)


def build():
    base = build_base()
    kernel = build_kernel()

    packages = {}
    pkg_functions = {}   # name → entry（带 package 归属）
    menu_flat = {}       # "标题→标签" → 命令
    label_flat = {}      # 标签 → 命令
    collisions = []

    pkg_dirs = []
    if os.path.isdir(PACKAGES_DIR):
        pkg_dirs = sorted(
            d for d in os.listdir(PACKAGES_DIR)
            if os.path.isdir(os.path.join(PACKAGES_DIR, d)) and not d.startswith("."))

    for d in pkg_dirs:
        pdir = os.path.join(PACKAGES_DIR, d)
        meta, functions, menus, configs, hotkeys, label_map, aliases = build_package(pdir)

        pkg_entry = {
            "name": d,
            "full_name": meta["full_name"],
            "description": meta["description"],
            "category": meta["category"],
            "version": meta["version"],
            "required": meta["required"],
            "author": meta["author"],
            "files": meta["files"],
            "menus": menus,
        }
        if configs:
            pkg_entry["configs"] = configs
        if hotkeys:
            pkg_entry["hotkeys"] = hotkeys
        if aliases:
            pkg_entry["command_aliases"] = dict(sorted(aliases.items()))

        # base 包的函数由 base 源覆盖，只留元数据
        collect = d != "base"
        if collect:
            for name, fn in functions.items():
                fn = dict(fn)
                fn["source"] = "package"
                fn["package"] = d
                for m in menus:
                    for it in m["items"]:
                        # 菜单命令与 defun 名大小写常不一致（468/2270 包 defun 是混合大小写）
                        if it["command"].lower() == name.lower():
                            fn["menu"] = m["title"] + "→" + it["label"]
                            label_flat.setdefault(it["label"], name)
                            menu_flat[m["title"] + "→" + it["label"]] = name
                            break
                    if fn.get("menu"):
                        break
                pkg_functions[name] = fn
        pkg_entry["function_count"] = len(functions) if collect else None
        if collect:
            pkg_entry["functions"] = sorted(functions.keys())
        packages[d] = pkg_entry

    # 全局合并：package > kernel > base（后者覆盖前者），统计冲突
    all_functions = {}
    for name, fn in base.items():
        fn = dict(fn)
        fn["source"] = "base"
        all_functions[name] = fn
    for name, fn in kernel.items():
        fn = dict(fn)
        fn["source"] = "kernel"
        if name in all_functions:
            collisions.append(name)
        all_functions[name] = fn
    for name, fn in pkg_functions.items():
        if name in all_functions:
            collisions.append(name)
        all_functions[name] = fn

    # match_text 最后统一生成（菜单归属在合并后才确定）
    for name, fn in all_functions.items():
        fn["match_text"] = make_match_text(fn)

    # 菜单归属补到 base/kernel 函数上（若菜单命令指向它们，大小写不敏感）
    lower_names = {k.lower(): k for k in all_functions}
    for mkey, cmd in menu_flat.items():
        real = lower_names.get(cmd.lower())
        if real and not all_functions[real].get("menu"):
            all_functions[real]["menu"] = mkey
            all_functions[real]["match_text"] = make_match_text(all_functions[real])

    total = len(all_functions)
    by_source = {}
    for fn in all_functions.values():
        by_source[fn["source"]] = by_source.get(fn["source"], 0) + 1
    menu_items = sum(len(m["items"]) for p in packages.values()
                     for m in (p.get("menus") or []))

    result = {
        "_meta": {
            "generated": datetime.now().isoformat(timespec="seconds"),
            "version": 2,
            "description": "@lisp 全源函数级功能说明（base 函数库 + 内核 + 应用包），供 agent 意图匹配与执行",
            "total_functions": total,
            "by_source": by_source,
            "total_packages": len(packages),
            "total_menu_items": menu_items,
            "total_menu_commands": len(menu_flat),
            "name_collisions": collisions,
            "sources": {
                "base": "lib/functions.json + ~/www/@lisp/functions/fun.desc",
                "kernel": "kernel/{src,modules}/**/*.lsp",
                "package": "packages/*/*.lsp + pkg.lsp",
            },
            # fun.desc 是开发机上的机器相关文件；缺失时 base 源少 393 条调用说明，
            # 输出与开发机不一致，这里显式记录以便发现漂移
            "fun_desc_present": os.path.exists(FUN_DESC),
        },
        "all_functions": dict(sorted(all_functions.items())),
        "packages": {k: packages[k] for k in sorted(packages)},
        "menus": dict(sorted(menu_flat.items())),
        "menu_labels": dict(sorted(label_flat.items())),
    }
    return result


def main():
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    result = build()
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(result, fh, ensure_ascii=False, indent=1)
    m = result["_meta"]
    size_kb = os.path.getsize(OUT_PATH) / 1024
    print(f"funlib.json 已生成: {OUT_PATH} ({size_kb:.0f} KB)")
    print(f"  函数总数: {m['total_functions']}  {m['by_source']}")
    print(f"  包: {m['total_packages']}  菜单项: {m['total_menu_items']}  菜单命令: {m['total_menu_commands']}")
    if m["name_collisions"]:
        print(f"  同名冲突: {len(m['name_collisions'])} 个: {m['name_collisions'][:10]}")
    if not m.get("fun_desc_present"):
        print(f"  注意: 未找到 {FUN_DESC} —— base 源缺少 fun.desc 的调用说明，输出与开发机不一致")


if __name__ == "__main__":
    main()
