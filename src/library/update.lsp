(defun library:update nil
  "从 atlisp.cn 重新下载图库索引（library.tsv.base64）到本地缓存。

返回值：本地索引路径；下载失败返回 nil。
示例：(library:update)"
  (setq *library:rows* nil)
  (@::mkdir (@::path (strcat @::*prefix* "library/")))
  (@::@log "INFO" "更新图库索引…")
  (@::down-by-base64
   (strcat (@::uri) "/dw/library/index/library.tsv")
   (library:index-file)
   nil))
