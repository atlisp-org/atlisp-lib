;;; test-help.lsp - help 命名空间（多渠道帮助系统）测试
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
(load "src/help/escape-html")
(load "src/help/format-text")
(load "src/help/format-markdown")
(load "src/help/format-html")
(load "src/help/format-json")
(load "src/help/render")
(load "src/help/search")

(defun test:help-entry ()
  "构造帮助系统测试用条目。"
  (list (cons "name" "demo:add")
        (cons "params" '("a" "b"))
        (cons "locals" nil)
        (cons "description" "两数相加")
        (cons "returns" "和")
        (cons "examples" '("(demo:add 1 2)"))))

(defun test:help-run ()
  "运行帮助系统测试套件。"
  (test:suite 'help)

  (test:add-case 'help 'field-string-key
    '(lambda () (help:field (test:help-entry) "name"))
    "demo:add")

  (test:add-case 'help 'field-symbol-key
    '(lambda () (help:field (test:help-entry) 'description))
    "两数相加")

  (test:add-case 'help 'field-missing
    '(lambda () (help:field (test:help-entry) "missing"))
    nil)

  (test:add-case 'help 'read-defun-basic
    '(lambda ()
       (setq form (help:read-defun
                   (strcat ";; )" (chr 10)
                           "(defun demo:f (a) \"desc\" a)")))
       (list (car form) (eq (cadr form) 'demo:f)
             (caddr form) (cadddr form)))
    (list 'defun T '(a) "desc"))

  (test:add-case 'help 'read-defun-none
    '(lambda () (help:read-defun "(setq a 1)"))
    nil)

  (test:add-case 'help 'from-file-parse
    '(lambda ()
       (setq tmp (vl-filename-mktemp "help-test" "" ".lsp")
             fp (open tmp "w"))
       (write-line ";; comment ) \"" fp)
       (write-line "#| block ) |#" fp)
       (write-line "(defun demo:add (a b / c)" fp)
       (write-line "  \"两数相加 \\\"ok\\\"\"" fp)
       (write-line "  \"和\"" fp)
       (write-line "  \"(demo:add 1 2)\"" fp)
       (write-line "  (+ a b))" fp)
       (close fp)
       (setq entry (help:from-file tmp))
       (vl-file-delete tmp)
       (list (help:field entry "name")
             (help:field entry "params")
             (help:field entry "locals")
             (help:field entry "description")
             (help:field entry "returns")
             (help:field entry "examples")))
    '("demo:add" ("a" "b") ("c") "两数相加 \"ok\"" "和"
      ("(demo:add 1 2)")))

  (test:add-case 'help 'from-file-missing
    '(lambda () (help:from-file "Z:/__no_such_help_file__.lsp"))
    nil)

  (test:add-case 'help 'from-dir-missing
    '(lambda () (help:from-dir "Z:/__no_such_help_dir__"))
    nil)

  (test:add-case 'help 'from-dir-src
    '(lambda ()
       (setq entries (help:from-dir "src/help"))
       (and (listp entries) (>= (length entries) 10)))
    T)

  (test:add-case 'help 'usage-basic
    '(lambda () (help:usage (test:help-entry)))
    "(demo:add a b)")

  (test:add-case 'help 'usage-nil
    '(lambda () (help:usage nil))
    nil)

  (test:add-case 'help 'escape-html
    '(lambda () (help:escape-html "<a&b> \"x\""))
    "&lt;a&amp;b&gt; &quot;x&quot;")

  (test:add-case 'help 'format-text
    '(lambda () (help:format-text (test:help-entry)))
    (string:from-list
     (list "(demo:add a b)"
           "说明: 两数相加"
           "返回: 和"
           "示例:"
           "  (demo:add 1 2)")
     "\n"))

  (test:add-case 'help 'format-markdown
    '(lambda () (help:format-markdown (test:help-entry)))
    (string:from-list
     (list "# demo:add"
           ""
           "**用法**: `(demo:add a b)`"
           ""
           "**说明**: 两数相加"
           ""
           "**返回**: 和"
           ""
           "**示例**:"
           ""
           "```lisp"
           "(demo:add 1 2)"
           "```")
     "\n"))

  (test:add-case 'help 'format-html
    '(lambda () (help:format-html (test:help-entry)))
    (string:from-list
     (list "<div class=\"atlisp-help\">"
           "  <h3>demo:add</h3>"
           "  <pre><code>(demo:add a b)</code></pre>"
           "  <p><strong>说明</strong>: 两数相加</p>"
           "  <p><strong>返回</strong>: 和</p>"
           "  <p><strong>示例</strong>:</p>"
           "  <pre><code>(demo:add 1 2)</code></pre>"
           "</div>")
     "\n"))

  (test:add-case 'help 'format-json-roundtrip
    '(lambda ()
       (setq parsed (json:decode (help:format-json (test:help-entry))))
       (list (help:field parsed "name")
             (help:field parsed "params")))
    '("demo:add" ("a" "b")))

  (test:add-case 'help 'render-dispatch
    '(lambda ()
       (list (equal (help:render (test:help-entry) "text")
                    (help:format-text (test:help-entry)))
             (equal (help:render (test:help-entry) 'md)
                    (help:format-markdown (test:help-entry)))
             (equal (help:render (test:help-entry) "web")
                    (help:format-html (test:help-entry)))
             (equal (help:render (test:help-entry) "lsp")
                    (help:format-json (test:help-entry)))))
    '(T T T T))

  (test:add-case 'help 'render-unknown
    '(lambda () (help:render (test:help-entry) "unknown"))
    nil)

  (test:add-case 'help 'search-name
    '(lambda ()
       (setq entries
             (list (test:help-entry)
                   (list (cons "name" "string:split")
                         (cons "description" "拆分字符串")))
             res (help:search entries "split"))
       (list (length res) (help:field (car res) "name")))
    '(1 "string:split"))

  (test:add-case 'help 'search-description
    '(lambda ()
       (setq entries
             (list (test:help-entry)
                   (list (cons "name" "string:split")
                         (cons "description" "拆分字符串")))
             res (help:search entries "两数"))
       (list (length res) (help:field (car res) "name")))
    '(1 "demo:add"))

  (test:add-case 'help 'search-empty-keyword
    '(lambda ()
       (help:search (list (test:help-entry) (test:help-entry)) ""))
    (list (test:help-entry) (test:help-entry)))

  (test:run-all))
(test:help-run)
