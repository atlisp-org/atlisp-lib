(defun list:dot->list (lst)
  "把点对表或一般表转换为一般列表。"
  "列表"
  "(list:dot->list '(1 2 3 . 4)) => '(1 2 3 4)"
  (cond
    ((null lst) nil)
    ((atom lst) (list lst))
    ((listp lst) (cons (car lst) (list:dot->list (cdr lst))))
    (t nil)))
