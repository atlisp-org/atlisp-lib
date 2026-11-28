(defun geometry:four-param-solve (src dst / p1 p2 q1 q2 dl ql m th c s)
  "由两个及以上公共点解算平面四参数相似变换 dst = T + m·R(θ)·src。
只用前两个点做精确解，更多点用 geometry:four-param-residual 报残差。"
  "参数表 (m theta dx dy) 或 nil（点数不足/长度不等/重合点）"
  "(geometry:four-param-solve '((0 0) (100 0)) '((1000 2000) (1000 2100)))"
  (if (and src dst
           (>= (length src) 2)
           (= (length src) (length dst)))
      (progn
        (setq p1 (car src) p2 (cadr src)
              q1 (car dst) q2 (cadr dst)
              dl (distance (list (car p1) (cadr p1) 0.0)
                           (list (car p2) (cadr p2) 0.0))
              ql (distance (list (car q1) (cadr q1) 0.0)
                           (list (car q2) (cadr q2) 0.0)))
        (if (or (< dl 1e-12) (< ql 1e-12))
            nil
            (progn
              (setq m (/ ql dl)
                    th (- (angle q1 q2) (angle p1 p2))
                    c (cos th)
                    s (sin th))
              (list m th
                    (- (car q1)
                       (* m (- (* c (car p1)) (* s (cadr p1)))))
                    (- (cadr q1)
                       (* m (+ (* s (car p1)) (* c (cadr p1)))))))))))

(defun geometry:four-param-apply (params pt / m th dx dy x y z)
  "按四参数变换单个点，保留 Z 坐标。"
  "三维点"
  "(geometry:four-param-apply (list 1.0 0.0 10.0 20.0) '(5 6))"
  (setq m (nth 0 params)
        th (nth 1 params)
        dx (nth 2 params)
        dy (nth 3 params)
        x (car pt)
        y (cadr pt)
        z (if (caddr pt) (caddr pt) 0.0))
  (list (+ dx (* m (- (* (cos th) x) (* (sin th) y))))
        (+ dy (* m (+ (* (sin th) x) (* (cos th) y))))
        z))

(defun geometry:four-param-inverse (params / m th dx dy mi thi)
  "求四参数逆变换，返回同格式参数表。"
  "参数表 (m theta dx dy)"
  "(geometry:four-param-inverse (list 2.0 (/ pi 6) 100.0 200.0))"
  (setq m (nth 0 params)
        th (nth 1 params)
        dx (nth 2 params)
        dy (nth 3 params)
        mi (/ 1.0 m)
        thi (- th))
  (list mi thi
        (- (* mi (+ (* (cos thi) dx) (* (- (sin thi)) dy))))
        (- (* mi (+ (* (sin thi) dx) (* (cos thi) dy))))))

(defun geometry:four-param-matrix (params / m th dx dy c s)
  "把四参数转成 4×4 变换矩阵，平移在第 4 列，可直接用于 vlax-tmatrix。"
  "4×4 矩阵"
  "(geometry:four-param-matrix (list 2.0 0.0 100.0 200.0))"
  (setq m (nth 0 params)
        th (nth 1 params)
        dx (nth 2 params)
        dy (nth 3 params)
        c (cos th)
        s (sin th))
  (list (list (* m c) (- (* m s)) 0.0 dx)
        (list (* m s) (* m c) 0.0 dy)
        (list 0.0 0.0 1.0 0.0)
        (list 0.0 0.0 0.0 1.0)))

(defun geometry:four-param-residual (params src dst / maxd d)
  "计算所有公共点回代后的最大距离残差。"
  "实数（无点对时返回 nil）"
  "(geometry:four-param-residual params src dst)"
  (if (and src dst (= (length src) (length dst)))
      (progn
        (setq maxd 0.0)
        (foreach d (mapcar
                     (function
                      (lambda (a b)
                        (distance (geometry:four-param-apply params a) b)))
                     src dst)
          (if (> d maxd) (setq maxd d)))
        maxd)))
