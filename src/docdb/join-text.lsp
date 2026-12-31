(defun docdb:join-text (lst sep / parts item)
  "将列表元素转为字符串并用 sep 连接（跳过 nil）。"
  "字符串；空表返回空串"
  "(docdb:join-text '(\"a\" \"b\") \" \") => \"a b\""
  (if (null string:from-list) (require 'string:*))
  (if (or (null lst) (not (listp lst)))
      ""
      (progn
        (setq parts nil)
        (foreach item lst
          (if item
              (setq parts (cons (if (eq (type item) 'STR)
                                    item
                                    (vl-princ-to-string item))
                                parts))))
        (string:from-list (reverse parts) sep))))
