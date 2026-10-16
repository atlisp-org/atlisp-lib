(defun frame:p (pts scales tol-ratio tol-len / sp n xmn xmx ymn ymx w h d1 d2 tol)
  "判断点表是否为矩形图框：对角线等长（矩形）且尺寸匹配图幅。可选参数传 nil 用默认值。"
  "T 或 nil"
  "(frame:p '((0 0) (84100 0) (84100 59400) (0 59400)) nil nil nil) => T"
  (require 'frame:*)
  (if (and pts (>= (setq n (length pts)) 4))
    (progn
      (setq sp (vl-sort pts
                        '(lambda (a b)
                           (or (< (car a) (car b))
                               (and (equal (car a) (car b) 1e-6)
                                    (< (cadr a) (cadr b)))))))
      (setq xmn (apply 'min (mapcar 'car sp))
            xmx (apply 'max (mapcar 'car sp))
            ymn (apply 'min (mapcar 'cadr sp))
            ymx (apply 'max (mapcar 'cadr sp)))
      (setq w (- xmx xmn)
            h (- ymx ymn))
      (setq d1 (distance (car sp) (nth (1- n) sp))
            d2 (distance (cadr sp) (caddr sp))
            tol (* 0.001 d1))
      (if (and (equal d1 d2 tol)
               (frame:match w h scales tol-ratio tol-len))
        T
        nil))))
