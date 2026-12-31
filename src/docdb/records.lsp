(defun docdb:records (db)
  "从文档数据库 alist 或记录列表中提取文档记录列表。"
  "文档记录列表；无效输入返回 nil"
  "(docdb:records db)"
  (if (null help:field) (require 'help:*))
  (if (null db)
      nil
      (if (not (listp db))
          nil
          (if (or (help:field db "schema") (help:field db "records"))
              (help:field db "records")
              db))))
