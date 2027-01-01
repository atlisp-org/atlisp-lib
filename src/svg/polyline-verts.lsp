(defun svg:lwpl-verts (ent / dxf verts cur bulge item)
  "解析 LWPOLYLINE 的顶点及凸度，返回 ((点 凸度) ...) 列表。"
  "顶点凸度列表"
  "(svg:lwpl-verts (car (entsel)))"
  (setq dxf (entget ent) verts nil cur nil bulge 0.0)
  (foreach item dxf
    (cond
      ((= 10 (car item))
       (if cur
           (setq verts (cons (list cur bulge) verts)))
       (setq cur (cdr item) bulge 0.0))
      ((= 42 (car item))
       (setq bulge (float (cdr item))))))
  (if cur
      (setq verts (cons (list cur bulge) verts)))
  (reverse verts))

(defun svg:pline-verts (ent / e item dxf p bulge verts)
  "解析传统 POLYLINE 的 VERTEX 子图元，返回 ((点 凸度) ...) 列表。"
  "顶点凸度列表"
  "(svg:pline-verts (car (entsel)))"
  (setq e (entnext ent) verts nil)
  (while (and e (= "VERTEX" (entity:getdxf e 0)))
    (setq dxf (entget e) p nil bulge 0.0)
    (foreach item dxf
      (cond
        ((= 10 (car item)) (setq p (cdr item)))
        ((= 42 (car item)) (setq bulge (float (cdr item))))))
    (if p
        (setq verts (cons (list p bulge) verts)))
    (setq e (entnext e)))
  (reverse verts))
