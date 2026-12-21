(defun net:query-string (params / parts p k v)
  "把关联表参数编码为 URL 查询串（不含前导 ?）。"
  "字符串"
  "(net:query-string '((\"q\" . \"a b\") (\"n\" . 1))) => \"q=a+b&n=1\""
  (if (null string:from-list) (require 'string:*))
  (setq parts nil)
  (foreach p params
    (setq k (car p)
          v (cdr p))
    (setq k (cond ((stringp k) k)
                  ((numberp k) (rtos k 2 8))
                  ((= (type k) 'SYM) (vl-symbol-name k))
                  (t "")))
    (setq v (cond ((stringp v) v)
                  ((numberp v) (rtos v 2 8))
                  ((= (type v) 'SYM) (vl-symbol-name v))
                  (t "")))
    (setq parts (cons (strcat (net:url-encode k) "=" (net:url-encode v))
                      parts)))
  (if parts (string:from-list (reverse parts) "&") ""))
