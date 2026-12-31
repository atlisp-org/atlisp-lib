(defun lsp:hover (entry / doc)
  "将帮助条目转换为 LSP Hover（Markdown MarkupContent），供悬停提示使用。"
  "Hover 关联表；无效条目返回 nil"
  "(lsp:hover (help:from-file \"src/string/split.lsp\"))"
  (if (null help:format-markdown)
      (require 'help:*))
  (setq doc (help:format-markdown entry))
  (if doc
      (list (cons "contents"
                  (list (cons "kind" "markdown")
                        (cons "value" doc))))))
