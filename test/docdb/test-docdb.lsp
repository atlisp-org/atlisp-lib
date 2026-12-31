;;; test-docdb.lsp - docdb 命名空间（自动生成文档数据库）测试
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
(load "src/docdb/record")
(load "src/docdb/from-entries")
(load "src/docdb/list-files")
(load "src/docdb/from-dir")
(load "src/docdb/from-tree")
(load "src/docdb/records")
(load "src/docdb/record-text")
(load "src/docdb/join-text")
(load "src/docdb/sql-escape")
(load "src/docdb/sql-quote")
(load "src/docdb/sql")
(load "src/docdb/stats")
(load "src/docdb/build")
(load "src/docdb/save")
(load "src/docdb/load")
(load "src/docdb/get")
(load "src/docdb/query")
(load "src/docdb/readme")

(defun test:docdb-entry ()
  "构造文档数据库测试用帮助条目（string:split）。"
  (list (cons "name" "string:split")
        (cons "params" '("str" "separator"))
        (cons "locals" nil)
        (cons "description" "拆分字符串")
        (cons "returns" "字符串列表")
        (cons "examples" '("(string:split \"a;b\" \";\")"))
        (cons "file" "src/string/split.lsp")))

(defun test:docdb-add ()
  "构造文档数据库测试用帮助条目（demo:add）。"
  (list (cons "name" "demo:add")
        (cons "params" '("a" "b"))
        (cons "locals" nil)
        (cons "description" "两数相加")
        (cons "returns" "和")
        (cons "examples" '("(demo:add 1 2)"))
        (cons "file" "demo/add.lsp")))

(defun test:docdb-run ()
  "运行文档数据库测试套件。"
  (test:suite 'docdb)

  (test:add-case 'docdb 'record-basic
    '(lambda ()
       (setq rec (docdb:record (test:docdb-entry)))
       (list (help:field rec "name")
             (help:field rec "namespace")
             (help:field rec "usage")
             (help:field rec "params")
             (help:field rec "description")
             (help:field rec "file")))
    '("string:split" "string" "(string:split str separator)"
      ("str" "separator") "拆分字符串" "src/string/split.lsp"))

  (test:add-case 'docdb 'record-no-name
    '(lambda ()
       (list (docdb:record nil)
             (docdb:record (list (cons "name" "")))))
    '(nil nil))

  (test:add-case 'docdb 'record-no-namespace
    '(lambda ()
       (setq rec (docdb:record (list (cons "name" "plain")
                                     (cons "description" "无命名空间"))))
       (list (help:field rec "namespace")
             (help:field rec "description")))
    '("" "无命名空间"))

  (test:add-case 'docdb 'from-entries-sort-dedupe
    '(lambda ()
       (setq recs (docdb:from-entries
                   (list nil (test:docdb-entry) (test:docdb-entry)
                         (test:docdb-add))))
       (list (length recs)
             (help:field (car recs) "name")
             (help:field (cadr recs) "name")))
    '(2 "demo:add" "string:split"))

  (test:add-case 'docdb 'from-entries-invalid
    '(lambda ()
       (list (docdb:from-entries nil)
             (docdb:from-entries 5)))
    '(nil nil))

  (test:add-case 'docdb 'list-files-missing
    '(lambda () (docdb:list-files "Z:/__no_such_docdb_dir__"))
    nil)

  (test:add-case 'docdb 'list-files-src
    '(lambda ()
       (setq files (docdb:list-files "src/help"))
       (list (and (listp files) (>= (length files) 13))
             (vl-string-search "escape-html.lsp" (car files))))
    (list T 0))

  (test:add-case 'docdb 'list-files-tree
    '(lambda ()
       (setq files (docdb:list-files "src"))
       (and (listp files) (>= (length files) 100)))
    T)

  (test:add-case 'docdb 'from-dir-src
    '(lambda ()
       (setq recs (docdb:from-dir "src/help"))
       (list (>= (length recs) 13)
             (help:field (car recs) "name")
             (help:field (car recs) "namespace")))
    (list T "help:escape-html" "help"))

  (test:add-case 'docdb 'from-dir-missing
    '(lambda () (docdb:from-dir "Z:/__no_such_docdb_dir__"))
    nil)

  (test:add-case 'docdb 'from-tree-src
    '(lambda ()
       (setq recs (docdb:from-tree "src/help"))
       (list (and (listp recs) (>= (length recs) 13))
             (help:field (car recs) "usage")))
    (list T "(help:escape-html str)"))

  (test:add-case 'docdb 'from-tree-missing
    '(lambda () (docdb:from-tree "Z:/__no_such_docdb_dir__"))
    nil)

  (test:add-case 'docdb 'records-helper
    '(lambda ()
       (setq db (docdb:build "src/help" "1.0.0")
             recs (help:field db "records"))
       (list (equal (docdb:records db) recs)
             (equal (docdb:records recs) recs)
             (docdb:records nil)))
    '(T T nil))

  (test:add-case 'docdb 'build-basic
    '(lambda ()
       (setq db (docdb:build "src/help" "2.0.0")
             db2 (docdb:build "src/help" nil "custom"))
       (list (help:field db "schema")
             (help:field db "version")
             (help:field db "source")
             (>= (help:field db "count") 13)
             (= (help:field db "count")
                (length (docdb:records db)))
             (help:field db2 "version")
             (help:field db2 "source")))
    '("atlisp-docdb" "2.0.0" "src/help" T T "1.0.0" "custom"))

  (test:add-case 'docdb 'build-missing
    '(lambda () (docdb:build "Z:/__no_such_docdb_dir__"))
    nil)

  (test:add-case 'docdb 'stats-basic
    '(lambda ()
       (setq recs
             (list (docdb:record (test:docdb-entry))
                   (docdb:record (test:docdb-add))
                   (docdb:record (list (cons "name" "demo:plain")
                                       (cons "description" "")
                                       (cons "namespace" "demo")))
                   nil)
             st (docdb:stats recs)
             ns (help:field st "namespaces"))
       (list (help:field st "total")
             (help:field st "documented")
             (help:field st "undocumented")
             (mapcar 'car ns)
             (mapcar 'cdr ns)))
    '(3 2 1 ("demo" "string") (2 1)))

  (test:add-case 'docdb 'stats-empty
    '(lambda () (docdb:stats nil))
    nil)

  (test:add-case 'docdb 'get-basic
    '(lambda ()
       (setq db (docdb:build "src/help" "1.0.0"))
       (list (help:field (docdb:get db "help:usage") "name")
             (help:field (docdb:get db "HELP:USAGE") "name")
             (help:field (docdb:get db 'help:usage) "name")
             (docdb:get db "help:__missing__")
             (docdb:get db "")))
    '("help:usage" "help:usage" "help:usage" nil nil))

  (test:add-case 'docdb 'query-basic
    '(lambda ()
       (setq recs (list (docdb:record (test:docdb-entry))
                        (docdb:record (test:docdb-add))))
       (list (mapcar (function (lambda (r) (help:field r "name")))
                     (docdb:query recs "字符串" nil))
             (mapcar (function (lambda (r) (help:field r "name")))
                     (docdb:query recs "" "demo"))
             (mapcar (function (lambda (r) (help:field r "name")))
                     (docdb:query recs "add" nil))
             (docdb:query recs "split" "demo")
             (length (docdb:query recs "" nil))))
    '(("string:split") ("demo:add") ("demo:add") nil 2))

  (test:add-case 'docdb 'query-invalid
    '(lambda ()
       (list (docdb:query nil "x" nil)
             (docdb:query 5 "x" nil)
             (docdb:query (list nil) "" nil)))
    '(nil nil nil))

  (test:add-case 'docdb 'record-text-fields
    '(lambda ()
       (setq txt (docdb:record-text
                  (docdb:record (test:docdb-entry))))
       (and (vl-string-search "string:split" txt)
            (vl-string-search "拆分字符串" txt)
            (vl-string-search "string" txt)))
    T)

  (test:add-case 'docdb 'join-text-basic
    '(lambda ()
       (list (docdb:join-text '("a" nil 2) "-")
             (docdb:join-text nil "-")))
    '("a-2" ""))

  (test:add-case 'docdb 'sql-escape-quote
    '(lambda ()
       (list (docdb:sql-escape "it's")
             (docdb:sql-quote "it's")
             (docdb:sql-quote nil)
             (docdb:sql-quote 42)))
    '("it''s" "'it''s'" "NULL" "'42'"))

  (test:add-case 'docdb 'sql-basic
    '(lambda ()
       (setq rec (docdb:record
                  (list (cons "name" "demo:q")
                        (cons "params" '("a"))
                        (cons "description" "it's ok")
                        (cons "returns" "ok")
                        (cons "examples" '("(demo:q 1)"))
                        (cons "file" "demo/q.lsp")))
             sql (docdb:sql (list rec)))
       (list (not (null (vl-string-search "CREATE TABLE IF NOT EXISTS" sql)))
             (not (null (vl-string-search "INSERT INTO atlisp_functions" sql)))
             (not (null (vl-string-search "'it''s ok'" sql)))
             (docdb:sql nil)))
    '(T T T nil))

  (test:add-case 'docdb 'save-load-json
    '(lambda ()
       (setq tmp (vl-filename-mktemp "docdb-test" "" ".json")
             db (docdb:build "src/help" "1.2.3")
             saved (docdb:save db tmp)
             exists (findfile tmp)
             loaded (docdb:load tmp))
       (vl-file-delete tmp)
       (list (equal saved tmp)
             (not (null exists))
             (help:field loaded "schema")
             (help:field loaded "version")
             (= (help:field loaded "count") (help:field db "count"))
             (help:field (docdb:get loaded "help:usage") "name")))
    '(T T "atlisp-docdb" "1.2.3" T "help:usage"))

  (test:add-case 'docdb 'save-sql-file
    '(lambda ()
       (setq tmp (vl-filename-mktemp "docdb-test" "" ".sql")
             rec (docdb:record
                  (list (cons "name" "demo:q")
                        (cons "params" '("a"))
                        (cons "description" "it's ok")
                        (cons "returns" "ok")
                        (cons "examples" '("(demo:q 1)"))
                        (cons "file" "demo/q.lsp")))
             saved (docdb:save (list rec) tmp "sql")
             fp (open tmp "r")
             line (read-line fp))
       (close fp)
       (vl-file-delete tmp)
       (list (equal saved tmp)
             (not (null (vl-string-search "CREATE TABLE" line)))
             line))
    (list T T (strcat "CREATE TABLE IF NOT EXISTS atlisp_functions (")))

  (test:add-case 'docdb 'save-invalid
    '(lambda ()
       (list (docdb:save nil "x.json")
             (docdb:save (list (docdb:record (test:docdb-entry))) "")
             (docdb:save (list (docdb:record (test:docdb-entry)))
                         "x.json" "xml")))
    '(nil nil nil))

  (test:add-case 'docdb 'load-invalid
    '(lambda ()
       (setq tmp (vl-filename-mktemp "docdb-test" "" ".json")
             fp (open tmp "w"))
       (write-line "not json" fp)
       (close fp)
       (setq bad (docdb:load tmp))
       (vl-file-delete tmp)
       (list (docdb:load "Z:/__no_such_docdb__.json")
             bad))
    '(nil nil))

  (test:run-all))
(test:docdb-run)
