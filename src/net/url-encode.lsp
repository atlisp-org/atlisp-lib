(defun net:url-encode (str / hex i cp bytes buf b)
  "对字符串做 URL 百分号编码（按 UTF-8 字节编码，空格转为 +）。"
  "字符串"
  "(net:url-encode \"a b&c\") => \"a+b%26c\""
  (setq str (if (stringp str) str "")
        hex "0123456789ABCDEF"
        buf nil
        i 1)
  (while (<= i (strlen str))
    (setq cp (ascii (substr str i 1)))
    (cond
      ((or (<= 48 cp 57) (<= 65 cp 90) (<= 97 cp 122)
           (= cp 45) (= cp 46) (= cp 95) (= cp 126))
       (setq buf (cons (chr cp) buf)))
      ((= cp 32) (setq buf (cons "+" buf)))
      (t
       (setq bytes
             (cond
               ((< cp 128) (list cp))
               ((< cp 2048) (list (logior 192 (lsh cp -6))
                                  (logior 128 (logand 63 cp))))
               ((< cp 65536) (list (logior 224 (lsh cp -12))
                                   (logior 128 (logand 63 (lsh cp -6)))
                                   (logior 128 (logand 63 cp))))
               (t (list (logior 240 (lsh cp -18))
                        (logior 128 (logand 63 (lsh cp -12)))
                        (logior 128 (logand 63 (lsh cp -6)))
                        (logior 128 (logand 63 cp))))))
       (foreach b bytes
         (setq buf (cons "%" buf)
               buf (cons (substr hex (1+ (/ b 16)) 1) buf)
               buf (cons (substr hex (1+ (rem b 16)) 1) buf)))))
    (setq i (1+ i)))
  (if buf (apply 'strcat (reverse buf)) ""))
