(defun library:--unit-scale (sym-units / a b)
  "符号单位与当前图纸单位不一致时需要的缩放系数；无法判定返回 1。"
  (setq a (library:--mm-per-unit (if sym-units sym-units 0)))
  (setq b (library:--mm-per-unit (getvar "INSUNITS")))
  (if (and a b (> b 0) (/= (float a) (float b)))
      (/ a b)
    1.0))
