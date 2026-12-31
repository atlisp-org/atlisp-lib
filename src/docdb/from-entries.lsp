(defun docdb:from-entries (entries / res seen rec key recs)
  "将帮助条目列表规范化为按函数名排序、去重的文档记录列表。"
  "文档记录列表；无有效条目返回 nil"
  "(docdb:from-entries (list (help:from-file \"src/string/split.lsp\")))"
  (if (or (null docdb:record) (null help:field))
      (require '(help:* docdb:*)))
  (if (or (null entries) (not (listp entries)))
      nil
      (progn
        (setq res nil
              seen nil)
        (foreach entry entries
          (setq rec (docdb:record entry))
          (if rec
              (progn
                (setq key (strcase (help:field rec "name") T))
                (if (not (member key seen))
                    (setq seen (cons key seen)
                          res (cons rec res))))))
        (setq recs (reverse res))
        (if recs
            (vl-sort recs
                     (function
                      (lambda (a b)
                        (< (strcase (help:field a "name") T)
                           (strcase (help:field b "name") T)))))
            nil))))
