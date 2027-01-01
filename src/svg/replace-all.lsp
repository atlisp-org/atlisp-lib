(defun svg:replace-all (old new str / pos len res found)
  "将字符串 str 中所有 old 替换为 new，old 为空串时原样返回。"
  "替换后的字符串"
  "(svg:replace-all \"&\" \"&amp;\" \"A&B&C\") => \"A&amp;B&amp;C\""
  (if (or (null old) (= 0 (strlen old)) (not (= 'str (type str))))
      (if (= 'str (type str)) str "")
      (progn
        (setq len (strlen old) pos 0 res "")
        (while (setq found (vl-string-search old str pos))
          (setq res (strcat res (substr str (1+ pos) (- found pos)) new)
                pos (+ found len)))
        (strcat res
                (if (<= (1+ pos) (strlen str))
                    (substr str (1+ pos))
                    "")))))
