(defun library:--load-file (f / fp line rows gen)
  "读本地索引到内存。行首 `#` 为注释，其中 generated= 是生成时间。"
  (setq fp (open f "r" "utf8"))
  (if (not fp)
      (progn (@::@log "WARN" (strcat "图库索引打不开: " f)) nil)
    (progn
      (while (setq line (read-line fp))
	(cond
	 ((= (substr line 1 12) "# generated=")
	  (setq gen (atoi (substr line 13))))
	 ((and (> (strlen line) 4) (/= (substr line 1 1) "#"))
	  (setq rows (cons (cons (strcase line T) line) rows)))))
      (close fp)
      (setq *library:rows* (reverse rows)
	    *library:generated* gen)
      (@::@log "INFO" (strcat "图库索引已载入 " (itoa (length *library:rows*)) " 个符号"))
      (length *library:rows*))))
