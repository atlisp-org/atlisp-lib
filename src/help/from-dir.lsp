(defun help:from-dir (dir / sep files ch)
  "扫描目录下所有 .lsp 文件并生成帮助条目列表（按文件名排序）。"
  "帮助条目列表；目录不存在时返回 nil"
  "(help:from-dir \"src/string\")"
  (if (or (null dir) (not (eq (type dir) 'STR)) (= dir "")
          (not (vl-file-directory-p dir)))
      nil
      (progn
        (setq sep (if (and (boundp '$platform) (eq $platform 'linux)) "/" "\\")
              files (vl-sort (vl-directory-files dir "*.lsp" 1)
                             (function
                              (lambda (a b)
                                (< (strcase a T) (strcase b T)))))
              ch (last (vl-string->list dir)))
        (vl-remove nil
                   (mapcar (function
                            (lambda (f)
                              (help:from-file
                               (strcat dir
                                       (if (member ch '(47 92)) "" sep)
                                       f))))
                           files)))))
