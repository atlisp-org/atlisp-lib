(defun svg:line-width (ent / lw cw typ)
  "获取图元的 SVG 线宽，多段线优先常量宽度 43，其次线宽 370，默认 1。"
  "数值线宽"
  "(svg:line-width (car (entsel)))"
  (setq typ (entity:getdxf ent 0)
        cw (entity:getdxf ent 43)
        lw (entity:getdxf ent 370))
  (cond
    ((and (member typ (list "LWPOLYLINE" "POLYLINE"))
          (numberp cw) (> cw 0.0))
     cw)
    ((and (numberp lw) (> lw 0.0)) (/ lw 100.0))
    (t 1.0)))
