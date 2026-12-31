(defun sync:function-path (name / s pos ns fn)
  "把函数名（如 string:split）转换为仓库内源文件相对路径。"
  "字符串 - 形如 src/string/split.lsp；参数非法返回 nil"
  "(sync:function-path \"string:split\") => \"src/string/split.lsp\""
  (setq s (cond
            ((eq (type name) 'STR)
             (vl-string-trim " \t\r\n" name))
            ((eq (type name) 'SYM)
             (vl-symbol-name name))
            (t nil)))
  (if (or (null s) (= s "")
          (null (setq pos (vl-string-search ":" s)))
          (= pos 0)
          (= pos (1- (strlen s)))
          (vl-string-search ":" (substr s (+ pos 2)))
          (vl-string-search "/" s)
          (vl-string-search "\\" s)
          (vl-string-search ".." s))
      nil
      (progn
        (setq ns (strcase (substr s 1 pos) T)
              fn (strcase (substr s (+ pos 2)) T))
        (if (or (= ns "") (= fn "")
                (vl-string-search " " ns)
                (vl-string-search " " fn))
            nil
            (strcat "src/" ns "/" fn ".lsp")))))
