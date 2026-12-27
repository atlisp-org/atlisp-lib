(defun json:encode-number (n / s)
  "将数值编码为 JSON 数字字符串（整数无小数点，小数去掉尾随零与孤立小数点）。"
  "字符串"
  "(json:encode-number 1.5) => \"1.5\""
  (if (= n (fix n))
      (itoa (fix n))
    (progn
      (setq s (rtos n 2 8))
      (while (and (> (strlen s) 0)
                  (= (substr s (strlen s) 1) "0"))
        (setq s (substr s 1 (1- (strlen s)))))
      (if (and (> (strlen s) 0)
               (= (substr s (strlen s) 1) "."))
          (setq s (substr s 1 (1- (strlen s)))))
      s)))
