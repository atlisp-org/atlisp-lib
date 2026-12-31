(defun help:format-html (entry / name usage desc ret examples lines ex-text)
  "将帮助条目渲染为 HTML 片段渠道输出（帮助文档/Web 页面）。"
  "字符串；无效条目返回 nil"
  "(help:format-html (help:from-file \"src/string/split.lsp\"))"
  (if (null string:from-list)
      (require 'string:*))
  (setq usage (help:usage entry))
  (if (null usage)
      nil
      (progn
        (setq name (help:field entry "name")
              desc (help:field entry "description")
              ret (help:field entry "returns")
              examples (help:field entry "examples")
              lines (list "<div class=\"atlisp-help\">"
                          (strcat "  <h3>" (help:escape-html name) "</h3>")
                          (strcat "  <pre><code>"
                                  (help:escape-html usage)
                                  "</code></pre>")))
        (if (and (eq (type desc) 'STR) (/= desc ""))
            (setq lines
                  (append lines
                          (list (strcat "  <p><strong>说明</strong>: "
                                        (help:escape-html desc)
                                        "</p>")))))
        (if (and (eq (type ret) 'STR) (/= ret ""))
            (setq lines
                  (append lines
                          (list (strcat "  <p><strong>返回</strong>: "
                                        (help:escape-html ret)
                                        "</p>")))))
        (if (and examples (listp examples) examples)
            (progn
              (setq ex-text (string:from-list
                             (mapcar (function
                                      (lambda (ex)
                                        (if (eq (type ex) 'STR)
                                            ex
                                          (vl-princ-to-string ex))))
                                     examples)
                             "\n"))
              (setq lines
                    (append lines
                            (list "  <p><strong>示例</strong>:</p>"
                                  (strcat "  <pre><code>"
                                          (help:escape-html ex-text)
                                          "</code></pre>"))))))
        (setq lines (append lines (list "</div>")))
        (string:from-list lines "\n"))))
