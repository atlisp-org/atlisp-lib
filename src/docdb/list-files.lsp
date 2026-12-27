(defun docdb:list-files (root / sep queue dir name found seen)
  "递归列出目录下所有 .lsp 文件完整路径（按路径排序）。"
  "文件路径列表；目录不存在或没有 .lsp 文件时返回 nil"
  "(docdb:list-files \"src/help\")"
  (if (or (null root) (not (eq (type root) 'STR)) (= root "")
          (not (vl-file-directory-p root)))
      nil
      (progn
        (setq sep (if (and (boundp '$platform) (eq $platform 'linux)) "/" "\\")
              queue (list root)
              seen nil
              found nil)
        (while queue
          (setq dir (car queue)
                queue (cdr queue))
          (if (not (member (strcase dir T) seen))
              (progn
                (setq seen (cons (strcase dir T) seen))
                (foreach name (vl-directory-files dir "*.lsp" 1)
                  (if (and (/= name ".") (/= name ".."))
                      (setq found (cons (strcat dir sep name) found))))
                (foreach name (vl-directory-files dir "*" -1)
                  (if (and (/= name ".") (/= name ".."))
                      (setq queue (append queue
                                          (list (strcat dir sep name)))))))))
        (if found
            (vl-sort found
                     (function
                      (lambda (a b)
                        (< (strcase a T) (strcase b T)))))
            nil))))
