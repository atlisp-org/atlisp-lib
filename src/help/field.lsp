(defun help:field (entry key / k found pair pk)
  "读取帮助条目 alist 中的字段，键可为字符串或符号（忽略大小写）。"
  "字段值；条目或键非法时返回 nil"
  "(help:field (help:from-file \"src/string/split.lsp\") \"name\")"
  (setq k (cond
            ((eq (type key) 'STR) key)
            ((eq (type key) 'SYM) (vl-symbol-name key))
            (t nil)))
  (if (and (listp entry) k)
      (progn
        (foreach pair entry
          (if (and (null found) (vl-consp pair))
              (progn
                (setq pk (car pair))
                (if (or (and (eq (type pk) 'STR)
                             (= (strcase pk T) (strcase k T)))
                        (and (eq (type pk) 'SYM)
                             (= (strcase (vl-symbol-name pk) T)
                                (strcase k T))))
                    (setq found (cons T (cdr pair)))))))
        (cdr found))))
