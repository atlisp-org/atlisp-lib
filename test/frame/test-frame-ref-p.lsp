; frame:ref-p 测试用例
; 说明：正例需要真实块参照（在 CAD 内建块+插入），用例自行创建并清理插入；
;       负例为纯函数判定（nil / 非 INSERT / 退化尺寸）。
(test:suite 'frame-ref-p)

; 负例1: 入参为 nil
(test:add-case 'frame-ref-p 'nil-ref
  '((lambda () (frame:ref-p nil nil nil nil)))
  nil)

; 负例2: 非块参照（直线）→ nil
(test:add-case 'frame-ref-p 'not-insert
  '((lambda ()
      (setq e (entmakex (list '(0 . "LINE") '(10 0.0 0.0 0.0) '(11 100.0 0.0 0.0))))
      (setq r (frame:ref-p e nil nil nil))
      (entdel e)
      r))
  nil)

; 正例: 建一个 A2 尺寸（594x420，1:1 定义）的块并插入 100 倍 → A2@1:100
(test:add-case 'frame-ref-p 'a2-block-at-100
  '((lambda ()
      (setq bn "ZZ_FRAME_TEST_A2")
      (if (tblsearch "BLOCK" bn) (setq bn (strcat bn "_" (rtos (getvar "cputicks") 2 0))))
      (setq pts (list '(0.0 0.0) '(594.0 0.0) '(594.0 420.0) '(0.0 420.0)))
      (setq ed (list (cons 0 "LWPOLYLINE") (cons 100 "AcDbEntity") (cons 100 "AcDbPolyline")
                     (cons 90 4) (cons 70 1)))
      (foreach p pts (setq ed (append ed (list (cons 10 p)))))
      (entmake (list (cons 0 "BLOCK") (cons 2 bn) (cons 70 1) (cons 10 '(0.0 0.0 0.0))))
      (entmake ed)
      (entmake (list (cons 0 "ENDBLK")))
      (setq ref (entmakex (list (cons 0 "INSERT") (cons 2 bn) (cons 10 '(0.0 0.0 0.0))
                                (cons 41 100.0) (cons 42 100.0) (cons 43 100.0))))
      (setq fi (frame:ref-p ref nil nil nil))
      (setq r (list (cdr (assoc "name" fi)) (cdr (assoc "scale" fi))))
      (entdel ref)
      r))
  '("A2" 100))

; 负例3: 尺寸不是标准图幅（随便一个 1000x333 的块）
(test:add-case 'frame-ref-p 'non-standard-size
  '((lambda ()
      (setq bn "ZZ_FRAME_TEST_BAD")
      (if (tblsearch "BLOCK" bn) (setq bn (strcat bn "_" (rtos (getvar "cputicks") 2 0))))
      (setq pts (list '(0.0 0.0) '(1000.0 0.0) '(1000.0 333.0) '(0.0 333.0)))
      (setq ed (list (cons 0 "LWPOLYLINE") (cons 100 "AcDbEntity") (cons 100 "AcDbPolyline")
                     (cons 90 4) (cons 70 1)))
      (foreach p pts (setq ed (append ed (list (cons 10 p)))))
      (entmake (list (cons 0 "BLOCK") (cons 2 bn) (cons 70 1) (cons 10 '(0.0 0.0 0.0))))
      (entmake ed)
      (entmake (list (cons 0 "ENDBLK")))
      (setq ref (entmakex (list (cons 0 "INSERT") (cons 2 bn) (cons 10 '(0.0 0.0 0.0)))))
      (setq r (frame:ref-p ref nil nil nil))
      (entdel ref)
      r))
  nil)

(test:run-all)
