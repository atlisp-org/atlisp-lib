(defun library:index-file nil
  "图库索引在本地缓存中的路径（不保证已存在）。"
  "字符串 - 本地 library.tsv 的完整路径"
  "(library:index-file) => \"C:/Users/me/@lisp/library/library.tsv\""
  (@::path-os (strcat @::*prefix* "library/library.tsv")))
