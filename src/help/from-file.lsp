(defun help:from-file (path / fp line lines content raw sym name p item
                       in-locals params locals rest docs desc ret examples)
  "解析单个 .lsp 源文件，提取首个 defun 的文档并生成帮助条目 alist。"
  "帮助条目 alist；文件不存在或无 defun 时返回 nil"
  "(help:from-file \"src/string/split.lsp\")"
  (if (null string:from-list)
      (require 'string:*))
  (if (or (null path) (not (eq (type path) 'STR)) (= path ""))
      nil
      (progn
        (setq fp (vl-catch-all-apply 'open (list path "r")))
        (if (or (null fp) (vl-catch-all-error-p fp))
            nil
            (progn
              (setq lines nil)
              (while (setq line (read-line fp))
                (setq lines (cons line lines)))
              (close fp)
              (setq content (if lines
                                (string:from-list (reverse lines) "\n")
                              "")
                    raw (help:read-defun content))
              (if (null raw)
                  nil
                  (progn
                    (setq sym (cadr raw)
                          name (cond
                                 ((eq (type sym) 'STR) sym)
                                 ((eq (type sym) 'SYM)
                                  (strcase (vl-symbol-name sym) T))
                                 (t nil))
                          p (caddr raw)
                          in-locals nil
                          params nil
                          locals nil)
                    (if (listp p)
                        (foreach item p
                          (cond
                            ((= item '/)
                             (setq in-locals T))
                            ((eq (type item) 'SYM)
                             (if in-locals
                                 (setq locals
                                       (cons (strcase (vl-symbol-name item) T)
                                             locals))
                               (setq params
                                     (cons (strcase (vl-symbol-name item) T)
                                           params)))))))
                    (setq params (reverse params)
                          locals (reverse locals)
                          rest (cdddr raw)
                          docs nil)
                    (while (and rest (eq (type (car rest)) 'STR))
                      (setq docs (cons (car rest) docs)
                            rest (cdr rest)))
                    (setq docs (reverse docs)
                          desc (if docs (car docs) "")
                          ret (if (cdr docs) (cadr docs) "")
                          examples (cddr docs))
                    (if name
                        (list (cons "name" name)
                              (cons "params" params)
                              (cons "locals" locals)
                              (cons "description" desc)
                              (cons "returns" ret)
                              (cons "examples" examples)
                              (cons "file" path))))))))))
