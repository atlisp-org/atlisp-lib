(defun svg:escape (str / s)
  "对文本进行 XML 转义，处理 & < > \" ' 五个字符。"
  "转义后的字符串"
  "(svg:escape \"立管&DN50\") => \"立管&amp;DN50\""
  (setq s (if (= 'str (type str)) str ""))
  (setq s (svg:replace-all "&" "&amp;" s))
  (setq s (svg:replace-all "<" "&lt;" s))
  (setq s (svg:replace-all ">" "&gt;" s))
  (setq s (svg:replace-all "\"" "&quot;" s))
  (svg:replace-all "'" "&apos;" s))
