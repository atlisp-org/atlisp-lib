(defun docdb:sql-escape (str / s)
  "转义 SQL 字符串字面量中的单引号（' -> ''）。"
  "转义后的字符串；非字符串按空串处理"
  "(docdb:sql-escape \"it's\") => \"it''s\""
  (if (null string:subst-all) (require 'string:*))
  (setq s (if (eq (type str) 'STR) str ""))
  (string:subst-all "''" "'" s))
