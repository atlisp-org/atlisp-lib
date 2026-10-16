; test-frame-bbox-dedupe.lsp - frame:bbox-dedupe 函数测试
; 依赖: @lisp kernel 环境 + 已加载 lib 函数库（frame:* 命名空间）

(test:suite 'frame-bbox-dedupe)

; 内框 80600x57400 套在 84100x59400 内 → 只留外框
(test:add-case 'frame-bbox-dedupe 'remove-inner
  '((lambda () (frame:bbox-dedupe '((0 0 84100 59400) (0 0 80600 57400)))))
  '((0 0 84100 59400)))

; 任意对角点顺序（右上/左下）也应正确规范化并去重
(test:add-case 'frame-bbox-dedupe 'normalize-and-remove
  '((lambda () (frame:bbox-dedupe '((84100 59400 0 0) (80600 57400 0 0)))))
  '((0 0 84100 59400)))

; 两个互不包含的框都保留
(test:add-case 'frame-bbox-dedupe 'keep-both
  '((lambda () (frame:bbox-dedupe '((0 0 100 100) (200 200 300 300)))))
  '((0 0 100 100) (200 200 300 300)))

; 完全相同（重复）的框只保留一个
(test:add-case 'frame-bbox-dedupe 'drop-duplicate
  '((lambda () (frame:bbox-dedupe '((0 0 100 100) (0 0 100 100)))))
  '((0 0 100 100)))

; 空表 → nil
(test:add-case 'frame-bbox-dedupe 'empty
  '((lambda () (frame:bbox-dedupe nil)))
  nil)

(test:run-all)
