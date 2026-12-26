;;; test-net-url-encode.lsp - net:url-encode 测试
(test:suite 'net)

(test:add-case 'net 'url-encode-ascii
  '((lambda () (net:url-encode "a b&c")))
  "a+b%26c")

(test:add-case 'net 'url-encode-utf8
  '((lambda () (net:url-encode "中")))
  "%E4%B8%AD")

(test:run-all)
