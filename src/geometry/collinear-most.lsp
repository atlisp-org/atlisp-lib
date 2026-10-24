(defun geometry:collinear-most (pts tol / n i j a b d v k grp hit groups cnt
                               best best-pts p q clean)
  "求点集中共线点数最多的点集；tol 为方向分量容差，传 nil 使用默认 1e-8，点表内各点维度需一致"
  "点表 - 共线点数最多的一个点集；重合点会被剔除，点数不足2时返回原点表"
  "(geometry:collinear-most '((0 0) (1 1) (2 2) (3 5)) nil) => ((0 0) (1 1) (2 2))"
  (if (null tol) (setq tol 1.0e-8))
  ;; 剔除重合点，避免重复点把共线计数抬高
  (foreach p pts
    (if (not (vl-some (function (lambda (q) (<= (distance p q) tol))) clean))
      (setq clean (cons p clean))))
  (setq pts (reverse clean)
        n (length pts))
  (if (< n 2)
    pts
    (progn
      (setq i 0)
      (repeat n
        (setq a (nth i pts)
              j (1+ i)
              groups nil)
        ;; 只需向后取点：直线上的最早点作基准时即可覆盖该直线的全部点
        (while (< j n)
          (setq b (nth j pts)
                d (distance a b))
          (if (> d tol)
            (progn
              ;; 单位方向向量，只与方向有关，与两点距离无关
              ;; 首个非零分量取正，使 v 与 -v 归为同一条直线
              (setq v (mapcar (function (lambda (x y) (/ (- x y) d))) b a)
                    k 0)
              (while (and (< k (length v)) (<= (abs (nth k v)) 1.0e-12))
                (setq k (1+ k)))
              (if (and (< k (length v)) (minusp (nth k v)))
                (setq v (mapcar (function (lambda (x) (- x))) v)))
              ;; 在已有方向分组中查找同一方向
              (setq hit nil)
              (foreach grp groups
                (if (and (null hit)
                         (vl-every (function (lambda (x y) (<= (abs (- x y)) tol)))
                           v (car grp)))
                  (setq hit grp)))
              (if hit
                (setq groups (mapcar (function (lambda (g)
                          (if (eq g hit)
                            (cons (car g) (cons b (cdr g)))
                            g)))
                        groups))
                (setq groups (cons (list v b) groups)))))
          (setq j (1+ j)))
        ;; 统计以 a 为基准的各个方向上的点数（含 a 本身）
        (foreach grp groups
          (setq cnt (1+ (length (cdr grp))))
          (if (or (null best) (> cnt best))
            (setq best cnt
                  best-pts (cons a (reverse (cdr grp))))))
        (setq i (1+ i)))
      (if best-pts best-pts pts))))
