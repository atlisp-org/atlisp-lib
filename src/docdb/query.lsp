(defun docdb:query (db keyword namespace / records res rec ns kw ns-key rns)
  "在文档数据库中按关键字与命名空间过滤检索（不区分大小写，保留记录顺序）。"
  "匹配的文档记录列表；无匹配或数据库无效返回 nil"
  "(docdb:query db \"split\" \"string\")"
  (if (or (null docdb:records) (null docdb:record-text) (null help:field))
      (require '(help:* docdb:*)))
  (setq records (docdb:records db))
  (if (or (null records) (not (listp records)))
      nil
      (progn
        (setq kw (strcase
                  (cond
                    ((eq (type keyword) 'STR) (vl-string-trim " \t" keyword))
                    ((eq (type keyword) 'SYM) (vl-symbol-name keyword))
                    (t ""))
                  T)
              ns (cond
                   ((eq (type namespace) 'STR) (vl-string-trim " \t" namespace))
                   ((eq (type namespace) 'SYM) (vl-symbol-name namespace))
                   (t ""))
              ns-key (if (= ns "") "" (strcase ns T))
              res nil)
        (foreach rec records
          (if (and (listp rec) (help:field rec "name"))
              (progn
                (setq rns (help:field rec "namespace"))
                (if (or (= ns-key "")
                        (and (eq (type rns) 'STR)
                             (= (strcase rns T) ns-key)))
                    (if (or (= kw "")
                            (and (eq (type kw) 'STR)
                                 (vl-string-search
                                  kw
                                  (strcase (docdb:record-text rec) T))))
                        (setq res (cons rec res)))))))
        (reverse res))))
