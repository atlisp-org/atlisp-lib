(defun lsp:completion-item (entry / name usage doc)
  "将帮助条目转换为 LSP CompletionItem（kind=3 函数），供编辑器补全使用。"
  "CompletionItem 关联表；无效条目返回 nil"
  "(lsp:completion-item (help:from-file \"src/string/split.lsp\"))"
  (if (or (null help:field) (null help:usage) (null help:format-markdown))
      (require 'help:*))
  (setq name (help:field entry "name")
        usage (help:usage entry)
        doc (help:format-markdown entry))
  (if (or (null name) (not (eq (type name) 'STR)) (= name "") (null usage))
      nil
      (progn
        (setq doc (if doc doc ""))
        (list (cons "label" name)
              (cons "kind" 3)
              (cons "detail" usage)
              (cons "sortText" name)
              (cons "documentation"
                    (list (cons "kind" "markdown")
                          (cons "value" doc)))))))
