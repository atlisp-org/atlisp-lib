; test-vectra-array.lsp - vectra 数组相关函数测试
(load "src/fun/test-framework")
(load "src/vectra/var2list")
(load "src/vectra/array-create")
(load "src/vectra/array-get")
(load "src/vectra/array-set")

(test:suite 'vectra-array)

(test:add-case 'vectra-array 'test-array-create
  '((lambda () (vlax-safearray-get-u-bound (vectra:array-create 5) 1)))
  5)

(test:add-case 'vectra-array 'test-array-get
  '((lambda () (let ((arr (vectra:array-create 5)))
                 (vlax-safearray-put-element arr 2 30)
                 (vectra:array-get arr 2))))
  30)

(test:add-case 'vectra-array 'test-array-set
  '((lambda () (let ((arr (vectra:array-create 3)))
                 (vectra:array-set arr 1 99)
                 (vlax-safearray-get-element arr 1))))
  99)

(test:run-all)