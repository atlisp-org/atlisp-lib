(defun sync:diff (local-manifest remote-manifest / lm rm lentries rentries
                  lmap lpath lhash lkey rpath rhash rkey pair rkeys
                  added updated deleted)
  "比较本地清单与远端清单，计算需要新增、更新、删除的函数文件。"
  "alist（added/updated/deleted 路径列表）；清单非法返回 nil"
  "(sync:diff (sync:manifest \"local/src\") (sync:manifest \"remote/src\"))"
  (if (or (null sync:parse-manifest) (null help:field))
      (require '(help:* sync:*)))
  (setq lm (sync:parse-manifest local-manifest)
        rm (sync:parse-manifest remote-manifest))
  (if (or (null lm) (null rm))
      nil
      (progn
        (setq lentries (help:field lm "entries")
              rentries (help:field rm "entries")
              lmap nil
              rkeys nil)
        (foreach e lentries
          (setq lpath (help:field e "path")
                lhash (help:field e "hash")
                lkey (strcase lpath T))
          (if (null (assoc lkey lmap))
              (setq lmap (cons (list lkey lpath lhash) lmap))))
        (foreach e rentries
          (setq rpath (help:field e "path")
                rhash (help:field e "hash")
                rkey (strcase rpath T)
                pair (assoc rkey lmap))
          (setq rkeys (cons rkey rkeys))
          (cond
            ((null pair)
             (setq added (cons rpath added)))
            ((not (equal (caddr pair) rhash))
             (setq updated (cons rpath updated)))))
        (foreach pair lmap
          (if (not (member (car pair) rkeys))
              (setq deleted (cons (cadr pair) deleted))))
        (setq added (vl-sort
                     added
                     (function
                      (lambda (a b)
                        (< (strcase a T) (strcase b T)))))
              updated (vl-sort
                       updated
                       (function
                        (lambda (a b)
                          (< (strcase a T) (strcase b T)))))
              deleted (vl-sort
                       deleted
                       (function
                        (lambda (a b)
                          (< (strcase a T) (strcase b T))))))
        (list (cons "added" added)
              (cons "updated" updated)
              (cons "deleted" deleted)))))
