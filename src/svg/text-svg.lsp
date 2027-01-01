(defun svg:text->svg (ent ctx / typ str pt p10 p11 j72 j73 h ang lines fs color
                      xf sf xf-ang deg attrs inner i line anchor res dir
                      render-list)
  "将 TEXT/ATTRIB/MTEXT 转为 SVG text/tspan 元素，自动转义并支持多行。"
  "SVG 元素字符串列表，失败返回 nil"
  "(svg:text->svg (car (entsel)) ctx)"
  (setq typ (entity:getdxf ent 0)
        xf (nth 3 ctx)
        sf (svg:xf-scale xf)
        xf-ang (svg:xf-angle xf)
        color (svg:color ent)
        anchor "start")
  (cond
    ((member typ (list "TEXT" "ATTRIB"))
     (setq str (entity:getdxf ent 1))
     (if (not (= 'str (type str))) (setq str ""))
     (setq p10 (entity:getdxf ent 10)
           p11 (entity:getdxf ent 11)
           j72 (entity:getdxf ent 72)
           j73 (entity:getdxf ent 73)
           h (entity:getdxf ent 40)
           ang (entity:getdxf ent 50))
     (if (not (numberp h)) (setq h 1.0))
     (if (not (numberp ang)) (setq ang 0.0))
     (if (and (or (and (numberp j72) (/= j72 0))
                  (and (numberp j73) (/= j73 0)))
              p11)
         (setq pt p11)
         (setq pt p10))
     (cond
       ((member j72 (list 1 4)) (setq anchor "middle"))
       ((equal j72 2) (setq anchor "end")))
     (setq lines (svg:split-lines str)))
    ((= typ "MTEXT")
     (setq str (svg:mt-text ent))
     (setq str (svg:replace-all "\\P" (chr 10) str))
     (setq str (svg:replace-all "\\~" " " str))
     (setq res (vl-catch-all-apply 'text:remove-fmt (list str)))
     (if (and res (not (vl-catch-all-error-p res)) (= 'str (type res)))
         (setq str res))
     (setq p10 (entity:getdxf ent 10)
           h (entity:getdxf ent 40)
           ang (entity:getdxf ent 50))
     (if (not (numberp h)) (setq h 1.0))
     (if (not (numberp ang))
         (progn
           (setq dir (entity:getdxf ent 11))
           (if (and dir (or (/= 0.0 (car dir)) (/= 0.0 (cadr dir))))
               (setq ang (atan (cadr dir) (car dir)))
               (setq ang 0.0))))
     (setq j72 (entity:getdxf ent 71))
     (cond
       ((member j72 (list 2 5 8)) (setq anchor "middle"))
       ((member j72 (list 3 6 9)) (setq anchor "end")))
     (setq pt p10
           lines (svg:split-lines str)))
    (t (setq pt nil)))
  (if (null pt)
      nil
      (progn
        (setq pt (svg:xy pt ctx)
              fs (* h sf)
              deg (* 180.0 (/ (+ ang xf-ang) pi)))
        (setq attrs
              (strcat "<text x=\"" (svg:num (car pt))
                      "\" y=\"" (svg:num (cadr pt))
                      "\" font-size=\"" (svg:num fs)
                      "\" fill=\"" color "\""
                      " text-anchor=\"" anchor "\""
                      (if (> (abs deg) 1e-6)
                          (strcat " transform=\"rotate(" (svg:num (- deg))
                                  " " (svg:num (car pt))
                                  " " (svg:num (cadr pt)) ")\"")
                          "")))
        (if (cdr lines)
            (progn
              (setq inner "" i 0)
              (foreach line lines
                (setq inner
                      (strcat inner
                              "<tspan x=\"" (svg:num (car pt)) "\""
                              (if (= i 0)
                                  ""
                                  (strcat " dy=\"" (svg:num (* fs 1.2)) "\""))
                              ">" (svg:escape line) "</tspan>"))
                (setq i (1+ i)))
              (setq render-list (list (strcat attrs ">" inner "</text>"))))
            (setq render-list
                  (list (strcat attrs ">"
                                (svg:escape
                                  (if lines (car lines) ""))
                                "</text>"))))
        render-list)))
