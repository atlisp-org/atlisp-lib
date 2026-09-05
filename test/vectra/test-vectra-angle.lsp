; test-vectra-angle.lsp - vectra 角度相关函数测试
(load "src/fun/test-framework")
(load "src/vectra/angle-normal")
(load "src/vectra/angle-reverse")
(load "src/vectra/angle-include")

(test:suite 'vectra-angle)

(test:add-case 'vectra-angle 'test-angle-normal-0
  '((lambda () (vectra:angle-normal 0)))
  0)

(test:add-case 'vectra-angle 'test-angle-normal-360
  '((lambda () (vectra:angle-normal 360)))
  0)

(test:add-case 'vectra-angle 'test-angle-normal-450
  '((lambda () (vectra:angle-normal 450)))
  90)

(test:add-case 'vectra-angle 'test-angle-normal-negative
  '((lambda () (vectra:angle-normal -90)))
  270)

(test:add-case 'vectra-angle 'test-angle-reverse
  '((lambda () (vectra:angle-reverse 90)))
  270)

(test:add-case 'vectra-angle 'test-angle-reverse-0
  '((lambda () (vectra:angle-reverse 0)))
  180)

(test:run-all)