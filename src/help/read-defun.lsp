(defun help:read-defun (content / i n ch two in-str bs line-c block-c
                        depth buf form parsed found result)
  "从 Lisp 源码字符串中提取第一个 defun/defun-q 定义（原始表）。"
  "解析成功返回原始表，未找到或解析失败返回 nil"
  "(help:read-defun \"(defun demo:f (a) \\\"说明\\\" a)\")"
  (if (eq (type content) 'STR)
      (progn
        (setq i 1
              n (strlen content)
              depth 0
              in-str nil
              bs 0
              line-c nil
              block-c nil
              buf nil
              found nil
              result nil)
        (while (and (<= i n) (null found))
          (setq ch (substr content i 1)
                two (substr content i 2))
          (cond
            (block-c
             (if (= two "|#")
                 (progn
                   (setq block-c nil i (+ i 2))
                   (if (> depth 0)
                       (setq buf (cons " " buf))))
               (setq i (1+ i))))
            (line-c
             (if (= ch (chr 10))
                 (progn
                   (setq line-c nil)
                   (if (> depth 0)
                       (setq buf (cons " " buf)))))
             (setq i (1+ i)))
            (in-str
             (cond
               ((= ch "\\")
                (setq bs (1+ bs)))
               ((= ch "\"")
                (if (zerop (rem bs 2))
                    (setq in-str nil))
                (setq bs 0))
               (t
                (setq bs 0)))
             (if (> depth 0)
                 (setq buf (cons ch buf)))
             (setq i (1+ i)))
            ((= two "#|")
             (setq block-c T i (+ i 2)))
            ((= ch ";")
             (setq line-c T i (1+ i)))
            ((= ch "\"")
             (setq in-str T
                   bs 0)
             (if (> depth 0)
                 (setq buf (cons ch buf)))
             (setq i (1+ i)))
            ((= ch "(")
             (setq depth (1+ depth)
                   buf (if (= depth 1) (list ch) (cons ch buf))
                   i (1+ i)))
            ((= ch ")")
             (if (> depth 0)
                 (progn
                   (setq buf (cons ch buf)
                         depth (1- depth)
                         i (1+ i))
                   (if (zerop depth)
                       (progn
                         (setq form (apply 'strcat (reverse buf))
                               buf nil
                               parsed (vl-catch-all-apply 'read (list form)))
                         (if (and (not (vl-catch-all-error-p parsed))
                                  (listp parsed)
                                  (or (eq (car parsed) 'defun)
                                      (eq (car parsed) 'defun-q)))
                             (setq found T result parsed)))))
               (setq i (1+ i))))
            (t
             (if (> depth 0)
                 (setq buf (cons ch buf)))
             (setq i (1+ i)))))
        result)
    nil))
