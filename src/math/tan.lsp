(defun math:tan (x)
  "正切函数（AutoLISP 无全局 tan）。"
  "实数"
  "(math:tan 0.7853982) => 1.0"
  (/ (sin x) (cos x)))
