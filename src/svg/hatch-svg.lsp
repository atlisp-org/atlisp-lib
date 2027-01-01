(defun svg:hatch-paths (ent tol / dxf rest np k flag closed nv i verts cur
                        bulge p q pts loops ne e fail etype cen r a1 a2 ccw
                        maj ratio)
  "从 HATCH 组码解析边界路径，返回点表列表（不支持的边界返回 nil）。"
  "点表列表或 nil"
  "(svg:hatch-paths (car (entsel)) 0.5)"
  (setq dxf (entget ent)
        rest (member (assoc 91 dxf) dxf)
        loops nil fail nil)
  (if rest
      (progn
        (setq np (cdar rest) rest (cdr rest) k 0)
        (while (and rest (< k np) (not fail))
          (while (and rest (/= 92 (caar rest)))
            (setq rest (cdr rest)))
          (if (null rest)
              (setq k np)
              (progn
                (setq flag (cdar rest) rest (cdr rest) pts nil closed nil)
                (if (/= 0 (logand 2 flag))
                    (progn
                      (while (and rest (/= 93 (caar rest)))
                        (if (= 73 (caar rest))
                            (setq closed (cdar rest)))
                        (setq rest (cdr rest)))
                      (if rest
                          (setq nv (cdar rest) rest (cdr rest))
                          (setq fail t))
                      (setq i 0 verts nil)
                      (while (and rest (< i nv) (not fail))
                        (while (and rest
                                    (/= 10 (caar rest))
                                    (/= 97 (caar rest)))
                          (setq rest (cdr rest)))
                        (if (and rest (= 10 (caar rest)))
                            (progn
                              (setq cur (cdar rest) bulge 0.0 rest (cdr rest))
                              (while (and rest
                                          (not (member (caar rest)
                                                       (list 10 97 92))))
                                (if (= 42 (caar rest))
                                    (setq bulge (float (cdar rest))))
                                (setq rest (cdr rest)))
                              (setq verts (cons (list cur bulge) verts)
                                    i (1+ i)))
                            (setq fail t)))
                      (if (and rest (= 97 (caar rest)))
                          (setq rest (cdr rest)))
                      (if (not fail)
                          (progn
                            (setq verts (reverse verts))
                            (if (>= (length verts) 2)
                                (setq pts (svg:verts-points
                                            verts (= closed 1) tol)))
                            (if (and pts (>= (length pts) 2))
                                (setq loops (cons pts loops))))))
                    (progn
                      (if (and rest (= 93 (caar rest)))
                          (setq ne (cdar rest) rest (cdr rest))
                          (setq fail t))
                      (setq e 0)
                      (while (and rest (< e ne) (not fail))
                        (if (/= 72 (caar rest))
                            (setq fail t)
                            (progn
                              (setq etype (cdar rest) rest (cdr rest))
                              (cond
                                ((= etype 1)
                                 (if (and rest (= 10 (caar rest)))
                                     (setq p (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 11 (caar rest)))
                                     (setq q (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (not fail)
                                     (if pts
                                         (setq pts (append pts (list q)))
                                         (setq pts (list p q)))))
                                ((= etype 2)
                                 (if (and rest (= 10 (caar rest)))
                                     (setq cen (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 40 (caar rest)))
                                     (setq r (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 50 (caar rest)))
                                     (setq a1 (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 51 (caar rest)))
                                     (setq a2 (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 73 (caar rest)))
                                     (setq ccw (= 1 (cdar rest))
                                           rest (cdr rest))
                                     (setq fail t))
                                 (if (not fail)
                                     (progn
                                       (setq q (svg:arc-points
                                                 cen r a1 a2 ccw tol))
                                       (if pts
                                           (setq pts (append pts (cdr q)))
                                           (setq pts q)))))
                                ((= etype 3)
                                 (if (and rest (= 10 (caar rest)))
                                     (setq cen (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 11 (caar rest)))
                                     (setq maj (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 40 (caar rest)))
                                     (setq ratio (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 50 (caar rest)))
                                     (setq a1 (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 51 (caar rest)))
                                     (setq a2 (cdar rest) rest (cdr rest))
                                     (setq fail t))
                                 (if (and rest (= 73 (caar rest)))
                                     (setq ccw (= 1 (cdar rest))
                                           rest (cdr rest))
                                     (setq fail t))
                                 (if (not fail)
                                     (progn
                                       (setq q (svg:ellipse-points
                                                 cen maj ratio a1 a2 ccw tol))
                                       (if pts
                                           (setq pts (append pts (cdr q)))
                                           (setq pts q)))))
                                (t (setq fail t)))
                              (setq e (1+ e)))))
                      (if (and rest (= 97 (caar rest)))
                          (setq rest (cdr rest)))
                      (if (and (not fail) pts (>= (length pts) 2))
                          (setq loops (cons pts loops)))))
                (setq k (1+ k)))))))
  (if fail nil (reverse loops)))

(defun svg:hatch->svg (ent ctx / loops d color solid part tol)
  "将 HATCH 转为 SVG path 元素，实体填充用 fill，图案填充输出边界轮廓。"
  "SVG 元素字符串列表，失败返回 nil"
  "(svg:hatch->svg (car (entsel)) ctx)"
  (setq tol (max (/ (nth 2 ctx) 200.0) 1e-6))
  (setq loops (vl-catch-all-apply 'svg:hatch-paths (list ent tol)))
  (if (or (null loops) (vl-catch-all-error-p loops))
      nil
      (progn
        (setq d "" color (svg:color ent) solid (entity:getdxf ent 70))
        (if (listp solid) (setq solid (car solid)))
        (setq solid (= 1 solid))
        (foreach part loops
          (if (> (strlen d) 0)
              (setq d (strcat d " ")))
          (setq d (strcat d (svg:path-d part ctx T))))
        (cond
          ((= d "") nil)
          (solid
           (list (strcat "<path d=\"" d "\" fill=\"" color
                         "\" stroke=\"none\" fill-rule=\"evenodd\" />")))
          (t
           (list (strcat "<path d=\"" d "\" fill=\"none\" stroke=\""
                         color "\" stroke-width=\""
                         (svg:num (svg:line-width ent))
                         "\" fill-rule=\"evenodd\" />")))))))
