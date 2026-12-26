(defun pickset:cluster (ss gap / half boxes clusters newcl box cur merged)
  "对图元进行聚类分析，按片区求图元集的包围盒。"
  "各图元群的包围盒(两点坐标)组成的列表，各包围盒按 gap/2 外扩且互不重叠，按左下角排序"
  "(pickset:cluster (ssget) 1000)"
  (setq half (/ (if (and (numberp gap) (> gap 0)) gap 0.0) 2.0))
  (if (and ss (setq boxes (vl-remove nil (pickset:boxs ss))))
      (progn
        ;; 先按 gap/2 外扩每个包围盒，间距不超过 gap 的图元群会相交
        (setq boxes
              (mapcar
               (function
                 (lambda (x)
                   (list (list (- (caar x) half)
                               (- (cadar x) half))
                         (list (+ (caadr x) half)
                               (+ (cadadr x) half)))))
               boxes))
        (setq clusters nil)
        (foreach box boxes
          (setq cur box merged t)
          (while merged
            (setq merged nil newcl nil)
            (foreach c clusters
              (if (geometry:box-intersectp cur c)
                  (setq cur (geometry:merge-box cur c)
                        merged t)
                  (setq newcl (cons c newcl))))
            (setq clusters newcl))
          (setq clusters (cons cur clusters)))
        (vl-sort clusters
                 (function
                   (lambda (a b / ax ay bx by)
                     (setq ax (caar a) ay (cadar a)
                           bx (caar b) by (cadar b))
                     (if (equal ax bx 1e-6) (< ay by) (< ax bx))))))))
