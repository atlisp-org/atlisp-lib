;;; test-json-decode.lsp - json:decode 测试
(test:suite 'json)

(test:add-case 'json 'decode-object
  '((lambda () (equal (json:decode "{\"a\":1,\"b\":\"x\"}")
                      '(("a" . 1) ("b" . "x")))))
  T)

(test:add-case 'json 'decode-array
  '((lambda () (equal (json:decode "[1,2,3]") '(1 2 3))))
  T)

(test:add-case 'json 'decode-literals
  '((lambda () (equal (json:decode "[true,false,null]") '(T nil nil))))
  T)

(test:add-case 'json 'decode-unicode
  '((lambda () (equal (json:decode "\"\\u4E2D\"") "中")))
  T)

(test:add-case 'json 'decode-roundtrip
  '((lambda ()
      (equal (json:decode (json:encode '((a . 1) (b . "中文"))))
             '(("a" . 1) ("b" . "中文")))))
  T)

(test:run-all)
