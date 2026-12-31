(defun json:encode-value (v)
  "将 Lisp 值递归编码为 JSON 字符串（nil/T/数字/字符串/符号/关联表/列表）。"
  "字符串"
  "(json:encode-value '((\"a\" . 1))) => \"{\\\"a\\\":1}\""
  (if (null string:from-list) (require 'string:*))
  (cond
    ((null v) "null")
    ((eq v 'T) "true")
    ((numberp v) (json:encode-number v))
    ((stringp v) (strcat "\"" (json:escape v) "\""))
    ((= (type v) 'SYM) (strcat "\"" (json:escape (vl-symbol-name v)) "\""))
    ((listp v)
     (if (vl-every
          '(lambda (p)
             (and (vl-consp p)
                  (or (stringp (car p)) (= (type (car p)) 'SYM))))
          v)
         (strcat "{"
                 (string:from-list
                  (mapcar
                   (function
                     (lambda (p)
                       (strcat "\"" (json:escape (json:encode-key (car p)))
                               "\":" (json:encode-value (cdr p)))))
                   v)
                  ",")
                 "}")
       (strcat "["
               (string:from-list (mapcar 'json:encode-value v) ",")
               "]")))
    (t (strcat "\"" (json:escape (vl-princ-to-string v)) "\""))))
