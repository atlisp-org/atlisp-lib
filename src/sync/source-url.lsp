(defun sync:source-url (provider repo branch path / pv rp br pt)
  "构造 gitee/github 原始文件下载地址（用于按函数文件增量同步）。
branch 为空时默认 main；path 为仓库内相对路径（如 src/string/split.lsp）。"
  "URL 字符串；provider/repo/path 非法返回 nil"
  "(sync:source-url \"gitee\" \"atlisp/atlisp-lib\" \"main\" \"src/string/split.lsp\")"
  (setq pv (if (eq (type provider) 'STR)
               (strcase (vl-string-trim " \t" provider) T)
             "")
        rp (if (eq (type repo) 'STR)
               (vl-string-trim " \t" repo)
             "")
        br (if (and (eq (type branch) 'STR)
                    (/= (vl-string-trim " \t" branch) ""))
               (vl-string-trim " \t" branch)
             "main")
        pt (if (eq (type path) 'STR)
               (vl-string-left-trim "/\\"
                                    (vl-string-trim " \t" path))
             ""))
  (if (or (not (member pv '("GITEE" "GITHUB")))
          (= rp "")
          (null (vl-string-search "/" rp))
          (vl-string-search " " rp)
          (vl-string-search ".." rp)
          (= br "")
          (vl-string-search " " br)
          (= pt "")
          (vl-string-search ".." pt)
          (vl-string-search " " pt))
      nil
      (if (= pv "GITHUB")
          (strcat "https://raw.githubusercontent.com/" rp "/" br "/" pt)
        (strcat "https://gitee.com/" rp "/raw/" br "/" pt))))
