; test-stat-classify.lsp - stat:classify 函数测试
(load "src/fun/test-framework")
(load "src/stat/classify")

(test:suite 'stat-classify)

(test:add-case 'stat-classify 'test-classify-empty
  '((lambda () (stat:classify nil)))
  nil)

(test:add-case 'stat-classify 'test-classify-single
  '((lambda () (stat:classify '((1 . "a"))))
  '((("a" . 1))))

(test:run-all)