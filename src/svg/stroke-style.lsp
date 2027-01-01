(defun svg:stroke-style (ent)
  "返回图元的 SVG 描边样式属性字符串，含 stroke 与 stroke-width。"
  "属性字符串"
  "(svg:stroke-style (car (entsel)))"
  (strcat "fill=\"none\" stroke=\"" (svg:color ent)
          "\" stroke-width=\"" (svg:num (svg:line-width ent)) "\""))
