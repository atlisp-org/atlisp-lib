(defun lsp:capabilities ()
  "生成 @lisp 语言服务的 LSP ServerCapabilities 关联表。"
  "ServerCapabilities 关联表"
  "(lsp:capabilities)"
  (list (cons "textDocumentSync" 1)
        (cons "completionProvider"
              (list (cons "triggerCharacters" '(":" "+" "-" "*"))))
        (cons "hoverProvider" T)
        (cons "signatureHelpProvider"
              (list (cons "triggerCharacters" '("(" " "))))
        (cons "documentSymbolProvider" T)))
