(defun library:load (/ f gen)
  "确保图库索引已就绪（必要时下载/更新），返回符号数量。

索引过期（默认 7 天）时自动更新；更新失败仍可使用旧索引。
示例：(library:load) => 24699"
  ;; 全局默认值放在函数里：lib 是「一文件一函数」，顶层 setq 会被
  ;; @dev::funlib-load-dev 的 read 当成第一个表单，导致上传/加载失败。
  (if (not (boundp '*library:rows*)) (setq *library:rows* nil))
  (if (not (boundp '*library:max-age*)) (setq *library:max-age* 604800))
  (if *library:rows*
      (length *library:rows*)
    (progn
      (setq f (library:index-file))
      (setq gen (if (findfile f) (library:--generated f) 0))
      (if (or (zerop gen)
	      (> (- (library:--now) gen) *library:max-age*))
	  (library:update))
      (library:--load-file (library:index-file)))))
