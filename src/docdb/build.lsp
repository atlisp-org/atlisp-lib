(defun docdb:build (root version source / records ver src)
  "扫描目录树生成文档数据库 alist（schema/version/source/count/records）。"
  "文档数据库 alist；目录下无有效函数时返回 nil"
  "(docdb:build \"src/help\" \"1.0.0\")"
  (if (null docdb:from-tree)
      (require 'docdb:*))
  (setq ver (if (and (eq (type version) 'STR) (/= version ""))
                version
                "1.0.0")
        src (if (and (eq (type root) 'STR) (/= root ""))
                root
                "src")
        src (if (and (eq (type source) 'STR) (/= source ""))
                source
                src)
        records (docdb:from-tree (if (and (eq (type root) 'STR) (/= root ""))
                                    root
                                    "src")))
  (if records
      (list (cons "schema" "atlisp-docdb")
            (cons "version" ver)
            (cons "source" src)
            (cons "count" (length records))
            (cons "records" records))
      nil))
