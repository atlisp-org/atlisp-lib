(defun help:escape-html (str / s)
  "转义 HTML 特殊字符（& < > \" '）。"
  "转义后的字符串；输入非字符串返回空串"
  "(help:escape-html \"<a&b>\") => \"&lt;a&amp;b&gt;\""
  (if (null string:subst-all)
      (require 'string:*))
  (setq s (if (eq (type str) 'STR) str ""))
  (setq s (string:subst-all "&amp;" "&" s)
        s (string:subst-all "&lt;" "<" s)
        s (string:subst-all "&gt;" ">" s)
        s (string:subst-all "&quot;" "\"" s)
        s (string:subst-all "&#39;" "'" s))
  s)
