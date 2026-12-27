(defun help:format-json (entry)
  "将帮助条目渲染为 JSON 渠道输出（IDE/LSP/MCP/Agent 消费）。"
  "JSON 字符串；无效条目返回 nil"
  "(help:format-json (help:from-file \"src/string/split.lsp\"))"
  (if (and (listp entry) (help:field entry "name"))
      (progn
        (if (null json:encode)
            (require 'json:*))
        (json:encode entry))))
