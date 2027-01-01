(defun svg:line->svg (ent ctx / typ pts closed raw fl tol p1 p2)
  "将 LINE/LWPOLYLINE/POLYLINE 转为 SVG polyline 元素，含凸度圆弧离散。"
  "SVG 元素字符串列表，失败返回 nil"
  "(svg:line->svg (car (entsel)) ctx)"
  (setq typ (entity:getdxf ent 0)
        tol (max (/ (nth 2 ctx) 200.0) 1e-6)
        closed nil)
  (cond
    ((= typ "LINE")
     (setq p1 (entity:getdxf ent 10)
           p2 (entity:getdxf ent 11))
     (if (and p1 p2)
         (setq pts (list p1 p2))))
    ((= typ "LWPOLYLINE")
     (setq fl (entity:getdxf ent 70)
           closed (and fl (= 1 (logand 1 fl)))
           raw (svg:lwpl-verts ent)
           pts (svg:verts-points raw closed tol)))
    ((= typ "POLYLINE")
     (setq fl (entity:getdxf ent 70)
           closed (and fl (= 1 (logand 1 fl)))
           raw (svg:pline-verts ent)
           pts (svg:verts-points raw closed tol)))
    (t (setq pts nil)))
  (if (and pts (>= (length pts) 2))
      (list (strcat "<polyline points=\"" (svg:points-str pts ctx) "\" "
                    (svg:stroke-style ent) " />"))
      nil))
