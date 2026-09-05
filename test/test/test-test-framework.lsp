; test-test-framework.lsp - test 命名空间函数测试
(load "src/fun/test-framework")
(load "src/test/init")
(load "src/test/suite")
(load "src/test/add-case")
(load "src/test/run-all")

(test:suite 'test-framework)

(test:add-case 'test-framework 'test-init-function-exists
  '((lambda () (functionp 'test:init)))
  T)

(test:add-case 'test-framework 'test-suite-function-exists
  '((lambda () (functionp 'test:suite)))
  T)

(test:add-case 'test-framework 'test-add-case-function-exists
  '((lambda () (functionp 'test:add-case)))
  T)

(test:add-case 'test-framework 'test-run-all-function-exists
  '((lambda () (functionp 'test:run-all)))
  T)

(test:run-all)