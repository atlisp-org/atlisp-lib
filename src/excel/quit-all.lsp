(defun excel:quit-all (saveyn / exlobj n)
  "退出所有打开的excel文件\n参数:SaveYN:是否保存"
  "t or nil"
  "(excel:quit-all nil)"
  (setq n 0)
  (while (and (< n 100)
              (setq exlobj (vlax-get-object "Excel.Application")))
    (excel:quit exlobj saveyn)
    (setq n (1+ n)))
  (= n 0))
