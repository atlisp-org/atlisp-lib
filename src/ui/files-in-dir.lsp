(defun ui:dir-normalize (dir / sep)
  "目录规范化：去掉尾部 / 或 \\，再补一个分隔符。dir 为 nil 返回 nil。"
  "以分隔符结尾的目录字符串"
  "(ui:dir-normalize \"D:/lib\") => \"D:\\\\lib\\\\\""
  (if (null dir)
      nil
      (progn
        (while (and (> (strlen dir) 0)
                    (member (last (vl-string->list dir)) '(47 92)))
          (setq dir (substr dir 1 (1- (strlen dir)))))
        (setq sep (if (and (boundp '$platform) (eq $platform 'linux)) "/" (chr 92)))
        (strcat dir sep))))

(defun ui:files-in-dir (dir exts / d pats res seen f key fkey)
  "列出目录下指定扩展名的文件（完整路径，按文件名排序）。
dir 不存在或不是目录返回 nil；exts 为分号分隔的扩展名（如 \"dwg;dwt;dws\"），
\"*\" 表示全部。纯函数，不弹窗，便于 MCP 直接测试。"
  "字符串列表或 nil"
  "(ui:files-in-dir \"D:/lib\" \"dwg;dwt\")"
  (if (or (null dir) (not (vl-file-directory-p dir)))
      nil
      (progn
        (setq d (ui:dir-normalize dir))
        (if (or (null exts) (= exts "") (= exts "*"))
            (setq pats (list "*"))
            (setq pats (mapcar (function (lambda (e)
                                           (if (= e "*") "*" (strcat "*." e))))
                               (string:split exts ";"))))
        (setq res nil seen nil)
        (foreach key pats
          (setq key (vl-string-trim " " key))
          (if (/= key "")
              (foreach f (vl-directory-files d key 1)
                (setq fkey (strcase f T))
                (if (not (member fkey seen))
                    (progn
                      (setq seen (cons fkey seen))
                      (setq res (cons (strcat d f) res)))))))
        (vl-sort res
                 (function (lambda (a b)
                             (< (strcase (vl-filename-base a) T)
                                (strcase (vl-filename-base b) T))))))))
