(defun lsp:signature-help (entry active-parameter / name usage desc params
                           sig-items param count active sig)
  "将帮助条目转换为 LSP SignatureHelp，active-parameter 为当前参数下标。"
  "SignatureHelp 关联表；无效条目返回 nil"
  "(lsp:signature-help (help:from-file \"src/string/split.lsp\") 0)"
  (if (or (null help:field) (null help:usage))
      (require 'help:*))
  (setq name (help:field entry "name")
        usage (help:usage entry)
        desc (help:field entry "description")
        params (help:field entry "params"))
  (if (or (null name) (not (eq (type name) 'STR)) (= name "") (null usage))
      nil
      (progn
        (setq sig-items nil)
        (if (and params (listp params))
            (foreach param params
              (if (eq (type param) 'STR)
                  (setq sig-items (cons (list (cons "label" param)) sig-items)))))
        (setq sig-items (reverse sig-items)
              count (length sig-items)
              active (if (numberp active-parameter)
                         (fix active-parameter)
                         0))
        (if (< active 0)
            (setq active 0))
        (if (or (zerop count) (>= active count))
            (setq active (if (zerop count) 0 (1- count))))
        (setq sig (list (cons "label" usage)))
        (if (and (eq (type desc) 'STR) (/= desc ""))
            (setq sig (append sig (list (cons "documentation" desc)))))
        (if sig-items
            (setq sig (append sig (list (cons "parameters" sig-items)))))
        (list (cons "signatures" (list sig))
              (cons "activeSignature" 0)
              (cons "activeParameter" active)))))
