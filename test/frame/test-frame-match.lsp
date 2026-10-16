; test-frame-match.lsp - frame:match 函数测试
; 依赖: @lisp kernel 环境 + 已加载 lib 函数库（frame:* 命名空间）
; 说明: AutoLISP 无可选参数，可选参数位置必须显式传 nil 以使用默认值

(test:suite 'frame-match)

; 标准图幅 1:1（A4→A0）
(test:add-case 'frame-match 'a4-1-1
  '((lambda () (frame:match 297 210 nil nil nil)))
  '("A4" "" 1))

(test:add-case 'frame-match 'a3-1-1
  '((lambda () (frame:match 420 297 nil nil nil)))
  '("A3" "" 1))

(test:add-case 'frame-match 'a2-1-1
  '((lambda () (frame:match 594 420 nil nil nil)))
  '("A2" "" 1))

(test:add-case 'frame-match 'a1-1-1
  '((lambda () (frame:match 841 594 nil nil nil)))
  '("A1" "" 1))

(test:add-case 'frame-match 'a0-1-1
  '((lambda () (frame:match 1189 841 nil nil nil)))
  '("A0" "" 1))

; 标准图幅 1:100（真图实测外框 84100x59400 实为标准 A1）
(test:add-case 'frame-match 'a1-1-100
  '((lambda () (frame:match 84100 59400 nil nil nil)))
  '("A1" "" 100))

; 宽高互换应得到同样结果
(test:add-case 'frame-match 'a4-swapped
  '((lambda () (frame:match 210 297 nil nil nil)))
  '("A4" "" 1))

; 加长命中：A4 +1（594/210 = 2.828571 ≈ 2.82857）
(test:add-case 'frame-match 'a4-plus-1
  '((lambda () (frame:match 594 210 nil nil nil)))
  '("A4" "+1" 1))

; 加长命中：A1 +1/2 1:100（126000/59400 = 2.121212 ≈ 2.12143）
(test:add-case 'frame-match 'a1-plus-half-1-100
  '((lambda () (frame:match 126000 59400 nil nil nil)))
  '("A1" "+1/2" 100))

; 非图框：比例差得多（r=2.0 不匹配任何加长比例）
(test:add-case 'frame-match 'not-frame-ratio
  '((lambda () (frame:match 1000 400 nil nil nil)))
  nil)

; 容差边界：宽高比与标准 A4 相差约 0.003，应不命中
(test:add-case 'frame-match 'tolerance-ratio-out
  '((lambda () (frame:match 297.63 210 nil nil nil)))
  nil)

; 自定义比例表命中：仅允许 1:1、1:100
(test:add-case 'frame-match 'custom-scales-hit
  '((lambda () (frame:match 84100 59400 '(1 100) nil nil)))
  '("A1" "" 100))

; 自定义比例表未命中：(3 7) 中无匹配比例
(test:add-case 'frame-match 'custom-scales-miss
  '((lambda () (frame:match 84100 59400 '(3 7) nil nil)))
  nil)

; 零尺寸保护
(test:add-case 'frame-match 'zero-size
  '((lambda () (frame:match 0 0 nil nil nil)))
  nil)

(test:run-all)
