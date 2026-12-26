(defun layer:delete (layers / each)
  "删除图层。参数支持名称，图元，vla-object以及它们的列表。删除前需清空图层中的图元。"
  "t or nil"
  (if (not (listp layers))
      (setq layers (list layers)))
  (setq layers
        (mapcar '(lambda (x / e)
                   (cond
                     ((p:stringp x)
                      (if (setq e (tblobjname "layer" x)) (e2o e)))
                     ((p:enamep x) (e2o x))
                     ((p:vlap x) x)))
                layers))
  (setq layers (vl-remove nil layers))
  (if (and layers
           (apply 'and
                  (mapcar '(lambda (each / nm ss)
                             (setq nm (vla-get-name each)
                                   ss (ssget "x" (list (cons 8 nm))))
                             (null ss))
                          layers)))
      (apply 'and (mapcar 'vla-delete layers))))
