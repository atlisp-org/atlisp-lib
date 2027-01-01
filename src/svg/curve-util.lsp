(defun svg:arc-points (cen rad a1 a2 ccw tol / sweep n i ang pts cx cy)
  "按容差对圆弧采样，返回从起点到终点的二维点表。"
  "二维点表"
  "(svg:arc-points '(0 0 0) 10.0 0.0 (/ pi 2) T 0.5)"
  (if ccw
      (progn
        (setq sweep (- a2 a1))
        (while (<= sweep 1e-12)
          (setq sweep (+ sweep (* 2.0 pi)))))
      (progn
        (setq sweep (- a1 a2))
        (while (<= sweep 1e-12)
          (setq sweep (+ sweep (* 2.0 pi))))
        (setq sweep (- sweep))))
  (setq n (max 4 (min 128
                      (1+ (fix (/ (* rad (abs sweep)) (max tol 1e-6)))))))
  (setq cx (car cen) cy (cadr cen) i 0 pts nil)
  (while (<= i n)
    (setq ang (+ a1 (* sweep (/ (float i) n))))
    (setq pts (cons (list (+ cx (* rad (cos ang)))
                          (+ cy (* rad (sin ang)))) pts))
    (setq i (1+ i)))
  (reverse pts))

(defun svg:bulge-points (p1 p2 bulge tol / cen rad a1 sweep n i ang pts pt1 pt2)
  "将两点及凸度表示的圆弧离散为点表，凸度为 0 时返回直线段。"
  "二维点表"
  "(svg:bulge-points '(0 0) '(10 0) 1.0 0.5)"
  (setq pt1 (list (car p1) (cadr p1))
        pt2 (list (car p2) (cadr p2)))
  (if (or (null bulge) (< (abs bulge) 1e-10))
      (list pt1 pt2)
      (progn
        (setq cen (curve:bulge2o p1 p2 bulge)
              rad (distance pt1 (list (car cen) (cadr cen)))
              a1 (atan (- (cadr p1) (cadr cen)) (- (car p1) (car cen)))
              sweep (* 4.0 (atan bulge))
              n (max 4 (min 128
                          (1+ (fix (/ (* rad (abs sweep)) (max tol 1e-6))))))
              i 0 pts nil)
        (while (<= i n)
          (setq ang (+ a1 (* sweep (/ (float i) n))))
          (setq pts (cons (list (+ (car cen) (* rad (cos ang)))
                                (+ (cadr cen) (* rad (sin ang)))) pts))
          (setq i (1+ i)))
        (setq pts (reverse pts))
        (if (> (length pts) 2)
            (setq pts (append (list pt1)
                              (reverse (cdr (reverse (cdr pts))))
                              (list pt2))))
        pts)))

(defun svg:ellipse-points (cen maj ratio a1 a2 ccw tol
                           / sweep n i ang pts cx cy vx vy nx ny)
  "按容差对椭圆弧采样，maj 为主轴向量，ratio 为短轴与长轴之比。"
  "二维点表"
  "(svg:ellipse-points '(0 0 0) '(10 0 0) 0.5 0.0 pi T 0.5)"
  (if ccw
      (progn
        (setq sweep (- a2 a1))
        (while (<= sweep 1e-12)
          (setq sweep (+ sweep (* 2.0 pi)))))
      (progn
        (setq sweep (- a1 a2))
        (while (<= sweep 1e-12)
          (setq sweep (+ sweep (* 2.0 pi))))
        (setq sweep (- sweep))))
  (setq cx (car cen) cy (cadr cen)
        vx (car maj) vy (cadr maj)
        nx (- (* vy ratio)) ny (* vx ratio)
        n (max 8 (min 256
                      (1+ (fix (/ (* (sqrt (+ (* vx vx) (* vy vy)))
                                     (abs sweep))
                                  (max tol 1e-6))))))
        i 0 pts nil)
  (while (<= i n)
    (setq ang (+ a1 (* sweep (/ (float i) n))))
    (setq pts (cons (list (+ cx (* vx (cos ang)) (* nx (sin ang)))
                          (+ cy (* vy (cos ang)) (* ny (sin ang)))) pts))
    (setq i (1+ i)))
  (reverse pts))

(defun svg:verts-points (verts closed tol / n i v1 v2 seg res)
  "将顶点/凸度表离散为点表，verts 元素为 (点 凸度)，closed 为真时闭合。"
  "二维点表"
  "(svg:verts-points (list (list '(0 0) 0.0) (list '(10 0) 0.0)) nil 0.5)"
  (setq n (length verts))
  (cond
    ((= n 0) nil)
    ((= n 1)
     (list (list (car (car verts)) (cadr (car verts)))))
    (t
     (setq i 0 res nil)
     (while (< i (if closed n (1- n)))
       (setq v1 (nth i verts)
             v2 (nth (rem (1+ i) n) verts)
             seg (svg:bulge-points (car v1) (car v2) (cadr v1) tol))
       (if res
           (setq res (append res (cdr seg)))
           (setq res seg))
       (setq i (1+ i)))
     res)))

(defun svg:sample-curve (ent tol / p0 p1 d0 d1 len n i pts)
  "用 vlax-curve 按曲线长度与容差采样，返回点表。"
  "点表或 nil"
  "(svg:sample-curve (car (entsel)) 0.5)"
  (vl-load-com)
  (setq p0 (vl-catch-all-apply 'vlax-curve-getStartParam (list ent))
        p1 (vl-catch-all-apply 'vlax-curve-getEndParam (list ent)))
  (if (or (null p0) (vl-catch-all-error-p p0)
          (null p1) (vl-catch-all-error-p p1))
      nil
      (progn
        (setq d0 (vl-catch-all-apply
                   'vlax-curve-getDistAtParam (list ent p0))
              d1 (vl-catch-all-apply
                   'vlax-curve-getDistAtParam (list ent p1)))
        (if (and (numberp d0) (numberp d1))
            (setq len (abs (- d1 d0)))
            (setq len (abs (- p1 p0))))
        (setq n (max 16 (min 256
                            (1+ (fix (/ (abs (float len))
                                        (max tol 1e-6))))))
              i 0 pts nil)
        (while (<= i n)
          (setq pts (cons (vlax-curve-getPointAtParam
                            ent (+ p0 (* (- p1 p0) (/ (float i) n)))) pts))
          (setq i (1+ i)))
        (reverse pts))))
