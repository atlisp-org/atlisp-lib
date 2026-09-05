; test-xdata-functions.lsp - xdata 命名空间函数测试
(load "src/fun/test-framework")
(load "src/xdata/delete")
(load "src/xdata/put")
(load "src/xdata/remove-all")
(load "src/xdata/remove-appid")

(test:suite 'xdata)

(test:add-case 'xdata 'test-delete-function-exists
  '((lambda () (functionp 'xdata:delete)))
  T)

(test:add-case 'xdata 'test-put-function-exists
  '((lambda () (functionp 'xdata:put)))
  T)

(test:add-case 'xdata 'test-remove-all-function-exists
  '((lambda () (functionp 'xdata:remove-all)))
  T)

(test:add-case 'xdata 'test-remove-appid-function-exists
  '((lambda () (functionp 'xdata:remove-appid)))
  T)

(test:run-all)