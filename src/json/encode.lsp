(defun json:encode (data)
  "将 Lisp 数据编码为 JSON 字符串。"
  "字符串"
  "(json:encode '((\"name\" . \"a\") (\"n\" . 1))) => \"{\\\"name\\\":\\\"a\\\",\\\"n\\\":1}\""
  (if (null string:from-list) (require 'string:*))
  (json:encode-value data))
