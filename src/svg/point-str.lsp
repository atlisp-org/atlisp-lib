(defun svg:xy (pt ctx / p)
  "将世界坐标点经变换矩阵与 viewBox 坐标变换为二维坐标表。"
  "二维坐标表 (x y)"
  "(svg:xy '(0 0 0) ctx)"
  (setq p (svg:xf-apply pt (nth 3 ctx)))
  (list (- (car p) (nth 0 ctx)) (- (nth 1 ctx) (cadr p))))

(defun svg:point-str (pt ctx / p)
  "将世界坐标点按变换矩阵和 viewBox 坐标变换为 \"x,y\" 字符串。"
  "\"x,y\" 字符串"
  "(svg:point-str '(0 0 0) ctx)"
  (setq p (svg:xy pt ctx))
  (strcat (svg:num (car p)) "," (svg:num (cadr p))))

(defun svg:points-str (pts ctx)
  "将点表转换为 SVG points 属性所需的空格分隔坐标字符串。"
  "坐标字符串"
  "(svg:points-str '((0 0) (1 1)) ctx)"
  (string:from-list
    (mapcar (function (lambda (p) (svg:point-str p ctx))) pts) " "))

(defun svg:path-d (pts ctx closed / p res)
  "将点表转换为 SVG path 的 d 数据，closed 为真时追加 Z。"
  "path 的 d 字符串"
  "(svg:path-d '((0 0) (1 0) (1 1)) ctx nil)"
  (if pts
      (progn
        (setq res (strcat "M " (svg:point-str (car pts) ctx)))
        (foreach p (cdr pts)
          (setq res (strcat res " L " (svg:point-str p ctx))))
        (if closed
            (setq res (strcat res " Z")))
        res)
      ""))
