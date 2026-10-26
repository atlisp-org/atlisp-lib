(defun library:--dwg-file (id)
  "本地缓存路径（按专业分目录，避免单个目录几万个文件）。"
  (@::path-os (strcat @::*prefix* "library/dw/"
		      (library:--safe-name (library:--disc-of id)) "/"
		      (library:--safe-name id) ".dwg")))
