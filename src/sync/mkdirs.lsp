(defun sync:mkdirs (dir / clean i last-pos parent res err)
  "递归创建目录，父目录不存在时逐级创建。"
  "T - 目录已存在或创建成功；nil - 参数无效或创建失败"
  "(sync:mkdirs \"D:/atlisp/src/string\")"
  (if (or (null dir) (not (eq (type dir) 'STR))
          (= (vl-string-trim " \t" dir) ""))
      nil
      (progn
        (setq clean (vl-string-right-trim "/\\" dir))
        (if (or (= clean "")
                (vl-file-directory-p dir)
                (vl-file-directory-p clean))
            T
            (progn
              (setq i (strlen clean)
                    last-pos nil)
              (while (and (> i 0) (null last-pos))
                (if (member (ascii (substr clean i 1)) '(47 92))
                    (setq last-pos i))
                (setq i (1- i)))
              (if (and last-pos (> last-pos 1))
                  (progn
                    (setq parent (substr clean 1 (1- last-pos)))
                    (if (and (= (strlen parent) 2)
                             (= (substr parent 2 1) ":"))
                        (setq res T)
                      (setq res (sync:mkdirs parent)))
                    (if res
                        (progn
                          (if (not (vl-file-directory-p clean))
                              (progn
                                (setq err (vl-catch-all-apply
                                           'vl-mkdir (list clean)))
                                (if (vl-catch-all-error-p err)
                                    nil)))
                          (vl-file-directory-p clean))
                      nil))
                (progn
                  (if (not (vl-file-directory-p clean))
                      (progn
                        (setq err (vl-catch-all-apply
                                   'vl-mkdir (list clean)))
                        (if (vl-catch-all-error-p err)
                            nil)))
                  (vl-file-directory-p clean))))))))
