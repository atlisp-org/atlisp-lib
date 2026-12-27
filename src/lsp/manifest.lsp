(defun lsp:manifest (dir version / entries items ver)
  "扫描目录生成编辑器语言服务清单（initializeResult + completions + entries）。"
  "LSP 清单关联表；目录下无有效函数时返回 nil"
  "(lsp:manifest \"src/string\" \"1.0.0\")"
  (if (or (null help:from-dir) (null lsp:completion-items)
          (null lsp:initialize-result))
      (require '(help:* lsp:*)))
  (setq entries (help:from-dir dir)
        items (lsp:completion-items entries))
  (if items
      (progn
        (setq ver (if (and (eq (type version) 'STR) (/= version ""))
                      version
                      "1.0.0"))
        (list (cons "name" "@lisp")
              (cons "version" ver)
              (cons "initializeResult" (lsp:initialize-result ver))
              (cons "completions" items)
              (cons "entries" entries)))))
