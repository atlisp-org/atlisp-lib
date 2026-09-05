(defun astronomy:declination-by-day (day-of-year / beta)
  "通过日期计算赤纬角。"
  (setq beta (/ (* 2 pi (1- day-of-year)) 365.0))
  (+ 0.006918
     (* -0.399912 (cos beta))
     (* 0.0070257 (sin beta))
     (* -0.006758 (cos (* 2 beta)))
     (* 0.000907 (sin (* 2 beta)))
     (* -0.002697 (cos (* 3 beta)))
     (* 0.00148 (sin (* 3 beta)))))