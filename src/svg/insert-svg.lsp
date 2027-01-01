(defun svg:insert->svg (ent ctx / blkname ins sx sy ang base child child-xf
                        child-ctx ents e sub res atts att depth)
  "递归展开 INSERT 块参照（含嵌套块与属性文字），按插入点/比例/旋转输出。"
  "SVG 元素字符串列表，失败返回 nil"
  "(svg:insert->svg (car (entsel)) ctx)"
  (setq depth (nth 4 ctx))
  (if (>= depth 16)
      nil
      (progn
        (setq blkname (entity:getdxf ent 2)
              ins (entity:getdxf ent 10))
        (if (or (null blkname) (null ins)
                (not (tblsearch "block" blkname)))
            nil
            (progn
              (setq sx (entity:getdxf ent 41)
                    sy (entity:getdxf ent 42)
                    ang (entity:getdxf ent 50))
              (if (not (numberp sx)) (setq sx 1.0))
              (if (not (numberp sy)) (setq sy 1.0))
              (if (not (numberp ang)) (setq ang 0.0))
              (setq base (entity:getdxf (tblobjname "block" blkname) 10))
              (if (null base) (setq base (list 0.0 0.0 0.0)))
              (setq child (svg:xf-child ins sx sy ang base)
                    child-xf (svg:xf-compose (nth 3 ctx) child)
                    child-ctx (list (nth 0 ctx) (nth 1 ctx) (nth 2 ctx)
                                    child-xf (1+ depth))
                    ents (block:ent-list blkname)
                    res nil)
              (foreach e ents
                (if (and e (/= "ATTDEF" (entity:getdxf e 0)))
                    (progn
                      (setq sub (vl-catch-all-apply 'svg:entity->svg
                                                    (list e child-ctx)))
                      (if (and sub (not (vl-catch-all-error-p sub)))
                          (setq res (append res sub))))))
              (setq atts (block:get-attrib-ents ent))
              (foreach att atts
                (setq sub (vl-catch-all-apply 'svg:entity->svg
                                              (list att ctx)))
                (if (and sub (not (vl-catch-all-error-p sub)))
                    (setq res (append res sub))))
              (if res res nil))))))
