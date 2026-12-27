(defun docdb:stats (db / records total documented counts rec ns desc found pair)
  "统计文档数据库记录数、有说明文档数及按命名空间分布。"
  "统计 alist（total/documented/undocumented/namespaces）；无记录返回 nil"
  "(docdb:stats (docdb:build \"src/help\"))"
  (if (or (null docdb:records) (null help:field))
      (require '(help:* docdb:*)))
  (setq records nil)
  (foreach rec (docdb:records db)
    (if (and (listp rec) (help:field rec "name"))
        (setq records (cons rec records))))
  (setq records (reverse records)
        total (length records))
  (if (or (null records) (zerop total))
      nil
      (progn
        (setq documented 0
              counts nil)
        (foreach rec records
          (setq desc (help:field rec "description")
                ns (help:field rec "namespace"))
          (if (and (eq (type desc) 'STR) (/= desc ""))
              (setq documented (1+ documented)))
          (if (and (eq (type ns) 'STR) (/= ns ""))
              (setq ns (strcase ns T))
              (setq ns ""))
          (setq found nil)
          (foreach pair counts
            (if (equal (car pair) ns)
                (setq found T)))
          (if found
              (setq counts
                    (mapcar
                     (function
                      (lambda (p)
                        (if (equal (car p) ns)
                            (cons ns (1+ (cdr p)))
                            p)))
                     counts))
              (setq counts (cons (cons ns 1) counts))))
        (list (cons "total" total)
              (cons "documented" documented)
              (cons "undocumented" (- total documented))
              (cons "namespaces"
                    (vl-sort counts
                             (function
                              (lambda (a b)
                                (< (strcase (car a) T)
                                   (strcase (car b) T))))))))))
