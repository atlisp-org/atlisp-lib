(defun help:render (entry channel / ch)
  "按渠道渲染帮助条目，支持 text/markdown/html/json 及常见别名。"
  "渲染后的字符串；未知渠道或无效条目返回 nil"
  "(help:render (help:from-file \"src/string/split.lsp\") \"markdown\")"
  (setq ch (cond
             ((eq (type channel) 'STR)
              (strcase (vl-string-trim " \t\r\n:" channel) T))
             ((eq (type channel) 'SYM)
              (strcase (vl-string-trim ":" (vl-symbol-name channel)) T))
             (t nil)))
  (if (null ch)
      nil
      (if (member ch '("TEXT" "CLI" "CONSOLE" "PLAIN"))
          (help:format-text entry)
        (if (member ch '("MARKDOWN" "MD"))
            (help:format-markdown entry)
          (if (member ch '("HTML" "WEB"))
              (help:format-html entry)
            (if (member ch '("JSON" "IDE" "LSP" "MCP"))
                (help:format-json entry)))))))
