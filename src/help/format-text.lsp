(defun help:format-text (entry / usage desc ret examples lines)
  "将帮助条目渲染为命令行纯文本渠道输出。"
  "字符串；无效条目返回 nil"
  "(help:format-text (help:from-file \"src/string/split.lsp\"))"
  (if (null string:from-list)
      (require 'string:*))
  (setq usage (help:usage entry))
  (if (null usage)
      nil
      (progn
        (setq desc (help:field entry "description")
              ret (help:field entry "returns")
              examples (help:field entry "examples")
              lines (list usage))
        (if (and (eq (type desc) 'STR) (/= desc ""))
            (setq lines (append lines (list (strcat "说明: " desc)))))
        (if (and (eq (type ret) 'STR) (/= ret ""))
            (setq lines (append lines (list (strcat "返回: " ret)))))
        (if (and examples (listp examples) examples)
            (setq lines
                  (append lines
                          (list "示例:")
                          (mapcar
                           (function
                            (lambda (ex)
                              (strcat "  "
                                      (if (eq (type ex) 'STR)
                                          ex
                                        (vl-princ-to-string ex)))))
                           examples))))
        (string:from-list lines "\n"))))
