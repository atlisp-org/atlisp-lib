;;; test-json-escape.lsp - json:escape 测试
(test:suite 'json)

(test:add-case 'json 'escape-basic
  '((lambda () (json:escape "a\"b\\c")))
  "a\\\"b\\\\c")

(test:add-case 'json 'escape-control
  '((lambda () (json:escape "a\nb\tc")))
  "a\\nb\\tc")

(test:add-case 'json 'escape-unicode
  '((lambda () (json:escape "中")))
  "\\u4E2D")

(test:add-case 'json 'hex4
  '((lambda () (json:hex4 20013)))
  "4E2D")

(test:run-all)
