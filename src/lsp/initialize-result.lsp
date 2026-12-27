(defun lsp:initialize-result (version / ver)
  "生成 LSP initialize 响应结果（capabilities + serverInfo），version 为空用 1.0.0。"
  "InitializeResult 关联表"
  "(lsp:initialize-result \"1.2.0\")"
  (if (null lsp:capabilities)
      (require 'lsp:*))
  (setq ver (if (and (eq (type version) 'STR) (/= version ""))
                version
                "1.0.0"))
  (list (cons "capabilities" (lsp:capabilities))
        (cons "serverInfo"
              (list (cons "name" "@lisp")
                    (cons "version" ver)))))
