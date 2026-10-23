(defun frame:ref-p (ref scales tol-ratio tol-len / box p1 p2 w h info scls)
  "判断一个**块参照**（INSERT）是否为图框：取其世界包围盒，再按标准图幅判定。
与 frame:box 使用同一套表、同一套容差、同一个\"歧义取大图幅\"规则。
返回 alist 在 frame:box 的基础上追加 box/width/height，便于调用方直接标记或统计。
可选位传 nil 表示用默认值（AutoLISP 无可选参数）。"
  "list - alist：name/elongation/scale/ratio/box/width/height；不是图框返回 nil"
  "(frame:ref-p (car (entsel)) nil nil nil) =>"
  "  ((\"name\" . \"A2\") (\"elongation\" . \"\") (\"scale\" . 100) (\"ratio\" . 1.4143)"
  "   (\"box\" . ((0.0 0.0 0.0) (59400.0 42000.0 0.0)))"
  "   (\"width\" . 59400.0) (\"height\" . 42000.0))"
  (require 'frame:*)
  (require 'entity:*)
  ;; 兼容 ename 与 vla-object 两种入参
  (if (= 'VLA-OBJECT (type ref))
      (setq ref (vlax-vla-object->ename ref)))
  (if (and ref
	   (= "INSERT" (cdr (assoc 0 (entget ref))))
	   ;; 用 frame:ref-box：entity:getbox 失败时会回退到「块内轮廓盒 + BCS->WCS」
	   (setq box (frame:ref-box ref))
	   (setq p1 (car box)
		 p2 (cadr box))
	   (> (min (setq w (abs (- (car p2) (car p1))))
		   (setq h (abs (- (cadr p2) (cadr p1)))))
	      0.0)
	   ;; 快速排除：短边不在 [min(高)x min(比例), max(高)x max(比例)x max(加长比)] 区间内
	   ;; 的参照不可能是图框（绝大多数符号块在这一步就被挡掉，不必进 frame:box 的 630 次比较）
	   ;; 注意：AutoLISP 没有 let，必须用 progn + setq（曾误用 let，CAD 报
	   ;; 「no function definition: SCLS」，导致本函数与所有调用方（at-plot 块图框识别）全部失效）
	   (progn
	     (setq scls (if scales scales (frame:scales)))
	     (and (<= (* (apply 'min (frame:heights)) (apply 'min scls))
		      (min w h))
		  (>= (* (apply 'max (frame:heights)) (apply 'max scls) (apply 'max (frame:ratios)))
		      (min w h))
		  (setq info (frame:box w h scales tol-ratio tol-len)))))
      (append info
	      (list (cons "box" box)
		    (cons "width" w)
		    (cons "height" h)))
    nil))
