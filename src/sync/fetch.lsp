(defun sync:fetch (uri dest / resp parent tmp ok mode fp)
  "从 URI 下载文本内容并原子写入 dest（先写 .part 再替换）。"
  "dest 路径；参数非法或下载失败返回 nil"
  "(sync:fetch \"https://gitee.com/atlisp/atlisp-lib/raw/main/src/m/gcd.lsp\" \"m/gcd.lsp\")"
  (if (or (null net:http-request) (null sync:mkdirs))
      (require '(net:* sync:*)))
  (if (or (not (eq (type uri) 'STR)) (= uri "")
          (not (eq (type dest) 'STR)) (= dest ""))
      nil
      (progn
        (setq tmp (strcat dest ".part")
              parent (vl-filename-directory dest))
        (if (findfile tmp) (vl-file-delete tmp))
        (if (and (eq (type parent) 'STR) (/= parent ""))
            (setq ok (sync:mkdirs parent))
          (setq ok T))
        (if (null ok)
            nil
            (progn
              (setq resp (net:http-request "GET" uri nil nil nil 30))
              (if (not (eq (type resp) 'STR))
                  nil
                  (progn
                    (setq mode (if (and (numberp (getvar "lispsys"))
                                        (> (getvar "lispsys") 0))
                                   '("w" "utf8")
                                 '("w")))
                    (setq fp (vl-catch-all-apply 'open (cons tmp mode)))
                    (if (or (null fp) (vl-catch-all-error-p fp))
                        nil
                        (progn
                          (princ resp fp)
                          (close fp)
                          (if (findfile dest) (vl-file-delete dest))
                          (setq ok (vl-catch-all-apply
                                    'vl-file-rename (list tmp dest)))
                          (if (and (not (vl-catch-all-error-p ok))
                                   (findfile dest))
                              dest
                            (progn
                              (if (findfile tmp)
                                  (vl-file-delete tmp))
                              nil)))))))))))
