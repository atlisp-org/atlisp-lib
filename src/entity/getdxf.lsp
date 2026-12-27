(defun entity:getdxf (ent i / dxf res vals)
  "获取图元的组码值。\n参数:\nent:图元名或vla对象名\ni:组码或组码表"
  "组码值或列表"
  "(entity:getdxf (car (entsel)) 10)"
  (if (p:vlap ent)
      (setq ent (vlax-vla-object->ename ent)))
  (setq dxf (entget ent '("*")))
  (if (listp i)
      (mapcar
       (function
         (lambda (code / found)
           (setq found
                 (mapcar 'cdr
                         (vl-remove-if-not
                          (function
                            (lambda (x) (= (car x) code)))
                          dxf)))
           (if (= 1 (length found)) (car found) found)))
       i)
    (progn
      (setq vals
            (mapcar 'cdr
                    (vl-remove-if-not
                     (function
                       (lambda (x) (= (car x) i)))
                     dxf)))
      (if (= 1 (length vals)) (car vals) vals))))
