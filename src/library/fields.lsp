(defun library:--fields (row / lst pos)
  "把一行 TSV 切成字段列表。"
  (setq lst '())
  (while (setq pos (vl-string-search "\t" row))
    (setq lst (cons (substr row 1 pos) lst)
	  row (substr row (+ pos 2))))
  (reverse (cons row lst)))
