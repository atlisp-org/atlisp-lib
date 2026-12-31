(defun help:usage (entry / name params)
  "生成函数用法行，如 (string:split str separator)。"
  "字符串；缺少函数名时返回 nil"
  "(help:usage (help:from-file \"src/string/split.lsp\"))"
  (if (null string:from-list)
      (require 'string:*))
  (if (or (null entry) (not (listp entry)))
      nil
      (progn
        (setq name (help:field entry "name")
              params (help:field entry "params"))
        (if (or (null name) (not (eq (type name) 'STR)) (= name ""))
            nil
            (strcat "(" name
                    (if (and params (listp params) params)
                        (strcat " " (string:from-list params " "))
                      "")
                    ")")))))
