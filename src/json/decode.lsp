(defun json:decode-ws (str pos len / c)
  "跳过 JSON 空白字符，返回下一个非空白位置。"
  "整数"
  "(json:decode-ws \" 1\" 1 2) => 2"
  (while (and (<= pos len)
              (setq c (ascii (substr str pos 1)))
              (member c '(32 9 10 13)))
    (setq pos (1+ pos)))
  pos)

(defun json:decode-hex (s / i c d v ok)
  "解析 4 位十六进制字符串为整数，非法返回 nil。"
  "整数或 nil"
  "(json:decode-hex \"4E2D\") => 20013"
  (if (and (stringp s) (= (strlen s) 4))
      (progn
        (setq i 1 v 0 ok T)
        (while (and ok (<= i 4))
          (setq c (strcase (substr s i 1))
                d (vl-string-search c "0123456789ABCDEF"))
          (if d
              (setq v (+ (* v 16) d))
            (setq ok nil))
          (setq i (1+ i)))
        (if ok v nil))
    nil))

(defun json:decode-string (str pos len / i ch esc out done code lo)
  "解析 JSON 字符串（pos 指向起始引号），返回 (值 . 新位置)。"
  "点对或 nil"
  "(json:decode-string \"\\\"a\\\"\" 1 3)"
  (setq i (1+ pos)
        out nil
        done nil)
  (while (and (<= i len) (not done))
    (setq ch (substr str i 1))
    (cond
      ((= ch "\"")
       (setq done T i (1+ i)))
      ((= ch "\\")
       (setq esc (substr str (1+ i) 1))
       (cond
         ((= esc "\"") (setq out (cons "\"" out) i (+ i 2)))
         ((= esc "\\") (setq out (cons "\\" out) i (+ i 2)))
         ((= esc "/") (setq out (cons "/" out) i (+ i 2)))
         ((= esc "b") (setq out (cons (chr 8) out) i (+ i 2)))
         ((= esc "f") (setq out (cons (chr 12) out) i (+ i 2)))
         ((= esc "n") (setq out (cons (chr 10) out) i (+ i 2)))
         ((= esc "r") (setq out (cons (chr 13) out) i (+ i 2)))
         ((= esc "t") (setq out (cons (chr 9) out) i (+ i 2)))
         ((= esc "u")
          (setq code (json:decode-hex (substr str (+ i 2) 4))
                i (+ i 6))
          (if (and code (<= 55296 code 56319)
                   (= (substr str i 2) "\\u"))
              (progn
                (setq lo (json:decode-hex (substr str (+ i 2) 4)))
                (if (and lo (<= 56320 lo 57343))
                    (setq code (+ 65536
                                  (* 1024 (- code 55296))
                                  (- lo 56320))
                          i (+ i 6)))))
          (if code
              (setq out (cons (chr code) out))
            (setq done T)))
         (t (setq out (cons esc out) i (+ i 2)))))
      (t
       (setq out (cons ch out) i (1+ i)))))
  (if done
      (cons (if out (apply 'strcat (reverse out)) "") i)
    nil))

(defun json:decode-number (str pos len / i c token)
  "解析 JSON 数字，返回 (数值 . 新位置)。"
  "点对或 nil"
  "(json:decode-number \"123\" 1 3)"
  (setq i pos)
  (while (and (<= i len)
              (setq c (ascii (substr str i 1)))
              (or (<= 48 c 57)
                  (member c '(45 43 46 101 69))))
    (setq i (1+ i)))
  (setq token (substr str pos (- i pos)))
  (if (or (= token "") (null token))
      nil
    (if (and (null (vl-string-search "." token))
             (null (vl-string-search "e" token))
             (null (vl-string-search "E" token)))
        (cons (atoi token) i)
      (cons (atof token) i))))

(defun json:decode-array (str pos len / i items res go)
  "解析 JSON 数组（pos 指向左方括号），返回 (列表 . 新位置)。"
  "点对或 nil"
  "(json:decode-array \"[1,2]\" 1 5)"
  (setq i (json:decode-ws str (1+ pos) len)
        items nil)
  (if (and (<= i len) (= (substr str i 1) "]"))
      (cons nil (1+ i))
    (progn
      (setq go T)
      (while (and go (<= i len))
        (setq res (json:decode-value str i len))
        (if (null res)
            (setq go nil)
          (progn
            (setq items (cons (car res) items)
                  i (json:decode-ws str (cdr res) len))
            (cond
              ((and (<= i len) (= (substr str i 1) ","))
               (setq i (json:decode-ws str (1+ i) len)))
              ((and (<= i len) (= (substr str i 1) "]"))
               (setq go nil))
              (t (setq go nil))))))
      (if (and (<= i len) (= (substr str i 1) "]"))
          (cons (reverse items) (1+ i))
        nil))))

(defun json:decode-object (str pos len / i kres vres pairs go)
  "解析 JSON 对象（pos 指向左花括号），返回 (关联表 . 新位置)。"
  "点对或 nil"
  "(json:decode-object \"{\\\"a\\\":1}\" 1 7)"
  (setq i (json:decode-ws str (1+ pos) len)
        pairs nil)
  (if (and (<= i len) (= (substr str i 1) "}"))
      (cons nil (1+ i))
    (progn
      (setq go T)
      (while (and go (<= i len))
        (setq kres (if (= (substr str i 1) "\"")
                       (json:decode-string str i len)
                     nil))
        (if (null kres)
            (setq go nil)
          (progn
            (setq i (json:decode-ws str (cdr kres) len))
            (if (and (<= i len) (= (substr str i 1) ":"))
                (progn
                  (setq i (json:decode-ws str (1+ i) len)
                        vres (json:decode-value str i len))
                  (if (null vres)
                      (setq go nil)
                    (progn
                      (setq pairs (cons (cons (car kres) (car vres)) pairs)
                            i (json:decode-ws str (cdr vres) len))
                      (cond
                        ((and (<= i len) (= (substr str i 1) ","))
                         (setq i (json:decode-ws str (1+ i) len)))
                        ((and (<= i len) (= (substr str i 1) "}"))
                         (setq go nil))
                        (t (setq go nil))))))
              (setq go nil)))))
      (if (and (<= i len) (= (substr str i 1) "}"))
          (cons (reverse pairs) (1+ i))
        nil))))

(defun json:decode-value (str pos len / ch c)
  "解析 JSON 值，返回 (值 . 新位置)。"
  "点对或 nil"
  "(json:decode-value \"true\" 1 4)"
  (if (or (> pos len) (< pos 1))
      nil
    (progn
      (setq ch (substr str pos 1)
            c (ascii ch))
      (cond
        ((= ch "{") (json:decode-object str pos len))
        ((= ch "[") (json:decode-array str pos len))
        ((= ch "\"") (json:decode-string str pos len))
        ((and (= ch "t") (= (substr str pos 4) "true"))
         (cons 'T (+ pos 4)))
        ((and (= ch "f") (= (substr str pos 5) "false"))
         (cons nil (+ pos 5)))
        ((and (= ch "n") (= (substr str pos 4) "null"))
         (cons nil (+ pos 4)))
        ((or (= c 45) (<= 48 c 57))
         (json:decode-number str pos len))
        (t nil)))))

(defun json:decode (str / len res)
  "解析 JSON 字符串为 Lisp 数据（对象→关联表，数组→列表，true→T，false/null→nil）。"
  "任意 Lisp 数据或 nil"
  "(json:decode \"{\\\"a\\\":[1,2,true]}\")"
  (if (and (stringp str) (> (strlen str) 0))
      (progn
        (setq len (strlen str))
        (setq res (json:decode-value str (json:decode-ws str 1 len) len))
        (if res (car res) nil))
    nil))
