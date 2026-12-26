;;; test-system-open-file.lsp - system:open-file 参数测试
(defun test:system-open-file ()
  "测试 test:system-open-file。"
  "nil"
  (test:suite 'system)
  (test:add-case 'system 'open-file-nil
    '((lambda () (system:open-file nil)))
    nil)
  (test:add-case 'system 'open-file-empty
    '((lambda () (system:open-file "")))
    nil)
  (test:add-case 'system 'open-file-missing
    '((lambda () (system:open-file "Z:/__no_such_file__.dwg")))
    nil)
  (test:run-all))
(test:system-open-file)
