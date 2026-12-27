(defun sync:apply-diff (target-root source-root diff / added updated deleted
                         failed out-added out-updated out-deleted todo item
                         tag path src dst parent tmp ok)
  "按 diff 把 source-root 中的新增/更新文件复制到 target-root，并删除多余文件。"
  "alist（added/updated/deleted/failed 路径列表）；参数非法返回 nil"
  "(sync:apply-diff \"local/src\" \"upstream/src\" (sync:diff local remote))"
  (if (or (null sync:path-join) (null sync:mkdirs) (null help:field))
      (require '(help:* sync:*)))
  (if (or (not (eq (type target-root) 'STR)) (= target-root "")
          (not (eq (type source-root) 'STR)) (= source-root "")
          (not (listp diff))
          (null (assoc "added" diff))
          (null (assoc "updated" diff))
          (null (assoc "deleted" diff)))
      nil
      (progn
        (setq added (cdr (assoc "added" diff))
              updated (cdr (assoc "updated" diff))
              deleted (cdr (assoc "deleted" diff)))
        (if (or (null (sync:mkdirs target-root))
                (and (not (vl-file-directory-p source-root))
                     (or added updated)))
            nil
            (progn
              (setq todo (append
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
                      src (sync:path-join source-root path)
                      dst (sync:path-join target-root path))
                (if (and src dst (findfile src))
                    (progn
                      (setq parent (vl-filename-directory dst))
                      (if (or (null parent) (= parent "")
                              (sync:mkdirs parent))
                          (progn
                            (setq tmp (strcat dst ".part"))
                            (if (findfile tmp) (vl-file-delete tmp))
                            (setq ok (vl-catch-all-apply
                                      'vl-file-copy (list src tmp)))
                            (if (and (not (vl-catch-all-error-p ok))
                                     ok
                                     (findfile tmp))
                                (progn
                                  (if (findfile dst)
                                      (vl-file-delete dst))
                                  (setq ok (vl-catch-all-apply
                                            'vl-file-rename
                                            (list tmp dst)))
                                  (if (and (not (vl-catch-all-error-p ok))
                                           (findfile dst))
                                      (if (= tag "added")
                                          (setq out-added
                                                (cons path out-added))
                                        (setq out-updated
                                              (cons path out-updated)))
                                    (progn
                                      (if (findfile tmp)
                                          (vl-file-delete tmp))
                                      (setq failed
                                            (cons path failed)))))
                              (progn
                                (if (findfile tmp)
                                    (vl-file-delete tmp))
                                (setq failed (cons path failed)))))
                        (setq failed (cons path failed))))
                  (setq failed (cons path failed))))
              (foreach path deleted
                (setq dst (sync:path-join target-root path))
                (if (null dst)
                    (setq failed (cons path failed))
                  (if (findfile dst)
                      (progn
                        (setq ok (vl-catch-all-apply
                                  'vl-file-delete (list dst)))
                        (if (and (not (vl-catch-all-error-p ok))
                                 (not (findfile dst)))
                            (setq out-deleted
                                  (cons path out-deleted))
                          (setq failed (cons path failed))))
                    (setq out-deleted (cons path out-deleted)))))
              (list (cons "added" (reverse out-added))
                    (cons "updated" (reverse out-updated))
                    (cons "deleted" (reverse out-deleted))
                    (cons "failed" (reverse failed))))))))
