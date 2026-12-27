(defun docdb:record-text (rec / parts val)
  "拼接记录的可检索字段文本（名称、命名空间、用法、说明、返回、参数、示例、文件）。"
  "字符串；无效记录返回空串"
  "(docdb:record-text rec)"
  (if (or (null help:field) (null string:from-list))
      (require '(help:* string:*)))
  (setq parts nil)
  (foreach key '("name" "namespace" "usage" "description" "returns" "file")
    (setq val (help:field rec key))
    (if (and (eq (type val) 'STR) (/= val ""))
        (setq parts (cons val parts))))
  (foreach key '("params" "locals" "examples")
    (setq val (help:field rec key))
    (if (listp val)
        (foreach v val
          (if (eq (type v) 'STR)
              (if (/= v "") (setq parts (cons v parts)))
              (if v (setq parts (cons (vl-princ-to-string v) parts)))))))
  (string:from-list (reverse parts) " "))
