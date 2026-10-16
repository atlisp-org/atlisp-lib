(defun frame:match-all (w h scales tol-ratio tol-len / s l r rt eg hs ns k j m res)
  "返回所有几何一致的图框解读 (图幅名 加长标记 比例)，按标准图幅面积（大图、小比例）降序。
  同一矩形可有多种解读（例如 1:100 的 A1 与 1:200 的 A3 是同一个矩形），几何无法区分，
  调用方应结合图签属性 (frame:fields) 或图内比例文字定夺。可选位传 nil 用默认值。"
  "list - 解读表；不匹配返回 nil"
  "(frame:match-all 84000 59400 nil nil nil) => ((\"A1\" \"\" 100) (\"A3\" \"\" 200))"
  (require 'frame:*)
  (setq scales (if scales scales (frame:scales))
        tol-ratio (if tol-ratio tol-ratio 0.002)
        tol-len (if tol-len tol-len 0.001)
        s (min w h)
        l (max w h))
  (if (> s 0)
    (progn
      (setq r (/ l (float s))
            rt (frame:ratios)
            eg (frame:elongations)
            hs (frame:heights)
            ns (frame:names)
            k 0
            res nil)
      (while (< k (length rt))
        (if (equal r (nth k rt) tol-ratio)
          (progn
            (setq j 0)
            (while (< j (length scales))
              (setq m 0)
              (while (< m (length hs))
                (if (equal s (* (nth m hs) (nth j scales)) (* tol-len s))
                  (setq res (append res
                                    (list (list (nth m ns)
                                                (nth k eg)
                                                (nth j scales)
                                                (* (nth m hs) (nth m hs)
                                                   (nth k rt)))))))
                (setq m (1+ m)))
              (setq j (1+ j)))))
        (setq k (1+ k)))
      (setq res (vl-sort res '(lambda (a b) (> (cadddr a) (cadddr b)))))
      (if res
        (mapcar '(lambda (x) (list (car x) (cadr x) (caddr x))) res)
        nil))))
