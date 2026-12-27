(defun lsp:manifest-json (dir version / data)
  "扫描目录并将 LSP 清单编码为 JSON 字符串，供编辑器/语言服务直接读取。"
  "JSON 字符串；目录下无有效函数时返回 nil"
  "(lsp:manifest-json \"src/string\" \"1.0.0\")"
  (if (or (null json:encode) (null lsp:manifest))
      (require '(json:* lsp:*)))
  (setq data (lsp:manifest dir version))
  (if data
      (json:encode data)))
