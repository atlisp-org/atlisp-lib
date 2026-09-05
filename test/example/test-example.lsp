; test-example-functions.lsp - example 命名空间函数测试
(load "src/fun/test-framework")
(load "src/example/asilisp")
(load "src/example/error-exit")
(load "src/example/sort")

(test:suite 'example)

(test:add-case 'example 'test-asilisp-function-exists
  '((lambda () (functionp 'example:asilisp)))
  T)

(test:add-case 'example 'test-error-exit-function-exists
  '((lambda () (functionp 'example:error-exit)))
  T)

(test:add-case 'example 'test-sort-function-exists
  '((lambda () (functionp 'example:sort)))
  T)

(test:run-all)