(defun svg:num (x / s)
  "将数值格式化为 SVG 坐标字符串，最多保留 4 位小数并去除尾部 0。"
  "格式化后的数字字符串"
  "(svg:num 12.3400) => \"12.34\""
  (if (not (numberp x))
      (setq x 0.0))
  (if (< (abs x) 1e-9)
      (setq x 0.0))
  (setq s (vl-string-translate "," "." (rtos x 2 4)))
  (if (vl-string-search "." s)
      (progn
        (setq s (vl-string-right-trim "0" s))
        (if (= "." (substr s (strlen s)))
            (setq s (substr s 1 (1- (strlen s)))))))
  (if (= s "-0")
      (setq s "0"))
  s)
