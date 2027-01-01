(defun svg:write-file (path content / stream res ok f asc chars c)
  "以 UTF-8 编码将完整字符串写入文件，优先 ADODB.Stream，失败回退数字实体。"
  "成功返回 t，失败返回 nil"
  "(svg:write-file \"D:/tmp/a.svg\" \"<svg/>\")"
  (setq ok nil res nil stream nil)
  (vl-load-com)
  (setq stream
        (vl-catch-all-apply 'vlax-create-object (list "ADODB.Stream")))
  (if (and stream (not (vl-catch-all-error-p stream))
           (= 'vla-object (type stream)))
      (progn
        (setq res (vl-catch-all-apply 'vlax-put-property
                                      (list stream 'Type 2)))
        (if (not (vl-catch-all-error-p res))
            (setq res (vl-catch-all-apply 'vlax-put-property
                                          (list stream 'Charset "utf-8"))))
        (if (not (vl-catch-all-error-p res))
            (setq res (vl-catch-all-apply 'vlax-invoke-method
                                          (list stream 'Open nil nil nil nil nil))))
        (if (not (vl-catch-all-error-p res))
            (setq res (vl-catch-all-apply 'vlax-invoke-method
                                          (list stream 'WriteText content 0))))
        (if (not (vl-catch-all-error-p res))
            (setq res (vl-catch-all-apply
                        'vlax-invoke-method
                        (list stream 'SaveToFile path 2))))
        (if (not (vl-catch-all-error-p res))
            (setq ok t))
        (vl-catch-all-apply 'vlax-invoke-method (list stream 'Close))
        (vl-catch-all-apply 'vlax-release-object (list stream))))
  (if (not ok)
      (progn
        (setq chars nil)
        (foreach c (vl-string->list content)
          (if (< c 128)
              (setq chars (cons (chr c) chars))
              (setq chars (cons (strcat "&#" (itoa c) ";") chars))))
        (setq asc (string:from-list (reverse chars) ""))
        (setq f (open path "w"))
        (if f
            (progn
              (write-line asc f)
              (close f)
              (setq ok t)))))
  (if ok t nil))
