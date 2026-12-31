(defun docdb:from-dir (dir / entries)
  "扫描单个目录（不递归）下 .lsp 文件并生成文档记录列表（按函数名排序）。"
  "文档记录列表；目录不存在或无有效函数时返回 nil"
  "(docdb:from-dir \"src/string\")"
  (if (or (null help:from-dir) (null docdb:from-entries))
      (require '(help:* docdb:*)))
  (setq entries (help:from-dir dir))
  (if entries (docdb:from-entries entries)))
