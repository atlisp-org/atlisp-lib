;;; test-json-encode.lsp - json:encode 测试
(test:suite 'json)

(test:add-case 'json 'encode-scalars
  '((lambda ()
      (equal (json:encode '((a . 1) (b . "x") (c . T) (d . nil)))
             "{\"a\":1,\"b\":\"x\",\"c\":true,\"d\":null}")))
  T)

(test:add-case 'json 'encode-array
  '((lambda () (equal (json:encode '(1 2 3)) "[1,2,3]")))
  T)

(test:add-case 'json 'encode-nested
  '((lambda () (equal (json:encode '((a . ((b . 2))))) "{\"a\":{\"b\":2}}")))
  T)

(test:add-case 'json 'alist-p
  '((lambda () (and (json:alist-p '(("a" . 1))) (null (json:alist-p '(1 2))))))
  T)

(test:run-all)
