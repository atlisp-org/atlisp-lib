(defun svg:circle->svg (ent ctx / cen r sf p rr)
  "将 CIRCLE 转为 SVG circle 元素。"
  "SVG 元素字符串列表，失败返回 nil"
  "(svg:circle->svg (car (entsel)) ctx)"
  (setq cen (entity:getdxf ent 10)
        r (entity:getdxf ent 40)
        sf (svg:xf-scale (nth 3 ctx)))
  (if (and cen (numberp r))
      (progn
        (setq p (svg:xy cen ctx)
              rr (* r sf))
        (list (strcat "<circle cx=\"" (svg:num (car p))
                      "\" cy=\"" (svg:num (cadr p))
                      "\" r=\"" (svg:num rr) "\" "
                      (svg:stroke-style ent) " />")))
      nil))
