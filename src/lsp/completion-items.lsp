(defun lsp:completion-items (entries / res item)
  "将帮助条目列表批量转换为 LSP CompletionItem 列表（跳过无效条目）。"
  "CompletionItem 列表；无有效条目返回 nil"
  "(lsp:completion-items (help:from-dir \"src/string\"))"
  (if (null lsp:completion-item)
      (require 'lsp:*))
  (if (or (null entries) (not (listp entries)))
      nil
      (progn
        (setq res nil)
        (foreach entry entries
          (setq item (lsp:completion-item entry))
          (if item
              (setq res (cons item res))))
        (reverse res))))
