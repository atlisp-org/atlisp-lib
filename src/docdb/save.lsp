(defun docdb:save (db path format / fmt data fp mode)
  "将文档数据库保存到文件：默认 JSON，format 为 \"sql\" 时导出 SQL 脚本。"
  "保存的文件路径；参数无效或写入失败返回 nil"
  "(docdb:save (docdb:build \"src/help\") \"docs-db.json\")"
  (if (or (null docdb:sql) (null json:encode) (null string:from-list))
      (require '(docdb:* json:* string:*)))
  (setq fmt (cond
              ((eq (type format) 'STR)
               (strcase (vl-string-trim " \t" format) T))
              ((eq (type format) 'SYM)
               (strcase (vl-symbol-name format) T))
              (t "JSON")))
  (if (or (null db) (not (eq (type path) 'STR)) (= path "")
          (not (member fmt '("JSON" "SQL"))))
      nil
      (progn
        (setq data (if (= fmt "SQL")
                       (docdb:sql db)
                       (json:encode db)))
        (if (or (null data) (= data ""))
            nil
            (progn
              (setq mode (if (and (numberp (getvar "lispsys"))
                                  (> (getvar "lispsys") 0))
                             '("w" "utf8")
                             '("w")))
              (setq fp (vl-catch-all-apply 'open (cons path mode)))
              (if (or (null fp) (vl-catch-all-error-p fp))
                  nil
                  (progn
                    (write-line data fp)
                    (close fp)
                    path)))))))
