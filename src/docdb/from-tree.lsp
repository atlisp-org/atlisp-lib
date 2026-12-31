(defun docdb:from-tree (root / files entries f)
  "递归扫描目录树下所有 .lsp 文件并生成文档记录列表（按函数名排序）。"
  "文档记录列表；目录不存在或无有效函数时返回 nil"
  "(docdb:from-tree \"src/help\")"
  (if (or (null docdb:list-files) (null help:from-file)
          (null docdb:from-entries))
      (require '(help:* docdb:*)))
  (setq files (docdb:list-files root)
        entries nil)
  (if files
      (progn
        (foreach f files
          (setq entries (cons (help:from-file f) entries)))
        (docdb:from-entries (reverse entries)))
      nil))
