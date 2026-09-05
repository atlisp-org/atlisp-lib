; test-filename-replace-special.lsp - filename:replace-special 函数测试
(load "src/fun/test-framework")
(load "src/filename/replace-special")
(load "src/filename/special-symbol")

(test:suite 'filename)

(test:add-case 'filename 'test-replace-special
  '((lambda () (filename:replace-special "test/file*name")))
  "test/file_name")

(test:add-case 'filename 'test-special-symbol
  '((lambda () (filename:special-symbol "test"))
  nil)

(test:run-all)