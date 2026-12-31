(defun docdb:sql-quote (value / s)
  "将值格式化为 SQL 字面量（字符串加单引号并转义，nil 为 NULL）。"
  "SQL 字面量字符串"
  "(docdb:sql-quote \"it's\") => \"'it''s'\""
  (if (null docdb:sql-escape) (require 'docdb:*))
  (if (null value)
      "NULL"
      (progn
        (setq s (if (eq (type value) 'STR)
                    value
                    (vl-princ-to-string value)))
        (strcat "'" (docdb:sql-escape s) "'"))))
