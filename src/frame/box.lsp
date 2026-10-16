(defun frame:box (w h scales tol-ratio tol-len / m s l)
  "返回图幅描述 alist（name/elongation/scale/ratio），供上层组装。可选参数传 nil 用默认值。"
  "list - alist；不匹配返回 nil"
  "(frame:box 84100 59400 nil nil nil) =>"
  "  ((\"name\" . \"A1\") (\"elongation\" . \"\") (\"scale\" . 100) (\"ratio\" . 1.4158))"
  (require 'frame:*)
  (if (setq m (frame:match w h scales tol-ratio tol-len))
    (progn
      (setq s (min w h)
            l (max w h))
      (list (cons "name" (car m))
            (cons "elongation" (cadr m))
            (cons "scale" (caddr m))
            (cons "ratio" (atof (rtos (/ l (float s)) 2 4)))))
    nil))
