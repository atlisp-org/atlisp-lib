(defun library:by-block-name (name / hit pair line pos id)
  "按块名反查图库 id（library:insert 生成的块名 = 清洗后的 id）。

参数：name 块名（如 \"建筑-建筑平面-平面门窗-平面门库-单扇门\"）
返回：alist（同 library:search 的单项），非图库块返回 nil
示例：(library:by-block-name (entity:getdxf (entlast) 2))"
  (library:load)
  (foreach pair *library:rows*
    (if (null hit)
	(progn
	  (setq line (cdr pair))
	  (setq pos (vl-string-search "\t" line))
	  (setq id (if pos (substr line 1 pos) line))
	  (if (= (library:--safe-name id) name)
	      (setq hit (library:--parse line))))))
  hit)
