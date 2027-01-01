(defun svg:mt-text (ent / dxf parts)
  "读取 MTEXT 的完整文本内容，合并所有组码 3 及组码 1。"
  "原始 MTEXT 字符串"
  "(svg:mt-text (car (entsel)))"
  (setq dxf (entget ent))
  (setq parts
        (mapcar 'cdr
                (vl-remove-if-not
                  (function
                    (lambda (x) (member (car x) (list 1 3))))
                  dxf)))
  (if parts (apply 'strcat parts) ""))

(defun svg:split-lines (str / s found lines pos)
  "按换行符拆分字符串，返回行字符串列表。"
  "字符串列表"
  "(svg:split-lines \"a\\nb\") => (\"a\" \"b\")"
  (setq s (svg:replace-all (chr 13) ""
                           (if (= 'str (type str)) str ""))
        pos 0 lines nil)
  (while (setq found (vl-string-search (chr 10) s pos))
    (setq lines (cons (substr s (1+ pos) (- found pos)) lines)
          pos (1+ found)))
  (setq lines (cons (substr s (1+ pos)) lines))
  (reverse lines))
