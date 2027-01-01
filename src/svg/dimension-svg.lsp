(defun svg:dimension->svg (ent ctx / obj tmp r arr objs o e sub res blkname)
  "复制并炸开 DIMENSION 临时副本，输出其几何图元后删除临时图元；若 CAD 不支持炸开标注则回退读取标注匿名块几何，不修改原标注。"
  "SVG 元素字符串列表，失败返回 nil"
  "(svg:dimension->svg (car (entsel)) ctx)"
  (setq obj (vl-catch-all-apply 'vlax-ename->vla-object (list ent))
        res nil)
  (if (or (null obj) (vl-catch-all-error-p obj))
      nil
      (progn
        (setq tmp (vl-catch-all-apply 'vla-copy (list obj)))
        (if (or (null tmp) (vl-catch-all-error-p tmp))
            nil
            (progn
              (setq r (vl-catch-all-apply 'vla-explode (list tmp)))
              (if (or (null r) (vl-catch-all-error-p r))
                  (progn
                    (vl-catch-all-apply 'vla-delete (list tmp))
                    (setq blkname (entity:getdxf ent 2))
                    (if (and blkname (tblsearch "block" blkname))
                        (progn
                          (foreach e (block:ent-list blkname)
                            (if (and e
                                     (/= "ATTDEF" (entity:getdxf e 0)))
                                (progn
                                  (setq sub (vl-catch-all-apply
                                              'svg:entity->svg
                                              (list e ctx)))
                                  (if (and sub
                                           (not (vl-catch-all-error-p sub)))
                                      (setq res (append res sub))))))
                          res)
                        nil))
                  (progn
                    (cond
                      ((listp r) (setq objs r))
                      ((= 'vla-object (type r)) (setq objs (list r)))
                      (t
                       (setq arr
                             (vl-catch-all-apply
                               'vlax-safearray->list
                               (list (vlax-variant-value r))))
                       (if (not (vl-catch-all-error-p arr))
                           (setq objs arr)
                           (setq objs nil))))
                    (foreach o objs
                      (setq e (vl-catch-all-apply
                                'vlax-vla-object->ename (list o)))
                      (if (and e (not (vl-catch-all-error-p e))
                               (= 'ename (type e)))
                          (progn
                            (setq sub (vl-catch-all-apply
                                        'svg:entity->svg (list e ctx)))
                            (if (and sub (not (vl-catch-all-error-p sub)))
                                (setq res (append res sub)))))
                      (vl-catch-all-apply 'vla-delete (list o)))
                    (if res res nil))))))))
