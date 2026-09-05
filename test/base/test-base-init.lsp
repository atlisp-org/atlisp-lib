; test-base-init.lsp - base:init 函数测试
(load "src/fun/test-framework")
(load "src/base/init")

(test:suite 'base-init)

(test:add-case 'base-init 'test-init-function-exists
  '((lambda () (functionp 'base:init)))
  T)

(test:run-all)