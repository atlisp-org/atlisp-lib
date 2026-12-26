(defun json:hex4 (n / hex s i d)
  "把 0-65535 的整数格式化为 4 位大写十六进制。"
  "字符串"
  "(json:hex4 20013) => \"4E2D\""
  (setq hex "0123456789ABCDEF"
        s ""
        i 3)
  (while (>= i 0)
    (setq d (logand (lsh n (- (* 4 i))) 15))
    (setq s (strcat s (substr hex (1+ d) 1)))
    (setq i (1- i)))
  s)

(defun json:unicode-escape (cp / hi lo)
  "把 Unicode 码点转为 JSON 的 \\uXXXX 转义（超出 BMP 用 UTF-16 代理对）。"
  "字符串"
  "(json:unicode-escape 20013) => \"\\u4E2D\""
  (cond
    ((< cp 65536) (strcat "\\u" (json:hex4 cp)))
    (t
     (setq cp (- cp 65536)
           hi (+ 55296 (lsh cp -10))
           lo (+ 56320 (logand cp 1023)))
     (strcat "\\u" (json:hex4 hi) "\\u" (json:hex4 lo)))))

(defun json:escape (str / res i cp)
  "转义 JSON 字符串中的特殊字符（不含外层引号），非 ASCII 输出 \\uXXXX。"
  "字符串"
  "(json:escape \"a\\\"b\") => \"a\\\\\\\"b\""
  (setq str (if (stringp str) str "")
        res nil
        i 1)
  (while (<= i (strlen str))
    (setq cp (ascii (substr str i 1)))
    (setq res
          (cons
           (cond
             ((= cp 34) "\\\"")
             ((= cp 92) "\\\\")
             ((= cp 8) "\\b")
             ((= cp 9) "\\t")
             ((= cp 10) "\\n")
             ((= cp 12) "\\f")
             ((= cp 13) "\\r")
             ((< cp 32) (strcat "\\u" (json:hex4 cp)))
             ((> cp 126) (json:unicode-escape cp))
             (t (chr cp)))
           res))
    (setq i (1+ i)))
  (if res (apply 'strcat (reverse res)) ""))
