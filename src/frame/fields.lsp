(defun frame:fields (attrs aliases / res a tag val s e al)
  "将图框属性块 tag→value 归一化为语义字段 alist（只含命中字段）。原始 tag→value 由调用方完整保留，本函数不丢弃未知 tag。aliases 传 nil 用默认值。"
  "list - ((\"title\" . \"...\") ...)；无命中返回 nil"
  "(frame:fields '((\"图名\" . \"车库\") (\"DWGNO.\" . \"建施-09\")) nil) =>"
  "  ((\"title\" . \"车库\") (\"number\" . \"建施-09\"))"
  (require 'frame:*)
  (setq aliases (if aliases aliases (frame:aliases))
        res nil)
  (foreach a attrs
    (setq tag (car a)
          val (if (listp (cdr a)) (cadr a) (cdr a)))
    (if (and (= 'str (type tag)) (= 'str (type val)) (/= "" val))
      (progn
        (setq tag (strcase (vl-string-trim " \t" tag))
              s nil)
        (foreach e aliases
          (if (and (null s) (= 'str (type (car e))))
            (foreach al (cdr e)
              (if (equal tag (strcase (vl-string-trim " \t" al)))
                (setq s (car e))))))
        (if (and s (null (assoc s res)))
          (setq res (append res (list (cons s val))))))))
  res)
