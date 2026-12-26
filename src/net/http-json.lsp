(defun net:http-json (method uri body / resp res)
  "发送 HTTP 请求并解析 JSON 响应，失败返回 nil。"
  "列表或 nil"
  "(net:http-json \"GET\" \"https://atlisp.cn/api/health\" nil)"
  (if (null json:decode) (require 'json:*))
  (setq resp (net:http-request method uri body "application/json" nil 30))
  (if resp
      (progn
        (setq res (vl-catch-all-apply 'json:decode (list resp)))
        (if (vl-catch-all-error-p res) nil res))
    nil))
