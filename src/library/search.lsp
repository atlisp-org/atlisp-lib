(defun library:search (kw limit category / qlow cat pref rest pair item all res i cnt)
  "跨目录搜索图库符号（名称 / 拼音 / 拼音首字母 / 路径）。

参数：
  kw       关键字；空串或 nil 表示按目录浏览（配合 category）
  limit    最多返回条数，默认 30
  category 限定专业或二级目录，如 \"电气\" 或 \"电气/元件库\"；nil 不限

返回：alist 列表（字符串键），每项含 "id" "name" "disc" "pyi" "off" "size" "units" "png" "dup"（字符串键）
示例：(library:search \"三扇推拉门\" 5 nil)
      (library:search \"dsm\" 5 \"室内\")      ;; 拼音首字母（单扇门）
      (library:search \"\" 20 \"符号图例\")    ;; 浏览某目录"
  (library:load)
  (setq limit (if (and limit (> limit 0)) limit 30))
  (setq qlow (vl-string-trim " \t" (strcase (if kw kw "") T)))
  (setq cat (if (and category (> (strlen category) 0))
		(strcase category T)))
  (setq pref '() rest '() cnt 0)
  ;; 索引每行是 (小写整行 . 原始行)：先用小写整行做「目录前缀 + 关键字」两段过滤，
  ;; 命中后才解析成 alist——2.4 万行全解析会明显卡顿。
  (foreach pair *library:rows*
    (if (and (< cnt (* limit 20))
	     (or (null cat) (= (substr (car pair) 1 (strlen cat)) cat))
	     (or (= qlow "") (vl-string-search qlow (car pair))))
	(progn
	  (setq cnt (1+ cnt))
	  (setq item (library:--parse (cdr pair)))
	  (if (and (> (strlen qlow) 0)
		   (= (substr (strcase (cdr (assoc "name" item)) T) 1 (strlen qlow)) qlow))
	      (setq pref (cons item pref))
	    (setq rest (cons item rest))))))
  (setq all (append (reverse pref) (reverse rest)))
  (setq res '() i 0)
  (while (and all (< i limit))
    (setq res (cons (car all) res)
	  all (cdr all)
	  i (1+ i)))
  (reverse res))
