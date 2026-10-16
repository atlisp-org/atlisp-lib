;; 注意：不要依赖符号 T 的同一性（如 (= T T)、(eq T T) 之类）。某些 CAD/插件会话会把全局
;; 符号 T 重新绑定为非 nil 值（实测被改成字符串），但把 T 当“真值”使用仍然安全。
(defun frame:readme nil "图框识别相关函数。使用 (require 'frame:*)"
  (princ "图框识别相关函数。使用 (require 'frame:*)")
  (princ))
