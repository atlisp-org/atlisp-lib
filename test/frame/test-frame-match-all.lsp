; test-frame-match-all.lsp - frame:match-all 函数测试
; 依赖: @lisp kernel 环境 + 已加载 lib 函数库（frame:* 命名空间）
; 说明: AutoLISP 无可选参数，可选参数位置必须显式传 nil 以使用默认值

(test:suite 'frame-match-all)

; 59400x42000 有多种解读：A2@1:100 与 A4@1:200（按标准图幅面积降序）
(test:add-case 'frame-match-all 'multi-59400-42000
  '((lambda () (frame:match-all 59400 42000 nil nil nil)))
  '(("A2" "" 100) ("A4" "" 200)))

; 84000x59400 → A1@1:100 与 A3@1:200（同一矩形的两种解读）
(test:add-case 'frame-match-all 'multi-84000-59400
  '((lambda () (frame:match-all 84000 59400 nil nil nil)))
  '(("A1" "" 100) ("A3" "" 200)))

; 84100x59400 首个解读应为标准 A1@1:100
(test:add-case 'frame-match-all 'first-84100-59400
  '((lambda () (car (frame:match-all 84100 59400 nil nil nil))))
  '("A1" "" 100))

; 非图框 → nil
(test:add-case 'frame-match-all 'not-frame
  '((lambda () (frame:match-all 1000 400 nil nil nil)))
  nil)

; frame:match 必须等于 match-all 的首个解读
(test:add-case 'frame-match-all 'match-equals-first
  '((lambda ()
      (equal (car (frame:match-all 84100 59400 nil nil nil))
             (frame:match 84100 59400 nil nil nil))))
  T)

(test:run-all)
