(defun library:--now ()
  "当前 unix 时间戳（秒）。AutoCAD 的 DATE 是 1900-01-01 起的天数。"
  (fix (* 86400 (- (getvar "DATE") 25569.0))))
