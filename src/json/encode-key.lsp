(defun json:encode-key (k)
  "将 JSON 对象键转换为字符串（字符串原样返回，符号取符号名，其他转字符串）。"
  "字符串"
  "(json:encode-key 'name) => \"name\""
  (cond
    ((stringp k) k)
    ((= (type k) 'SYM) (vl-symbol-name k))
    (t (vl-princ-to-string k))))
