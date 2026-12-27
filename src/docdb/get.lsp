(defun docdb:get (db name / records target rec rname found)
  "在文档数据库中按函数名精确查找记录（不区分大小写）。"
  "文档记录 alist；未找到或参数无效返回 nil"
  "(docdb:get db \"string:split\")"
  (if (or (null docdb:records) (null help:field))
      (require '(help:* docdb:*)))
  (setq target (cond
                 ((eq (type name) 'STR) name)
                 ((eq (type name) 'SYM) (vl-symbol-name name))
                 (t nil)))
  (if (or (null target) (= target ""))
      nil
      (progn
        (setq target (strcase (vl-string-trim " \t" target) T)
              records (docdb:records db)
              found nil)
        (foreach rec records
          (if (null found)
              (progn
                (setq rname (help:field rec "name"))
                (if (and (eq (type rname) 'STR)
                         (= (strcase rname T) target))
                    (setq found rec)))))
        found)))
