(defun library:--download (id dwgfile / tmp ok)
  "下载符号 dwg（base64 通道）。先下到临时文件，成功才替换旧缓存。"
  (setq tmp (strcat dwgfile ".part"))
  (if (findfile tmp) (vl-file-delete tmp))
  (setq ok (@::down-by-base64
	    (strcat (@::uri) "/dw/library/" id ".dwg")
	    tmp nil))
  (cond
   ((and ok (findfile tmp))
    (if (findfile dwgfile) (vl-file-delete dwgfile))
    (vl-file-rename tmp dwgfile)
    dwgfile)
   (t
    (if (findfile tmp) (vl-file-delete tmp))
    (if (findfile dwgfile) dwgfile nil))))
