;;; test-lsp.lsp - lsp 命名空间（编辑器语言服务协议数据生成）测试
(load "src/test/init")
(load "src/test/suite")
(load "src/test/add-case")
(load "src/test/run-case")
(load "src/test/run-suite")
(load "src/test/run-all")
(load "src/test/assert-equal")
(load "src/string/from-list")
(load "src/string/subst-all")
(load "src/string/format")
(load "src/list/equal")
(load "src/json/escape")
(load "src/json/encode")
(load "src/json/decode")
(load "src/help/field")
(load "src/help/read-defun")
(load "src/help/from-file")
(load "src/help/from-dir")
(load "src/help/usage")
(load "src/help/format-markdown")
(load "src/help/format-json")
(load "src/lsp/completion-item")
(load "src/lsp/completion-items")
(load "src/lsp/hover")
(load "src/lsp/signature-help")
(load "src/lsp/capabilities")
(load "src/lsp/initialize-result")
(load "src/lsp/manifest")
(load "src/lsp/manifest-json")

(defun test:lsp-entry ()
  "构造语言服务测试用帮助条目。"
  (list (cons "name" "demo:add")
        (cons "params" '("a" "b"))
        (cons "locals" nil)
        (cons "description" "两数相加")
        (cons "returns" "和")
        (cons "examples" '("(demo:add 1 2)"))))

(defun test:lsp-entry-no-params ()
  "构造无参数函数测试用帮助条目。"
  (list (cons "name" "demo:hello")
        (cons "params" nil)
        (cons "locals" nil)
        (cons "description" "打招呼")
        (cons "returns" "")
        (cons "examples" nil)))

(defun test:lsp-run ()
  "运行语言服务协议数据生成测试套件。"
  (test:suite 'lsp)

  (test:add-case 'lsp 'completion-item-basic
    '(lambda ()
       (setq item (lsp:completion-item (test:lsp-entry))
             doc (help:field item "documentation"))
       (list (help:field item "label")
             (help:field item "kind")
             (help:field item "detail")
             (help:field item "sortText")
             (help:field doc "kind")
             (not (null (vl-string-search "两数相加"
                                          (help:field doc "value"))))))
    '("demo:add" 3 "(demo:add a b)" "demo:add" "markdown" T))

  (test:add-case 'lsp 'completion-item-invalid
    '(lambda () (lsp:completion-item nil))
    nil)

  (test:add-case 'lsp 'hover-basic
    '(lambda ()
       (setq hover (lsp:hover (test:lsp-entry))
             contents (help:field hover "contents"))
       (list (help:field contents "kind")
             (not (null (vl-string-search "# demo:add"
                                          (help:field contents "value"))))
             (not (null (vl-string-search "两数相加"
                                          (help:field contents "value"))))))
    '("markdown" T T))

  (test:add-case 'lsp 'hover-invalid
    '(lambda () (lsp:hover nil))
    nil)

  (test:add-case 'lsp 'signature-help-basic
    '(lambda ()
       (setq sh (lsp:signature-help (test:lsp-entry) 1)
             sig (car (help:field sh "signatures"))
             params (help:field sig "parameters"))
       (list (length (help:field sh "signatures"))
             (help:field sig "label")
             (help:field sig "documentation")
             (mapcar (function (lambda (p) (help:field p "label"))) params)
             (help:field sh "activeSignature")
             (help:field sh "activeParameter")))
    (list 1 "(demo:add a b)" "两数相加" '("a" "b") 0 1))

  (test:add-case 'lsp 'signature-help-clamp
    '(lambda ()
       (list (help:field (lsp:signature-help (test:lsp-entry) 9)
                         "activeParameter")
             (help:field (lsp:signature-help (test:lsp-entry) nil)
                         "activeParameter")
             (help:field (lsp:signature-help (test:lsp-entry) -3)
                         "activeParameter")))
    '(1 0 0))

  (test:add-case 'lsp 'signature-help-no-params
    '(lambda ()
       (setq sh (lsp:signature-help (test:lsp-entry-no-params) 2)
             sig (car (help:field sh "signatures")))
       (list (help:field sig "label")
             (help:field sig "parameters")
             (help:field sh "activeParameter")))
    '("(demo:hello)" nil 0))

  (test:add-case 'lsp 'signature-help-invalid
    '(lambda () (lsp:signature-help nil 0))
    nil)

  (test:add-case 'lsp 'capabilities
    '(lambda ()
       (setq caps (lsp:capabilities)
             comp (help:field caps "completionProvider")
             sigh (help:field caps "signatureHelpProvider"))
       (list (help:field caps "textDocumentSync")
             (help:field caps "hoverProvider")
             (help:field caps "documentSymbolProvider")
             (help:field comp "triggerCharacters")
             (help:field sigh "triggerCharacters")))
    (list 1 T T '(":" "+" "-" "*") '("(" " ")))

  (test:add-case 'lsp 'initialize-result
    '(lambda ()
       (setq lsp-res (lsp:initialize-result "1.2.0")
             info (help:field lsp-res "serverInfo")
             caps (help:field lsp-res "capabilities")
             def (lsp:initialize-result nil))
       (list (help:field info "name")
             (help:field info "version")
             (help:field caps "hoverProvider")
             (help:field (help:field def "serverInfo") "version")))
    '("@lisp" "1.2.0" T "1.0.0"))

  (test:add-case 'lsp 'completion-items
    '(lambda ()
       (setq sub-entry (list (cons "name" "demo:sub")
                             (cons "params" '("x" "y"))
                             (cons "description" "两数相减"))
             items (lsp:completion-items
                    (list (test:lsp-entry) nil sub-entry)))
       (list (length items)
             (help:field (car items) "label")
             (help:field (cadr items) "label")
             (lsp:completion-items nil)))
    '(2 "demo:add" "demo:sub" nil))

  (test:add-case 'lsp 'manifest
    '(lambda ()
       (setq man (lsp:manifest "src/lsp" "3.0.0")
             init (help:field man "initializeResult")
             entries (help:field man "entries")
             items (help:field man "completions"))
       (list (help:field man "name")
             (help:field man "version")
             (help:field (help:field init "capabilities") "hoverProvider")
             (and (listp entries) (>= (length entries) 8))
             (= (length entries) (length items))))
    '("@lisp" "3.0.0" T T T))

  (test:add-case 'lsp 'manifest-empty
    '(lambda () (lsp:manifest "Z:/__no_such_lsp_dir__" "1.0.0"))
    nil)

  (test:add-case 'lsp 'manifest-json-roundtrip
    '(lambda ()
       (setq parsed (json:decode (lsp:manifest-json "src/help" "2.0.0"))
             init (help:field parsed "initializeResult")
             caps (help:field init "capabilities")
             items (help:field parsed "completions"))
       (list (help:field parsed "name")
             (help:field parsed "version")
             (help:field (help:field init "serverInfo") "name")
             (help:field caps "hoverProvider")
             (if (and (listp items) (>= (length items) 10)) T)))
    '("@lisp" "2.0.0" "@lisp" T T))

  (test:add-case 'lsp 'manifest-json-empty
    '(lambda () (lsp:manifest-json "Z:/__no_such_lsp_dir__" "1.0.0"))
    nil)

  (test:run-all))
(test:lsp-run)
