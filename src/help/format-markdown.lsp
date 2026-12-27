(defun help:format-markdown (entry / name usage desc ret examples lines ex)
  "将帮助条目渲染为 Markdown 渠道输出（文档站点/README）。"
  "字符串；无效条目返回 nil"
  "(help:format-markdown (help:from-file \"src/string/split.lsp\"))"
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
              lines (list (strcat "# " name)
                          ""
                          (strcat "**用法**: `" usage "`")))
        (if (and (eq (type desc) 'STR) (/= desc ""))
            (setq lines (append lines (list "" (strcat "**说明**: " desc)))))
        (if (and (eq (type ret) 'STR) (/= ret ""))
            (setq lines (append lines (list "" (strcat "**返回**: " ret)))))
        (if (and examples (listp examples) examples)
            (progn
              (setq lines (append lines (list "" "**示例**:" "" "```lisp")))
              (foreach ex examples
                (setq lines (append lines
                                    (list (if (eq (type ex) 'STR)
                                              ex
                                            (vl-princ-to-string ex))))))
              (setq lines (append lines (list "```")))))
        (string:from-list lines "\n"))))
