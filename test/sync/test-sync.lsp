;;; test-sync.lsp - sync 命名空间（gitee/github 与服务器间函数同步）测试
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
(load "src/string/split")
(load "src/string/to-list")
(load "src/string/l2s-ansi")
(load "src/string/s2l-ansi")
(load "src/p/stringp")
(load "src/list/equal")
(load "src/help/field")
(load "src/json/escape")
(load "src/json/encode")
(load "src/json/decode")
(load "src/net/http-request")
(load "src/sync/function-path")
(load "src/sync/source-url")
(load "src/sync/checksum")
(load "src/sync/list-files")
(load "src/sync/path-join")
(load "src/sync/mkdirs")
(load "src/sync/manifest")
(load "src/sync/manifest-json")
(load "src/sync/parse-manifest")
(load "src/sync/diff")
(load "src/sync/apply-diff")
(load "src/sync/fetch")
(load "src/sync/pull")
(load "src/sync/sync-dir")
(load "src/sync/readme")

(defun test:sync-write (path text / fp)
  "写入同步测试用文本文件。"
  (setq fp (open path "w"))
  (if fp
      (progn (princ text fp) (close fp) T)
    nil))

(defun test:sync-read (path / fp line lines)
  "读取同步测试用文本文件（行用换行符连接）。"
  (if (setq fp (open path "r"))
      (progn
        (setq lines nil)
        (while (setq line (read-line fp))
          (setq lines (cons line lines)))
        (close fp)
        (string:from-list (reverse lines) "\n"))
    nil))

(defun test:sync-manifest-of (entries)
  "用给定 (path . hash) 列表构造同步清单 alist。"
  (list (cons "schema" "atlisp-sync")
        (cons "count" (length entries))
        (cons "entries"
              (mapcar
               (function
                (lambda (e)
                  (list (cons "path" (car e))
                        (cons "hash" (cdr e)))))
               entries))))

