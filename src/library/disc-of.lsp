(defun library:--disc-of (id / pos)
  "取 id 的第一段（专业）。"
  (setq pos (vl-string-search "/" id))
  (if pos (substr id 1 pos) "其他"))
