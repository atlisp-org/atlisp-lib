(defun file:search (roots pattern max-depth max-results / raw dirs root-keys pats
                    pat queue item dir depth total seen found results full
                    key sep f d)
  "递归搜索多个根目录下的文件，返回完整路径表（按路径排序）。
roots: 目录、分号分隔目录串或目录表；nil 时用当前图纸目录 DWGPREFIX。
pattern: 通配符（如 \"*.dwg\"、\"图框*\"），可用分号分隔多个模式；
nil/\"\"/\"*\" 表示全部文件。
max-depth: 最大递归深度（0=只查根目录，nil=不限制）。
max-results: 最大结果数（nil=不限制）。
纯函数，不弹窗；目录不存在或参数为空返回 nil。"
  "字符串列表或 nil"
  "(file:search \"D:/dwg;D:/lib\" \"*.dwg\" 3 100)"
  (if (null string:split) (require 'string:*))
  ;; 规范化 roots 并去重
  (setq raw (cond
              ((null roots)
               (list (getvar "DWGPREFIX")))
              ((eq 'str (type roots))
               (string:split roots ";"))
              ((listp roots)
               roots)
              (t nil))
        dirs nil
        root-keys nil)
  (foreach d raw
    (if (eq 'str (type d))
        (progn
          (setq d (vl-string-trim " \t\r\n" d))
          (while (and (> (strlen d) 0)
                      (member (last (vl-string->list d)) '(47 92)))
            (setq d (substr d 1 (1- (strlen d)))))
          (if (and (/= d "")
                   (vl-file-directory-p d)
                   (not (member (strcase d T) root-keys)))
              (setq root-keys (cons (strcase d T) root-keys)
                    dirs (append dirs (list d)))))))
  ;; 规范化 pattern
  (setq pats nil)
  (if (or (null pattern)
          (not (eq 'str (type pattern)))
          (= (vl-string-trim " " pattern) "")
          (= (vl-string-trim " " pattern) "*"))
      (setq pats (list "*"))
      (progn
        (foreach pat (string:split pattern ";")
          (setq pat (vl-string-trim " \t" pat))
          (if (/= pat "")
              (setq pats (append pats (list pat)))))))
  (if (null pats)
      (setq pats (list "*")))
  (if (null dirs)
      nil
      (progn
        (setq sep (if (and (boundp '$platform) (eq $platform 'linux)) "/" "\\")
              queue nil
              seen nil
              found nil
              results nil
              total 0)
        (foreach d dirs
          (setq queue (append queue (list (list d 0)))))
        (while (and queue
                    (or (null max-results)
                        (not (numberp max-results))
                        (< total max-results)))
          (setq item (car queue)
                queue (cdr queue)
                dir (car item)
                depth (cadr item))
          (if (not (member (strcase dir T) seen))
              (progn
                (setq seen (cons (strcase dir T) seen))
                ;; 当前目录下的匹配文件
                (foreach pat pats
                  (foreach f (vl-directory-files dir pat 1)
                    (if (and (/= f ".") (/= f "..")
                             (or (null max-results)
                                 (not (numberp max-results))
                                 (< total max-results)))
                        (progn
                          (setq full (strcat dir sep f)
                                key (strcase full T))
                          (if (not (member key found))
                              (setq found (cons key found)
                                    results (cons full results)
                                    total (1+ total)))))))
                ;; 子目录入队
                (if (or (null max-depth)
                        (not (numberp max-depth))
                        (< depth max-depth))
                    (foreach d (vl-directory-files dir "*" -1)
                      (if (and (/= d ".") (/= d ".."))
                          (setq queue
                                (append queue
                                        (list (list (strcat dir sep d)
                                                    (1+ depth)))))))))))
        (if results
            (vl-sort results
                     (function
                      (lambda (a b)
                        (< (strcase a T) (strcase b T)))))
            nil))))
