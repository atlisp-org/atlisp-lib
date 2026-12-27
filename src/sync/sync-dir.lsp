(defun sync:sync-dir (source-root target-root / source local remote diff res
                      unchanged)
  "离线增量同步：把上游函数目录（如 gitee/github 检出）同步到本地/服务器目录。"
  "alist（source/target/added/updated/deleted/failed/unchanged）；参数非法返回 nil"
  "(sync:sync-dir \"upstream/lib/src\" \"server/lib/src\")"
  (if (or (null sync:manifest) (null sync:diff)
          (null sync:apply-diff) (null sync:mkdirs)
          (null help:field))
      (require '(help:* sync:*)))
  (if (or (not (eq (type source-root) 'STR)) (= source-root "")
          (not (eq (type target-root) 'STR)) (= target-root "")
          (not (vl-file-directory-p source-root)))
      nil
      (progn
        (setq source (sync:manifest source-root))
        (if (null source)
            nil
            (if (null (sync:mkdirs target-root))
                nil
                (progn
                  (setq local (sync:manifest target-root))
                  (if (null local)
                      nil
                      (progn
                        (setq remote source
                              diff (sync:diff local remote))
                        (if (null diff)
                            nil
                            (progn
                              (setq res (sync:apply-diff
                                         target-root source-root diff))
                              (if (null res)
                                  nil
                                  (progn
                                    (setq unchanged
                                          (- (help:field remote "count")
                                             (+ (length
                                                 (help:field res "added"))
                                                (length
                                                 (help:field res "updated")))))
                                    (list
                                     (cons "source" source-root)
                                     (cons "target" target-root)
                                     (cons "added"
                                           (help:field res "added"))
                                     (cons "updated"
                                           (help:field res "updated"))
                                     (cons "deleted"
                                           (help:field res "deleted"))
                                     (cons "failed"
                                           (help:field res "failed"))
                                     (cons "unchanged"
                                           (if (< unchanged 0)
                                               0
                                             unchanged)))))))))))))))
