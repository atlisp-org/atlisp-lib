(defun json:alist-p (v / ok)
  "判断列表是否为可编码为 JSON 对象的关联表（键为字符串或符号）。"
  "T 或 nil"
  "(json:alist-p '((\"a\" . 1))) => T"
  (setq ok T)
  (foreach p v
    (if (not (and (vl-consp p)
                  (or (stringp (car p)) (= (type (car p)) 'SYM))))
        (setq ok nil)))
  (and ok v))

(defun json:encode (data / enc-key enc-num enc-val)
  "将 Lisp 数据编码为 JSON 字符串。"
  "字符串"
  "(json:encode '((\"name\" . \"a\") (\"n\" . 1))) => \"{\\\"name\\\":\\\"a\\\",\\\"n\\\":1}\""
  (if (null string:from-list) (require 'string:*))
  (defun enc-key (k)
    (cond ((stringp k) k)
          ((= (type k) 'SYM) (vl-symbol-name k))
          (t (vl-princ-to-string k))))
  (defun enc-num (n / s)
    (if (= n (fix n))
        (itoa (fix n))
      (progn
        (setq s (rtos n 2 8))
        (while (and (> (strlen s) 0)
                    (= (substr s (strlen s) 1) "0"))
          (setq s (substr s 1 (1- (strlen s)))))
        (if (and (> (strlen s) 0)
                 (= (substr s (strlen s) 1) "."))
            (setq s (substr s 1 (1- (strlen s)))))
        s)))
  (defun enc-val (v)
    (cond
      ((null v) "null")
      ((eq v 'T) "true")
      ((numberp v) (enc-num v))
      ((stringp v) (strcat "\"" (json:escape v) "\""))
      ((= (type v) 'SYM) (strcat "\"" (json:escape (vl-symbol-name v)) "\""))
      ((listp v)
       (if (json:alist-p v)
           (strcat "{"
                   (string:from-list
                    (mapcar
                     (function
                      (lambda (p)
                        (strcat "\"" (json:escape (enc-key (car p)))
                                "\":" (enc-val (cdr p)))))
                     v)
                    ",")
                   "}")
         (strcat "["
                 (string:from-list (mapcar 'enc-val v) ",")
                 "]")))
      (t (strcat "\"" (json:escape (vl-princ-to-string v)) "\""))))
  (enc-val data))
