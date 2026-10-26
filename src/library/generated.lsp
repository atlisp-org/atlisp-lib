(defun library:--generated (f / fp line gen)
  "读本地索引头部 `# generated=<unix>`。"
  (setq fp (open f "r" "utf8"))
  (if fp
      (progn
	(setq line (read-line fp))
	(close fp)
	(if (and line (= (substr line 1 12) "# generated="))
	    (atoi (substr line 14))
	  0))
    0))
