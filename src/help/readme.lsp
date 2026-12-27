(defun help:readme ()
  "帮助系统（多渠道）：从 .lsp 源码 docstring 生成条目，并渲染为 text/markdown/html/json。"
  "nil"
  "(help:readme)"
  (princ (strcat "帮助系统（多渠道）：\n"
                 "  (help:from-file \"src/string/split.lsp\")   解析源码文档\n"
                 "  (help:from-dir \"src/string\")               批量解析目录\n"
                 "  (help:usage entry)                         生成用法行\n"
                 "  (help:render entry \"text\")                 命令行文本\n"
                 "  (help:render entry \"markdown\")             文档/Markdown\n"
                 "  (help:render entry \"html\")                 Web/HTML\n"
                 "  (help:render entry \"json\")                 IDE/LSP/MCP/Agent\n"
                 "  (help:search entries \"split\")              关键字检索\n"))
  (princ))
