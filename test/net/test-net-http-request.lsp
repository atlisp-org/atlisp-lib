;;; test-net-http-request.lsp - net:http-request 参数校验测试
(test:suite 'net)

(test:add-case 'net 'http-request-reject-scheme
  '((lambda () (net:http-request "GET" "ftp://example.com" nil nil nil 5)))
  nil)

(test:add-case 'net 'http-request-reject-quote
  '((lambda () (net:http-request "GET" "http://example.com/a\"b" nil nil nil 5)))
  nil)

(test:run-all)
