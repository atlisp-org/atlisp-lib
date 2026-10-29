(defun frame:ref-box (ref / box bname bbox pts base)
  "取块参照的**世界**包围盒。
`entity:getbox` 失败时（个别块参照取不到 boundingbox）回退到块内轮廓盒
（`frame:block-box`，块坐标系）再按插入点/旋转/缩放做 BCS->WCS 变换，
四个角都变换后取轴对齐包围盒（因此任意旋转角度也成立）。
来源：private-packages/sd1t 的 sd1t:get-insert-box / get-insert-box-by-subents。"
  "list - (左下 右上)；失败返回 nil"
  "(frame:ref-box (car (entsel)))"
  (require 'frame:*)
  (require 'entity:*)
  (require 'block:*)
  (require 'point:*)
  (if (= 'VLA-OBJECT (type ref))
      (setq ref (vlax-vla-object->ename ref)))
  (if (and ref
	   (= "INSERT" (cdr (assoc 0 (entget ref)))))
      (progn
	(setq box (vl-catch-all-apply 'entity:getbox (list ref 0)))
	(if (and (not (vl-catch-all-error-p box))
		 box
		 (= 2 (length box)))
	    box
	  (progn
	    (setq bname (cdr (assoc 2 (entget ref))))
	    (if (setq bbox (frame:block-box bname))
		(progn
		  (setq base (cdr (assoc 10 (entget (tblobjname "BLOCK" bname)))))
		  (setq pts (mapcar
			     '(lambda (p)
				(block:bcs2wcs p base
					       (cdr (assoc 10 (entget ref)))
					       ;; AutoLISP 的 or 只返回 T/nil，不能当默认值用
					       (if (cdr (assoc 50 (entget ref)))
						 (cdr (assoc 50 (entget ref)))
						 0.0)
					       (if (cdr (assoc 41 (entget ref)))
						 (cdr (assoc 41 (entget ref)))
						 1.0)))
			     (apply 'point:rec-2pt->4pt bbox)))
		  (list (list (apply 'min (mapcar 'car pts))
			      (apply 'min (mapcar 'cadr pts))
			      0.0)
			(list (apply 'max (mapcar 'car pts))
			      (apply 'max (mapcar 'cadr pts))
			      0.0)))))))
    nil))
