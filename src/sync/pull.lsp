(defun sync:pull (target-root remote-manifest provider repo branch prefix /
                  remote pre local diff added updated deleted todo item
                  tag path url dest ok failed out-added out-updated
                  out-deleted)
  "按远端清单从 gitee/github 增量拉取函数文件到 target-root，并删除废弃文件。
prefix 为仓库内源目录前缀（默认 \"src\"），remote-manifest 可传清单 alist 或 JSON。"
  "alist（added/updated/deleted/failed 路径列表）；参数非法返回 nil"
  "(sync:pull \"local/src\" remote-manifest \"gitee\" \"atlisp/atlisp-lib\" \"main\" nil)"
  (if (or (null sync:parse-manifest) (null sync:manifest)
          (null sync:diff) (null sync:source-url)
          (null sync:fetch) (null sync:mkdirs)
          (null sync:path-join) (null help:field))
      (require '(help:* net:* sync:*)))
  (if (or (not (eq (type target-root) 'STR)) (= target-root "")
          (null (sync:source-url provider repo branch "src/x.lsp")))
      nil
      (progn
        (setq remote (sync:parse-manifest remote-manifest)
              pre (if (and (eq (type prefix) 'STR)
                           (/= (vl-string-trim " \t" prefix) ""))
                      (vl-string-trim " \t" prefix)
                    "src"))
        (if (null remote)
            nil
            (progn
              (while (and (> (strlen pre) 0)
                          (member (substr pre (strlen pre) 1)
                                  '("/" "\\")))
                (setq pre (substr pre 1 (1- (strlen pre)))))
              (if (vl-string-search ".." pre)
                  nil
                  (if (null (sync:mkdirs target-root))
                      nil
                      (progn
                        (setq local (sync:manifest target-root)
                              diff (sync:diff local remote))
                        (if (null diff)
                            nil
                            (progn
                              (setq added (cdr (assoc "added" diff))
                                    updated (cdr (assoc "updated" diff))
                                    deleted (cdr (assoc "deleted" diff))
                                    todo (append
                                          (mapcar
                                           (function
                                            (lambda (p)
                                              (cons "added" p)))
                                           added)
                                          (mapcar
                                           (function
                                            (lambda (p)
                                              (cons "updated" p)))
                                           updated))
                                    failed nil
                                    out-added nil
                                    out-updated nil
                                    out-deleted nil)
                              (foreach item todo
                                (setq tag (car item)
                                      path (cdr item)
                                      url (sync:source-url
                                           provider repo branch
                                           (if (= pre "")
                                               path
                                             (strcat pre "/" path)))
                                      dest (sync:path-join
                                            target-root path))
                                (if (and url dest
                                         (sync:fetch url dest))
                                    (if (= tag "added")
                                        (setq out-added
                                              (cons path out-added))
                                      (setq out-updated
                                            (cons path out-updated)))
                                  (setq failed (cons path failed))))
                              (foreach path deleted
                                (setq dest (sync:path-join
                                            target-root path))
                                (if (null dest)
                                    (setq failed (cons path failed))
                                  (if (findfile dest)
                                      (progn
                                        (setq ok (vl-catch-all-apply
                                                  'vl-file-delete
                                                  (list dest)))
                                        (if (and
                                             (not
                                              (vl-catch-all-error-p ok))
                                             (not (findfile dest)))
                                            (setq out-deleted
                                                  (cons path out-deleted))
                                          (setq failed
                                                (cons path failed))))
                                    (setq out-deleted
                                          (cons path out-deleted)))))
                              (list (cons "added" (reverse out-added))
                                    (cons "updated"
                                          (reverse out-updated))
                                    (cons "deleted"
                                          (reverse out-deleted))
                                    (cons "failed"
                                          (reverse failed)))))))))))))