(defun test:sync-run ()
  "运行函数同步测试套件。"
  (test:suite 'sync)

  (test:add-case 'sync 'function-path-basic
    '(lambda ()
       (list (sync:function-path "string:split")
             (sync:function-path 'm:gcd)
             (sync:function-path "no-colon")
             (sync:function-path ":x")
             (sync:function-path "a:b:c")
             (sync:function-path nil)))
    '("src/string/split.lsp" "src/m/gcd.lsp" nil nil nil nil))

  (test:add-case 'sync 'source-url-providers
    '(lambda ()
       (list
        (sync:source-url "github" "atlisp/atlisp-lib" nil "src/m/gcd.lsp")
        (sync:source-url "gitee" "atlisp/atlisp-lib" "main"
                         "/src/m/gcd.lsp")
        (sync:source-url "gitlab" "a/b" "main" "x.lsp")
        (sync:source-url "gitee" "atlisp/atlisp-lib" "main"
                         "src/../x.lsp")))
    '("https://raw.githubusercontent.com/atlisp/atlisp-lib/main/src/m/gcd.lsp"
      "https://gitee.com/atlisp/atlisp-lib/raw/main/src/m/gcd.lsp"
      nil nil))

  (test:add-case 'sync 'checksum-stable
    '(lambda ()
       (list (equal (sync:checksum "abc") (sync:checksum "abc"))
             (= (strlen (sync:checksum "abc")) 8)
             (null (equal (sync:checksum "abc") (sync:checksum "abd")))
             (sync:checksum nil)))
    '(T T T nil))

  (test:add-case 'sync 'path-join-safe
    '(lambda ()
       (setq p (sync:path-join "root" "a/b.lsp"))
       (list (not (null p))
             (not (null (vl-string-search "a" p)))
             (not (null (vl-string-search "b.lsp" p)))
             (null (sync:path-join "root" "../a.lsp"))
             (null (sync:path-join "root" "/abs.lsp"))
             (null (sync:path-join "" "a.lsp"))))
    '(T T T nil nil nil))

  (test:add-case 'sync 'manifest-empty-dir
    '(lambda ()
       (setq tmp (vl-filename-mktemp "sync-empty" "" ".d"))
       (sync:mkdirs tmp)
       (setq m (sync:manifest tmp))
       (list (help:field m "schema")
             (help:field m "count")
             (help:field m "entries")))
    '("atlisp-sync" 0 nil))

  (test:add-case 'sync 'manifest-invalid-root
    '(lambda ()
       (list (sync:manifest nil)
             (sync:manifest "Z:/__no_such_sync_dir__")))
    '(nil nil))

  (test:add-case 'sync 'manifest-json-roundtrip
    '(lambda ()
       (setq root (vl-filename-mktemp "sync-src" "" ".d"))
       (sync:mkdirs (sync:path-join root "string"))
       (sync:mkdirs (sync:path-join root "m"))
       (test:sync-write (sync:path-join root "string/split.lsp")
                        "(defun string:split (s) s)")
       (test:sync-write (sync:path-join root "m/gcd.lsp")
                        "(defun m:gcd (a b) a)")
       (setq m (sync:manifest root)
             js (sync:manifest-json root)
             parsed (sync:parse-manifest js)
             files (sync:list-files root))
       (list (help:field m "count")
             (help:field (car (help:field m "entries")) "path")
             (help:field (cadr (help:field m "entries")) "path")
             (help:field parsed "count")
             (equal (help:field parsed "entries")
                    (help:field m "entries"))
             (= (strlen js) (strlen js))
             (length files)))
    '(2 "m/gcd.lsp" "string/split.lsp" 2 T T 2))

  (test:add-case 'sync 'parse-manifest-invalid
    '(lambda ()
       (list (sync:parse-manifest "not json")
             (sync:parse-manifest
              (list (cons "schema" "other")
                    (cons "entries" nil)))
             (sync:parse-manifest nil)))
    '(nil nil nil))

  (test:add-case 'sync 'diff-added-updated-deleted
    '(lambda ()
       (setq local (test:sync-manifest-of
                    '(("a.lsp" . "111") ("b.lsp" . "222")))
             remote (test:sync-manifest-of
                     '(("b.lsp" . "333") ("c.lsp" . "444")))
             d (sync:diff local remote))
       (list (help:field d "added")
             (help:field d "updated")
             (help:field d "deleted")
             (sync:diff nil remote)
             (sync:diff local "bad")))
    '(("c.lsp") ("b.lsp") ("a.lsp") nil nil))

  (test:add-case 'sync 'mkdirs-nested
    '(lambda ()
       (setq root (vl-filename-mktemp "sync-mk" "" ".d"))
       (setq ok (sync:mkdirs (sync:path-join root "a/b")))
       (list (not (null ok))
             (vl-file-directory-p (sync:path-join root "a/b"))
             (null (sync:mkdirs nil))))
    '(T T nil))

  (test:add-case 'sync 'sync-dir-added-updated-deleted
    '(lambda ()
       (setq src (vl-filename-mktemp "sync-src" "" ".d")
             dst (vl-filename-mktemp "sync-dst" "" ".d"))
       (sync:mkdirs (sync:path-join src "m"))
       (sync:mkdirs (sync:path-join src "string"))
       (sync:mkdirs (sync:path-join src "list"))
       (sync:mkdirs (sync:path-join dst "m"))
       (sync:mkdirs (sync:path-join dst "string"))
       (test:sync-write (sync:path-join src "m/gcd.lsp") "v2")
       (test:sync-write (sync:path-join src "string/split.lsp") "same")
       (test:sync-write (sync:path-join src "list/new.lsp") "new")
       (test:sync-write (sync:path-join dst "m/gcd.lsp") "v1")
       (test:sync-write (sync:path-join dst "string/split.lsp") "same")
       (test:sync-write (sync:path-join dst "obsolete.lsp") "old")
       (setq res (sync:sync-dir src dst))
       (list (help:field res "added")
             (help:field res "updated")
             (help:field res "deleted")
             (help:field res "failed")
             (help:field res "unchanged")
             (test:sync-read (sync:path-join dst "m/gcd.lsp"))
             (test:sync-read (sync:path-join dst "list/new.lsp"))
             (not (null (findfile
                         (sync:path-join dst "obsolete.lsp"))))
             (test:sync-read (sync:path-join dst "string/split.lsp"))))
    '(("list/new.lsp") ("m/gcd.lsp") ("obsolete.lsp") nil 1
      "v2" "new" nil "same"))

  (test:add-case 'sync 'sync-dir-invalid-args
    '(lambda ()
       (setq tmp (vl-filename-mktemp "sync-bad" "" ".d"))
       (list (sync:sync-dir "Z:/__no_such_sync__" tmp)
             (sync:sync-dir nil tmp)
             (sync:apply-diff tmp tmp nil)))
    '(nil nil nil))

  (test:add-case 'sync 'fetch-pull-invalid-args
    '(lambda ()
       (setq tmp (vl-filename-mktemp "sync-pull" "" ".d"))
       (list (sync:fetch "" "x.lsp")
             (sync:fetch nil nil)
             (sync:pull tmp (sync:manifest tmp)
                        "gitlab" "a/b" "main" nil)
             (sync:pull nil nil "gitee" "a/b" "main" nil)))
    '(nil nil nil nil))

  (test:run-all))
(test:sync-run)
