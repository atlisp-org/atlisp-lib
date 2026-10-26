(defun library:info (id / hit line n)
  "按 id（相对路径去 .dwg）取符号元数据。

id 取自 (library:search ...) 返回的 :id。找不到时退化为按关键字搜索，
返回第一条命中，便于用户直接敲 \"单扇门\" 这种名字。
返回：alist（同 library:search 的单项），找不到返回 nil
示例：(cdr (assoc "off" (library:info \"建筑/建筑平面/平面门窗/平面门库/单扇门\")))"
  (library:load)
  (setq n (strlen id))
  (foreach pair *library:rows*
    (setq line (cdr pair))
    (if (and (null hit)
	     (>= (strlen line) n)
	     (= (substr line 1 n) id)
	     (or (= (strlen line) n) (= (substr line (1+ n) 1) "\t")))
	(setq hit (library:--parse line))))
  (if (null hit)
      (car (library:search id 1 nil))
    hit))
