(defun library:insert (id pt scale rot anchor / info dwgfile blk dir ent anc
			  off size box c)
  "从图库插入符号，并自动修正插入点与单位比例。**五个参数都要给，缺省传 nil**
（AutoLISP 不支持省略参数，少传会报「参数太少」）。

参数：
  id      符号 id（相对路径去 .dwg，见 library:search）
  pt      插入点
  scale   缩放系数，1 = 原始大小（会再乘上单位换算系数；nil 按 1）
  rot     旋转角（弧度），nil 按 0
  anchor  对齐方式 nil=auto、\"base\"、\"center\"、\"bl\"（左下角）

返回：新建的块参照图元名；失败返回 nil
示例：(library:insert \"园林/平面植物/乔木/银杏\" (getpoint) 1 0 nil)
      (library:insert \"图框库/横栏图框/A2-594x420横栏\" '(0 0) 1 0 \"bl\")"
  (require 'block:*)
  (require 'entity:*)
  (require 'point:*)
  (if (not (boundp '*library:always-update*)) (setq *library:always-update* T))
  (setq id (if id id ""))
  (setq scale (if (and scale (> scale 0)) scale 1.0))
  (setq rot (if rot rot 0.0))
  (setq anc (strcase (if anchor anchor "AUTO")))
  (setq info (library:info id))
  (cond
   ((null info)
    (@::@log "WARN" (strcat "图库中没有这个符号: " id))
    nil)
   (t
    (setq dwgfile (library:--dwg-file id))
    (if (not (findfile dwgfile))
	(@::mkdir (@::path (vl-filename-directory dwgfile))))
    (if (or *library:always-update* (not (findfile dwgfile)))
	(library:--download id dwgfile))
    (cond
     ((not (findfile dwgfile))
      (@::@log "ERROR" (strcat "下载图库符号失败: " id))
      nil)
     (t
      (setq blk (vl-filename-base dwgfile)
	    dir (vl-filename-directory dwgfile))
      ;; auto：基点偏移超过符号尺寸才按几何中心对齐。图库里很多符号的基点是
      ;; 有意放在门铰点/图框角点上的，一律居中是错的。
      (if (= anc "AUTO")
	  (progn
	    (setq off (cdr (assoc "off" info)))
	    (setq size (cdr (assoc "size" info)))
	    (setq anc (if (and off size
			       (> (sqrt (+ (* (car off) (car off))
					   (* (cadr off) (cadr off))))
				  (max (abs (car size)) (abs (cadr size)) 1e-9)))
			  "CENTER" "BASE"))))
      (setq ent (block:insert blk dir pt rot
			      (* scale (library:--unit-scale
					(cdr (assoc "units" info))))))
      (cond
       ((null ent) nil)
       ((= anc "BASE") ent)
       (t
	;; 用插入后的真实包围盒对齐：不用索引里的偏移，旋转/缩放都不用算
	(setq box (entity:getbox ent 0))
	(if box
	    (progn
	      (setq c (if (= anc "BL") (car box) (point:mid (car box) (cadr box))))
	      (library:--shift ent (- (car pt) (car c)) (- (cadr pt) (cadr c))))
	  ent))))))))
