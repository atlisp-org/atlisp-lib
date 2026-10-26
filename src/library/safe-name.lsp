(defun library:--safe-name (id / s i ch)
  "把 id 变成合法的块名：/ 换成 -，其余 AutoCAD 块名非法字符换成 _。"
  (setq s "" i 1)
  (while (<= i (strlen id))
    (setq ch (substr id i 1))
    (setq s (strcat s (cond
			((= ch "/") "-")
			((member ch '("<" ">" "\\" "\"" ":" ";" "?" "*" "|" "," "=" "`")) "_")
			(t ch))))
    (setq i (1+ i)))
  (setq s (vl-string-trim " ." s))
  (if (> (strlen s) 190) (substr s 1 190) s))
