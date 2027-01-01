(defun svg:xf-identity ()
  "返回二维仿射变换单位矩阵 (m00 m01 m02 m10 m11 m12)。"
  "六元素矩阵表"
  "(svg:xf-identity) => (1.0 0.0 0.0 0.0 1.0 0.0)"
  (list 1.0 0.0 0.0 0.0 1.0 0.0))

(defun svg:xf-apply (pt xf / x y m)
  "用二维仿射矩阵变换点，xf 为 nil 时按单位矩阵处理。"
  "变换后的二维点表"
  "(svg:xf-apply '(1.0 2.0 0.0) (svg:xf-identity))"
  (setq x (car pt) y (cadr pt))
  (if (null xf)
      (list x y)
      (progn
        (setq m xf)
        (list (+ (* (nth 0 m) x) (* (nth 1 m) y) (nth 2 m))
              (+ (* (nth 3 m) x) (* (nth 4 m) y) (nth 5 m))))))

(defun svg:xf-compose (parent child / p c)
  "组合两个二维仿射矩阵，返回先施加 child 再施加 parent 的矩阵。"
  "组合后的六元素矩阵表"
  "(svg:xf-compose (svg:xf-identity) (svg:xf-identity))"
  (setq p (if parent parent (svg:xf-identity))
        c child)
  (list (+ (* (nth 0 p) (nth 0 c)) (* (nth 1 p) (nth 3 c)))
        (+ (* (nth 0 p) (nth 1 c)) (* (nth 1 p) (nth 4 c)))
        (+ (* (nth 0 p) (nth 2 c)) (* (nth 1 p) (nth 5 c)) (nth 2 p))
        (+ (* (nth 3 p) (nth 0 c)) (* (nth 4 p) (nth 3 c)))
        (+ (* (nth 3 p) (nth 1 c)) (* (nth 4 p) (nth 4 c)))
        (+ (* (nth 3 p) (nth 2 c)) (* (nth 4 p) (nth 5 c)) (nth 5 p))))

(defun svg:xf-child (ins sx sy ang base / c s bx by ix iy m00 m01 m10 m11)
  "构造块参照的局部到父坐标系二维仿射矩阵。"
  "六元素矩阵表"
  "(svg:xf-child '(0 0 0) 1.0 1.0 0.0 '(0 0 0))"
  (setq c (cos ang) s (sin ang)
        bx (car base) by (cadr base)
        ix (car ins) iy (cadr ins)
        m00 (* c sx) m01 (- (* s sy))
        m10 (* s sx) m11 (* c sy))
  (list m00 m01 (- ix (+ (* m00 bx) (* m01 by)))
        m10 m11 (- iy (+ (* m10 bx) (* m11 by)))))

(defun svg:xf-scale (xf / d)
  "返回二维仿射矩阵的等效缩放比例（面积比例平方根）。"
  "缩放比例数值"
  "(svg:xf-scale (svg:xf-identity)) => 1.0"
  (if xf
      (progn
        (setq d (- (* (nth 0 xf) (nth 4 xf)) (* (nth 1 xf) (nth 3 xf))))
        (if (<= (abs d) 1e-12) 1.0 (sqrt (abs d))))
      1.0))

(defun svg:xf-angle (xf)
  "返回二维仿射矩阵的旋转角（弧度），xf 为 nil 时返回 0。"
  "弧度角"
  "(svg:xf-angle (svg:xf-identity)) => 0.0"
  (if xf (atan (nth 3 xf) (nth 0 xf)) 0.0))
