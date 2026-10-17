; frame:pair-fields 测试用例（纯函数，不创建/修改任何图元）
(test:suite 'frame-pair-fields)

; 同行右侧：两个键各自配到右侧最近的值
(test:add-case 'frame-pair-fields 'same-row-right
  '((lambda ()
      (mapcar 'car
              (frame:pair-fields
               '(("图名" (0.0 100.0 0.0)) ("车库平面图" (600.0 100.0 0.0))
                 ("图号" (0.0 50.0 0.0)) ("建施-09" (400.0 50.0 0.0)))
               "*图名*,*图号*" 20.0))))
  '("图名" "图号"))

; 不同排（y 差 300 > 容差 20）→ 不配
(test:add-case 'frame-pair-fields 'different-row
  '((lambda ()
      (frame:pair-fields
       '(("图名" (0.0 100.0 0.0)) ("别的说明" (600.0 -200.0 0.0)))
       "*图名*" 20.0)))
  nil)

; 右侧没有候选（值在左侧）→ 不配
(test:add-case 'frame-pair-fields 'value-on-left-only
  '((lambda ()
      (frame:pair-fields
       '(("图名" (0.0 100.0 0.0)) ("左侧的值" (-500.0 100.0 0.0)))
       "*图名*" 20.0)))
  nil)

; 反向校验：两列键各自配自己右侧最近的值，不得交叉
(test:add-case 'frame-pair-fields 'reverse-check
  '((lambda ()
      (mapcar '(lambda (x) (cadr x))
              (frame:pair-fields
               '(("图名" (0.0 100.0 0.0)) ("图号" (300.0 100.0 0.0))
                 ("值A" (100.0 100.0 0.0)) ("值B" (350.0 100.0 0.0)))
               "*图名*,*图号*" 20.0))))
  '("值A" "值B"))

; 容差为 nil → 只认同 y（这里 y 相同，仍应配对）
(test:add-case 'frame-pair-fields 'nil-tol-same-y
  '((lambda ()
      (frame:pair-fields
       '(("图名" (0.0 100.0 0.0)) ("车库平面图" (600.0 100.0 0.0)))
       "*图名*" nil)))
  '(("图名" "车库平面图" (600.0 100.0 0.0))))

(test:run-all)
