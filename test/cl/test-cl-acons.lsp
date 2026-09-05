; test-cl-acons.lsp - cl:acons 函数测试
(load "src/fun/test-framework")
(load "src/cl/acons")

(test:suite 'cl-acons)

(test:add-case 'cl-acons 'test-acons-add
  '((lambda () (cl:acons 'a 1 '((b . 2))))
  '((a . 1) (b . 2)))

(test:add-case 'cl-acons 'test-acons-empty
  '((lambda () (cl:acons 'a 1 nil))
  '((a . 1)))

(test:run-all)