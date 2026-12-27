(defun docdb:record (entry / name ns pos params locals desc ret examples file usage)
  "将帮助条目规范化为文档数据库记录（补充命名空间与用法字段）。"
  "文档记录 alist；缺少有效函数名时返回 nil"
  "(docdb:record (help:from-file \"src/string/split.lsp\"))"
  (if (or (null help:field) (null help:usage))
      (require 'help:*))
  (setq name (help:field entry "name"))
  (if (or (null name) (not (eq (type name) 'STR)) (= name ""))
      nil
      (progn
        (setq pos (vl-string-search ":" name)
              ns (if pos (strcase (substr name 1 pos) T) "")
              params (help:field entry "params")
              locals (help:field entry "locals")
              desc (help:field entry "description")
              ret (help:field entry "returns")
              examples (help:field entry "examples")
              file (help:field entry "file")
              usage (help:usage entry))
        (list (cons "name" name)
              (cons "namespace" ns)
              (cons "usage" (if (eq (type usage) 'STR) usage ""))
              (cons "params" (if (listp params) params))
              (cons "locals" (if (listp locals) locals))
              (cons "description" (if (eq (type desc) 'STR) desc ""))
              (cons "returns" (if (eq (type ret) 'STR) ret ""))
              (cons "examples" (if (listp examples) examples))
              (cons "file" (if (eq (type file) 'STR) file ""))))))
