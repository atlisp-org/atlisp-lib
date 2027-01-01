(defun svg:export (ss path / ents box pmin pmax xmin ymin xmax ymax w h diag
                   ow oh lines body ctx ent res wr s skipped e dir)
  "将选择集导出为合法 SVG，兼容 ename 列表；入口保持 (svg:export ss path)。
支持 LINE/LWPOLYLINE/POLYLINE/CIRCLE/ARC/ELLIPSE/SPLINE/TEXT/MTEXT/ATTRIB/
INSERT(含嵌套块)/HATCH/DIMENSION，其他类型跳过并统计；成功返回输出路径，
失败返回 nil。"
  "输出文件路径字符串，失败返回 nil"
  "(svg:export (ssget) \"D:/tmp/output.svg\")"
  (vl-load-com)
  (if (null pickset:to-list) (require 'pickset:*))
  (if (null entity:getdxf) (require 'entity:*))
  (if (null curve:get-points) (require 'curve:*))
  (if (null color:rgb2css) (require 'color:*))
  (if (null text:remove-fmt) (require 'text:*))
  (if (null block:ent-list) (require 'block:*))
  (if (null string:from-list) (require 'string:*))
  (if (null m:dec2hex) (require 'm:*))
  (setq ents nil)
  (cond
    ((null ss) nil)
    ((= 'pickset (type ss))
     (if (> (sslength ss) 0)
         (progn
           (setq res (vl-catch-all-apply 'pickset:to-list (list ss)))
           (if (not (vl-catch-all-error-p res))
               (setq ents res)))
         (setq ents nil)))
    ((= 'ename (type ss))
     (setq ents (list ss)))
    ((= 'list (type ss))
     (foreach e ss
       (if (and e (= 'ename (type e)))
           (setq ents (cons e ents))))
     (setq ents (reverse ents))))
  (cond
    ((null ents)
     (princ "\nsvg:export: 选择集为空，未生成文件。")
     nil)
    ((not (and (= 'str (type path)) (> (strlen path) 0)
               (not (vl-file-directory-p path))))
     (princ "\nsvg:export: 输出路径无效，未生成文件。")
     nil)
    (t
     (progn
       (setq dir (vl-filename-directory path))
       (if (and dir (/= dir "")
                (not (vl-file-directory-p dir)))
           (progn
             (princ "\nsvg:export: 输出目录不存在，未生成文件。")
             nil)
           (progn
             (setq box (vl-catch-all-apply
                         'pickset:getbox (list ents 0)))
             (if (or (null box) (vl-catch-all-error-p box)
                     (/= 2 (length box)))
                 (progn
                   (princ "\nsvg:export: 无法计算选择集包围盒。")
                   nil)
                 (progn
                   (setq pmin (car box) pmax (cadr box)
                         xmin (car pmin) ymin (cadr pmin)
                         xmax (car pmax) ymax (cadr pmax))
                   (if (or (not (numberp xmin)) (not (numberp ymin))
                           (not (numberp xmax)) (not (numberp ymax)))
                       (progn
                         (princ "\nsvg:export: 包围盒坐标无效。")
                         nil)
                       (progn
                         (setq w (- xmax xmin) h (- ymax ymin))
                         (if (<= w 1e-9) (setq w 1.0))
                         (if (<= h 1e-9) (setq h 1.0))
                         (setq diag (sqrt (+ (* w w) (* h h))))
                         (if (>= w h)
                             (setq ow 1024.0 oh (/ (* 1024.0 h) w))
                             (setq oh 1024.0 ow (/ (* 1024.0 w) h)))
                         (setq lines
                               (list
                                 "<?xml version=\"1.0\" encoding=\"utf-8\" standalone=\"no\"?>"
                                 (strcat
                                   "<svg width=\"" (svg:num ow)
                                   "\" height=\"" (svg:num oh)
                                   "\" viewBox=\"0 0 " (svg:num w) " "
                                   (svg:num h)
                                   "\" version=\"1.1\""
                                   " xmlns=\"http://www.w3.org/2000/svg\""
                                   " xmlns:xlink=\"http://www.w3.org/1999/xlink\">")))
                         (setq ctx (list xmin ymax diag (svg:xf-identity) 0)
                               body nil skipped 0)
                         (foreach ent ents
                           (if (and ent (entget ent))
                               (progn
                                 (setq res (vl-catch-all-apply
                                             'svg:entity->svg
                                             (list ent ctx)))
                                 (if (or (null res)
                                         (vl-catch-all-error-p res))
                                     (setq skipped (1+ skipped))
                                     (foreach s res
                                       (setq body (cons s body)))))
                               (setq skipped (1+ skipped))))
                         (setq lines
                               (append lines (reverse body)
                                       (list "</svg>")))
                         (setq wr
                               (vl-catch-all-apply
                                 'svg:write-file
                                 (list path
                                       (strcat
                                         (string:from-list lines "\r\n")
                                         "\r\n"))))
                         (if (or (null wr) (vl-catch-all-error-p wr)
                                 (not wr))
                             (progn
                               (princ "\nsvg:export: 写入文件失败。")
                               nil)
                             (progn
                               (princ
                                 (strcat "\nsvg:export: 已导出 " path
                                         "，跳过 " (itoa skipped)
                                         " 个不支持或失败的图元。\n"))
                               path))))))))))))
