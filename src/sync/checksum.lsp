(defun sync:checksum (text / data h1 h2 cp hex out v i)
  "计算字符串内容的稳定 8 位十六进制同步校验和（不依赖网络）。"
  "8 位十六进制字符串；text 不是字符串时返回 nil"
  "(sync:checksum \"(defun m:gcd (a b) ...)\")"
  (if (not (eq (type text) 'STR))
      nil
      (progn
        (setq data (vl-string->list text)
              h1 5381
              h2 52711
              hex "0123456789ABCDEF")
        (foreach cp data
          (setq h1 (rem (+ (* h1 257) cp) 65521)
                h2 (rem (+ (* h2 263) (rem cp 251) 7) 65521)))
        (setq out "" v h1 i 0)
        (while (< i 4)
          (setq out (strcat (substr hex (1+ (rem v 16)) 1) out)
                v (/ v 16)
                i (1+ i)))
        (setq v h2 i 0)
        (while (< i 4)
          (setq out (strcat (substr hex (1+ (rem v 16)) 1) out)
                v (/ v 16)
                i (1+ i)))
        out)))
