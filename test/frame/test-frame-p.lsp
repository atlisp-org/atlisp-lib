; test-frame-p.lsp - frame:p 函数测试
; 依赖: @lisp kernel 环境 + 已加载 lib 函数库（frame:* 命名空间）
; 说明: AutoLISP 无可选参数，可选参数位置必须显式传 nil 以使用默认值

(test:suite 'frame-p)

; 真矩形图框（A1 1:100）→ T
(test:add-case 'frame-p 'rect-a1
  '((lambda () (frame:p '((0 0) (84100 0) (84100 59400) (0 59400)) nil nil nil)))
  T)

; 真矩形图框（A4 1:1）→ T
(test:add-case 'frame-p 'rect-a4
  '((lambda () (frame:p '((0 0) (297 0) (297 210) (0 210)) nil nil nil)))
  T)

; 正方形：对角线相等但不是图框比例 → nil
(test:add-case 'frame-p 'square
  '((lambda () (frame:p '((0 0) (1000 0) (1000 1000) (0 1000)) nil nil nil)))
  nil)

; 非矩形（平行四边形/斜角）→ nil
(test:add-case 'frame-p 'non-rect
  '((lambda () (frame:p '((0 0) (84100 0) (84100 59400) (0 60000)) nil nil nil)))
  nil)

; 少于 4 点 → nil
(test:add-case 'frame-p 'three-points
  '((lambda () (frame:p '((0 0) (841 0) (841 594)) nil nil nil)))
  nil)

; 空点表 → nil
(test:add-case 'frame-p 'empty
  '((lambda () (frame:p nil nil nil nil)))
  nil)

(test:run-all)
