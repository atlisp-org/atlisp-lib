;;; test-file-search.lsp - file:search 测试
(defun test:file-search ()
  "测试 test:file-search。"
  "nil"
  (test:suite 'file)
  (test:add-case 'file 'search-missing-dir
    '((lambda () (file:search "Z:/__no_such_dir__" "*.dwg" 3 10)))
    nil)
  (test:add-case 'file 'search-empty-roots
    '((lambda () (file:search '() "*.dwg" 3 10)))
    nil)
  (test:add-case 'file 'search-empty-pattern
    '((lambda () (file:search "Z:/__no_such_dir__" "" 3 10)))
    nil)
  (test:add-case 'file 'search-zero-results
    '((lambda () (file:search "Z:/__no_such_dir__" "*.dwg" 3 0)))
    nil)
  (test:run-all))
(test:file-search)
