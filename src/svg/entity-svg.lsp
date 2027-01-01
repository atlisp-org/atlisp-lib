(defun svg:entity->svg (ent ctx / typ)
  "按图元类型分发到对应的 SVG 转换函数，不支持类型返回 nil。"
  "SVG 元素字符串列表或 nil"
  "(svg:entity->svg (car (entsel)) ctx)"
  (setq typ (entity:getdxf ent 0))
  (cond
    ((member typ (list "LINE" "LWPOLYLINE" "POLYLINE"))
     (svg:line->svg ent ctx))
    ((= typ "CIRCLE") (svg:circle->svg ent ctx))
    ((member typ (list "ARC" "ELLIPSE" "SPLINE"))
     (svg:curve->svg ent ctx))
    ((member typ (list "TEXT" "MTEXT" "ATTRIB"))
     (svg:text->svg ent ctx))
    ((= typ "INSERT") (svg:insert->svg ent ctx))
    ((= typ "HATCH") (svg:hatch->svg ent ctx))
    ((= typ "DIMENSION") (svg:dimension->svg ent ctx))
    (t nil)))
