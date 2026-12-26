(defun net:http-winhttp (method uri body content-type headers timeout / req result status)
  "用 WinHTTP COM 发送 HTTP 请求，成功返回响应文本，失败返回 nil。"
  "字符串或 nil"
  "(net:http-winhttp \"GET\" \"https://atlisp.cn\" nil nil nil 30)"
  (setq req (vl-catch-all-apply 'vlax-create-object
                                (list "WinHttp.WinHttpRequest.5.1")))
  (if (or (null req) (vl-catch-all-error-p req))
      nil
    (progn
      (setq result
            (vl-catch-all-apply
             (function
              (lambda ()
                (vlax-invoke req 'Open method uri :vlax-false)
                (if (and timeout (numberp timeout) (> timeout 0))
                    (vlax-invoke req 'SetTimeouts
                                 (* timeout 1000) (* timeout 1000)
                                 (* timeout 1000) (* timeout 1000)))
                (if content-type
                    (vlax-invoke req 'SetRequestHeader "Content-Type" content-type))
                (foreach h headers
                  (vlax-invoke req 'SetRequestHeader (car h) (cdr h)))
                (if (member method '("POST" "PUT" "PATCH"))
                    (vlax-invoke req 'Send (if body body ""))
                  (vlax-invoke req 'Send))
                (vlax-invoke req 'WaitForResponse
                             (if (and timeout (numberp timeout) (> timeout 0))
                                 timeout 30))
                (list (vlax-get-property req 'Status)
                      (vlax-get-property req 'ResponseText))))))
      (vl-catch-all-apply 'vlax-release-object (list req))
      (if (or (null result) (vl-catch-all-error-p result))
          nil
        (progn
          (setq status (car result))
          (if (and (numberp status) (<= 200 status) (< status 300))
              (cadr result)
            nil))))))

(defun net:read-file (path / fp line res)
  "读取文本文件全部内容（保留换行），失败返回 nil。"
  "字符串或 nil"
  "(net:read-file \"C:/temp/a.txt\")"
  (if (and path (findfile path))
      (progn
        (setq fp (open path "r"))
        (if fp
            (progn
              (while (setq line (read-line fp))
                (setq res (if res (strcat res "\n" line) line)))
              (close fp)
              (if res res ""))
          nil))
    nil))

(defun net:shell-quote (str)
  "用双引号包裹 shell 参数（供 curl 回退使用）。"
  "字符串"
  "(net:shell-quote \"a b\") => \"\\\"a b\\\"\""
  (setq str (if (stringp str) str ""))
  (strcat "\"" str "\""))

(defun net:http-curl (method uri body content-type headers timeout / tmp out bodyfile
                                                              cmd resp fp n wait-sec)
  "用 curl 发送 HTTP 请求（WinHTTP 不可用时的回退），成功返回响应文本。"
  "字符串或 nil"
  "(net:http-curl \"GET\" \"https://atlisp.cn\" nil nil nil 30)"
  (setq tmp (vl-filename-mktemp "atlisp-http" "" ".tmp"))
  (if (or (null tmp) (not (stringp tmp)))
      (setq tmp (strcat (vl-filename-directory (getvar "TEMPPREFIX"))
                        "atlisp-http.tmp")))
  (setq out (strcat tmp ".out")
        bodyfile (strcat tmp ".body")
        wait-sec (if (and timeout (numberp timeout) (> timeout 0))
                     timeout
                   30))
  (setq cmd (strcat "curl -sS -f --max-time " (itoa wait-sec)
                    " -X " method))
  (if content-type
      (setq cmd (strcat cmd " -H "
                        (net:shell-quote (strcat "Content-Type: " content-type)))))
  (foreach h headers
    (setq cmd (strcat cmd " -H "
                      (net:shell-quote (strcat (car h) ": " (cdr h))))))
  (if (and body (member method '("POST" "PUT" "PATCH")))
      (progn
        (if (setq fp (open bodyfile "w"))
            (progn (write-line body fp) (close fp)))
        (setq cmd (strcat cmd " --data-binary @"
                          (net:shell-quote bodyfile)))))
  (setq cmd (strcat cmd " -o " (net:shell-quote out)
                    " " (net:shell-quote uri)))
  (if (getenv "WINDIR")
      (progn
        (startapp "cmd.exe" (strcat "/c " cmd " > NUL 2>&1"))
        (setq n 0)
        (while (and (not (findfile out)) (< n (* (1+ wait-sec) 5)))
          (setq n (1+ n))
          (sleep 0.2)))
    (progn
      (setvar "cmdecho" 0)
      (vl-catch-all-apply 'command
                          (list "shell" (strcat cmd " > /dev/null 2>&1")))
      (setvar "cmdecho" 1)))
  (setq resp (if (findfile out) (net:read-file out) nil))
  (foreach f (list out bodyfile)
    (if (and f (findfile f)) (vl-file-delete f)))
  (if (findfile tmp) (vl-file-delete tmp))
  resp)

(defun net:http-request (method uri body content-type headers timeout / resp)
  "发送 HTTP 请求，成功（2xx）返回响应文本，失败返回 nil。"
  "字符串或 nil"
  "(net:http-request \"GET\" \"https://atlisp.cn\" nil nil nil 30)"
  (setq method (strcase (if (stringp method) method "GET")))
  (if (or (null uri)
          (not (stringp uri))
          (not (wcmatch (strcase uri) "HTTP://*,HTTPS://*"))
          (vl-string-search "\"" uri)
          (vl-string-search "`" uri)
          (vl-string-search "$" uri)
          (vl-string-search " " uri))
      nil
    (progn
      (setq resp (net:http-winhttp method uri body content-type headers timeout))
      (if (null resp)
          (setq resp (net:http-curl method uri body content-type headers timeout)))
      resp)))
