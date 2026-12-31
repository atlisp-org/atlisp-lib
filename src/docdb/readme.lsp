(defun docdb:readme ()
  "文档数据库：从 .lsp 源码自动生成 JSON/SQL 文档数据库并支持检索统计。"
  "nil"
  "(docdb:readme)"
  (princ (strcat "文档数据库：\n"
                 "  (docdb:build \"src\" \"1.0.0\")          生成数据库\n"
                 "  (docdb:save db \"docdb.json\")          保存 JSON\n"
                 "  (docdb:save db \"docdb.sql\" \"sql\")    导出 SQL\n"
                 "  (docdb:load \"docdb.json\")             加载数据库\n"
                 "  (docdb:get db \"string:split\")         按名查找\n"
                 "  (docdb:query db \"split\" \"string\")    关键字检索\n"
                 "  (docdb:stats db)                       统计信息\n"))
  (princ))
