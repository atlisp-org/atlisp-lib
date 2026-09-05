; test-vectra-math.lsp - vectra 数学相关函数测试
(load "src/fun/test-framework")
(load "src/vectra/ceiling")

(test:suite 'vectra-math)

(test:add-case 'vectra-math 'test-ceiling-dig0
  '((lambda () (vectra:ceiling 5.3 0)))
  5.0)

(test:add-case 'vectra-math 'test-ceiling-dig1
  '((lambda () (vectra:ceiling 5.35 1)))
  5.4)

(test:add-case 'vectra-math 'test-ceiling-dig2
  '((lambda () (vectra:ceiling 5.345 2)))
  5.35)

(test:add-case 'vectra-math 'test-ceiling-negative
  '((lambda () (vectra:ceiling -5.3 0)))
  -5.0)

(test:run-all)