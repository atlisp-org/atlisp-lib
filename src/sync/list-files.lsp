(defun sync:list-files (root / sep queue item dir rel name found seen full)
  "递归列出目录下所有 .lsp 文件，返回相对 root 的路径（统一用 / 分隔）。"
  "相对路径字符串列表（按路径排序）；目录无效或无文件返回 nil"
  "(sync:list-files \"src/string\")"
  (if (or (null root) (not (eq (type root) 'STR)) (= root "")
          (not (vl-file-directory-p root)))
      nil
      (progn
        (setq sep (if (and (boundp '$platform) (eq $platform 'linux))
                      "/"
                    "\\")
              root (vl-string-right-trim "/\\" root)
              queue (list (list (if (= root "") "/" root) ""))
              seen nil
              found nil)
        (while queue
          (setq item (car queue)
                queue (cdr queue)
                dir (car item)
                rel (cadr item))
          (if (not (member (strcase dir T) seen))
              (progn
                (setq seen (cons (strcase dir T) seen))
                (foreach name (vl-directory-files dir "*.lsp" 1)
                  (if (and (/= name ".") (/= name ".."))
                      (setq found
                            (cons (if (= rel "")
                                      name
                                    (strcat rel "/" name))
                                  found))))
                (foreach name (vl-directory-files dir "*" -1)
                  (if (and (/= name ".") (/= name ".."))
                      (setq full (strcat dir sep name)
                            queue
                            (append queue
                                    (list
                                     (list full
                                           (if (= rel "")
                                               name
                                             (strcat rel "/" name)))))))))))
        (if found
            (vl-sort found
                     (function
                      (lambda (a b)
                        (< (strcase a T) (strcase b T)))))
            nil))))
