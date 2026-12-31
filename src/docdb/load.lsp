(defun docdb:load (path / fp line lines content data)
  "读取文档数据库 JSON 文件并解析为 alist（校验 schema 标记）。"
  "文档数据库 alist；文件不存在、解析失败或 schema 不匹配返回 nil"
  "(docdb:load \"docs-db.json\")"
  (if (or (null json:decode) (null string:from-list) (null help:field))
      (require '(help:* json:* string:*)))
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
              (setq content (string:from-list (reverse lines) "\n"))
              (setq data (vl-catch-all-apply 'json:decode (list content)))
              (if (or (null data) (vl-catch-all-error-p data))
                  nil
                  (if (equal (help:field data "schema") "atlisp-docdb")
                      data
                      nil)))))))
