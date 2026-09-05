; test-dim-multi-dim.lsp - dim:multi-dim 函数测试
(load "src/fun/test-framework")
(load "src/dim/multi-dim")

(test:suite 'dim-multi-dim)

(test:add-case 'dim-multi-dim 'test-function-exists
  '((lambda () (functionp 'dim:multi-dim)))
  T)

(test:run-all)