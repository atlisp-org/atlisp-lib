(defun sync:path-join (root rel / sep)
  "把同步清单里的相对路径拼到本地根目录，拒绝绝对路径和 .. 穿越。"
  "本地完整路径字符串；参数非法或不安全返回 nil"
  "(sync:path-join \"/tmp/src\" \"string/split.lsp\")"
  (if (or (not (eq (type root) 'STR)) (= root "")
          (not (eq (type rel) 'STR)) (= rel "")
          (member (substr rel 1 1) '("/" "\\"))
          (vl-string-search ".." rel)
          (vl-string-search ":" rel))
      nil
      (progn
        (setq sep (if (and (boundp '$platform) (eq $platform 'linux))
                      "/"
                    "\\"))
        (strcat (vl-string-right-trim "/\\" root) sep
                (vl-string-translate "/\\" (strcat sep sep) rel)))))
