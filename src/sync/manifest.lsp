(defun sync:manifest (root / files full content fp line lines entries size)
  "递归扫描目录下 .lsp 文件，生成函数同步清单（相对路径/校验和/大小）。"
  "清单 alist（schema/count/entries）；目录无效返回 nil"
  "(sync:manifest \"src/string\")"
  (if (or (null sync:list-files) (null sync:path-join)
          (null sync:checksum) (null string:from-list))
      (require '(sync:* string:*)))
  (if (or (not (eq (type root) 'STR)) (= root "")
          (not (vl-file-directory-p root)))
      nil
      (progn
        (setq files (sync:list-files root)
              entries nil)
        (foreach rel files
          (setq full (sync:path-join root rel))
          (if full
              (progn
                (setq fp (vl-catch-all-apply 'open (list full "r")))
                (if (or (null fp) (vl-catch-all-error-p fp))
                    (setq content nil)
                  (progn
                    (setq lines nil)
                    (while (setq line (read-line fp))
                      (setq lines (cons line lines)))
                    (close fp)
                    (setq content (if lines
                                      (string:from-list (reverse lines) "\n")
                                    ""))))
                (if content
                    (progn
                      (setq size (vl-file-size full))
                      (setq entries
                            (cons
                             (list (cons "path" rel)
                                   (cons "hash" (sync:checksum content))
                                   (cons "size" (if (numberp size) size 0)))
                             entries)))))))
        (setq entries (reverse entries))
        (list (cons "schema" "atlisp-sync")
              (cons "count" (length entries))
              (cons "entries" entries)))))
