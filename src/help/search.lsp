(defun help:search (entries keyword / kw res entry key val v hay)
  "在帮助条目列表中按关键字检索名称、参数、说明、返回值和示例（不区分大小写）。"
  "匹配的帮助条目列表（保留原顺序）"
  "(help:search (help:from-dir \"src/string\") \"split\")"
  (if (or (null entries) (not (listp entries)))
      nil
      (progn
        (setq kw (strcase
                  (cond
                    ((eq (type keyword) 'STR) (vl-string-trim " \t" keyword))
                    ((eq (type keyword) 'SYM) (vl-symbol-name keyword))
                    (t ""))
                  T))
        (if (= kw "")
            entries
            (progn
              (setq res nil)
              (foreach entry entries
                (setq hay "")
                (foreach key '("name" "params" "description"
                               "returns" "examples")
                  (setq val (help:field entry key))
                  (cond
                    ((eq (type val) 'STR)
                     (setq hay (strcat hay " " val)))
                    ((listp val)
                     (foreach v val
                       (if (eq (type v) 'STR)
                           (setq hay (strcat hay " " v))
                         (if v
                             (setq hay (strcat hay " "
                                               (vl-princ-to-string v)))))))))
                (if (vl-string-search kw (strcase hay T))
                    (setq res (cons entry res))))
              (reverse res))))))
