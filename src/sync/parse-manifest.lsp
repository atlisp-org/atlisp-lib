(defun sync:parse-manifest (data / obj schema entries out e path hash ok)
  "解析并校验同步清单（JSON 字符串或已解码 alist），返回规范化清单。"
  "规范化清单 alist；非法或 schema 不匹配返回 nil"
  "(sync:parse-manifest (sync:manifest-json \"src/string\"))"
  (if (or (null help:field) (null json:decode))
      (require '(help:* json:*)))
  (setq obj (cond
              ((eq (type data) 'STR)
               (vl-catch-all-apply 'json:decode (list data)))
              ((listp data) data)
              (t nil)))
  (if (vl-catch-all-error-p obj)
      (setq obj nil))
  (if (or (null obj) (not (listp obj)))
      nil
      (progn
        (setq schema (help:field obj "schema"))
        (if (not (and (eq (type schema) 'STR) (= schema "atlisp-sync")))
            nil
            (progn
              (setq entries (help:field obj "entries")
                    out nil
                    ok T)
              (if (and entries (not (listp entries)))
                  (setq ok nil))
              (if ok
                  (foreach e entries
                    (setq path (help:field e "path")
                          hash (help:field e "hash"))
                    (if (and (eq (type path) 'STR) (/= path "")
                             (null (member (substr path 1 1)
                                           '("/" "\\")))
                             (null (vl-string-search ".." path))
                             (null (vl-string-search ":" path))
                             (eq (type hash) 'STR) (/= hash ""))
                        (setq out
                              (cons
                               (list (cons "path" path)
                                     (cons "hash" hash)
                                     (cons "size" (help:field e "size")))
                               out))
                      (setq ok nil))))
              (if ok
                  (progn
                    (setq out (reverse out))
                    (list (cons "schema" "atlisp-sync")
                          (cons "count" (length out))
                          (cons "entries" out)))
                nil))))))
