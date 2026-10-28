(defun string:from-list (lst separator)
  "合并连接字符串表，lst 元素为字符串或 ASCII 码均可，空表返回空串"
  "String"
  "(string:from-list '(65 66 67) \",\") => \"A,B,C\"\n(string:from-list '(\"a\" \"b\") \",\") => \"a,b\""
  (if lst
      (strcat (if (numberp (car lst))
                  (chr (car lst))
                (car lst))
              (if (cdr lst)
                  (strcat separator (string:from-list (cdr lst) separator))
                ""))
    ""))
