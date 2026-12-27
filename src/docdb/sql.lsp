(defun docdb:sql (db / records lines header rec)
  "将文档数据库导出为 SQLite/PostgreSQL 兼容的建表与插入脚本。"
  "SQL 字符串；数据库无记录时返回 nil"
  "(docdb:sql (docdb:build \"src/help\"))"
  (if (or (null docdb:records) (null help:field) (null docdb:sql-quote)
          (null docdb:join-text) (null string:from-list))
      (require '(help:* docdb:* string:*)))
  (setq records (docdb:records db))
  (if (or (null records) (not (listp records)))
      nil
      (progn
        (setq lines
              (list "CREATE TABLE IF NOT EXISTS atlisp_functions ("
                    "  name TEXT PRIMARY KEY,"
                    "  namespace TEXT,"
                    "  usage TEXT,"
                    "  params TEXT,"
                    "  locals TEXT,"
                    "  description TEXT,"
                    "  returns TEXT,"
                    "  examples TEXT,"
                    "  file TEXT"
                    ");"
                    (strcat "CREATE INDEX IF NOT EXISTS idx_atlisp_functions_namespace"
                            " ON atlisp_functions(namespace);"))
              header (strcat "INSERT INTO atlisp_functions "
                             "(name, namespace, usage, params, locals, "
                             "description, returns, examples, file) VALUES ("))
        (foreach rec records
          (setq lines
                (append lines
                        (list (strcat header
                                      (docdb:sql-quote (help:field rec "name"))
                                      ", "
                                      (docdb:sql-quote (help:field rec "namespace"))
                                      ", "
                                      (docdb:sql-quote (help:field rec "usage"))
                                      ", "
                                      (docdb:sql-quote
                                       (docdb:join-text
                                        (help:field rec "params") " "))
                                      ", "
                                      (docdb:sql-quote
                                       (docdb:join-text
                                        (help:field rec "locals") " "))
                                      ", "
                                      (docdb:sql-quote (help:field rec "description"))
                                      ", "
                                      (docdb:sql-quote (help:field rec "returns"))
                                      ", "
                                      (docdb:sql-quote
                                       (docdb:join-text
                                        (help:field rec "examples") "\n"))
                                      ", "
                                      (docdb:sql-quote (help:field rec "file"))
                                      ");")))))
        (string:from-list lines "\n"))))
