(defun svg:color (ent / tc aci rgb)
  "获取图元的 SVG 颜色，优先真彩色组码 420，其次 ACI/图层色，默认黑色。"
  "CSS 颜色字符串，如 \"#000000\""
  "(svg:color (car (entsel)))"
  (setq tc (entity:getdxf ent 420))
  (cond
    ((numberp tc)
     (setq rgb (list (fix (/ tc 65536.0))
                     (fix (/ (rem tc 65536) 256.0))
                     (rem tc 256)))
     (color:rgb2css rgb))
    (t
     (setq aci (entity:get-color ent))
     (if (numberp aci)
         (progn
           (if (< aci 0)
               (setq aci (- aci)))
           (if (= aci 7)
               "#000000"
               (progn
                 (setq rgb (color:aci2rgb aci))
                 (if rgb
                     (color:rgb2css rgb)
                     "#000000"))))
         "#000000"))))
