;;; test-net-query-string.lsp - net:query-string 测试
(test:suite 'net)

(test:add-case 'net 'query-string-basic
  '((lambda () (net:query-string '(("q" . "a b") ("n" . 1)))))
  "q=a+b&n=1")

(test:add-case 'net 'query-string-empty
  '((lambda () (net:query-string nil)))
  "")

(test:run-all)
