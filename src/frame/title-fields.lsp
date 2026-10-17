(defun frame:title-fields (frame-pts keys / pts ss items h hh tol)
  "在图框四点范围内取文字，按 `frame:pair-fields` 解析出图签键值（图名/图号/比例/日期…）。
frame-pts：图框四点（世界坐标，形状同 frame:p 的入参）；
keys：键的通配符（逗号分隔），nil 用默认（图名/图号/比例/日期/设计/审核/工程名称）。
同排容差取 `1.5 x 框内文字字高中位数`，对大小字混排的标题栏也够用。
返回 ((键 值 点) ...)；框内没有文字或无可配对项返回 nil。"
  "list - ((键 值 点) ...) 或 nil"
  "(frame:title-fields pts \"*图名*,*图号*,*比例*\")"
  (require 'frame:*)
  (require 'string:*)
  (if (not keys)
      (setq keys "*图名*,*图号*,*比例*,*日期*,*设计*,*审核*,*工程名称*,*项目名称*"))
  (if (setq ss (ssget "CP" frame-pts '((0 . "*TEXT"))))
      (progn
	(setq pts nil h nil)
	(setq i 0)
	(repeat (sslength ss)
	  (setq e (ssname ss i))
	  (setq txt (entity:getdxf e 1))
	  (setq p (cdr (assoc 10 (entget e))))
	  (setq hh (cdr (assoc 40 (entget e))))
	  (if (and txt p) (setq pts (cons (list txt p) pts)))
	  (if hh (setq h (cons hh h)))
	  (setq i (1+ i)))
	(if h
	    (progn
	      (setq h (vl-sort h '<))
	      (setq tol (* 1.5 (nth (fix (/ (length h) 2)) h)))
	      (frame:pair-fields (reverse pts) keys tol))
	  nil))
    nil))
