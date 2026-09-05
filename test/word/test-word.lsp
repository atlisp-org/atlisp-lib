; test-word-functions.lsp - word 命名空间函数测试
(load "src/fun/test-framework")
(load "src/word/close")
(load "src/word/new")
(load "src/word/quit")

(test:suite 'word)

(test:add-case 'word 'test-new-function-exists
  '((lambda () (functionp 'word:new)))
  T)

(test:add-case 'word 'test-close-function-exists
  '((lambda () (functionp 'word:close)))
  T)

(test:add-case 'word 'test-quit-function-exists
  '((lambda () (functionp 'word:quit)))
  T)

(test:run-all)