(defun frame:title-block-p (ref keys / bname ents pat)
  "判断块（参照或块定义名）内是否含**图签类文字**，用来挡住「尺寸偶然命中标准图幅」的符号块。
默认关键词：有限公司 / 工程名称 / 项目名称 / 图名 / 图号 / 名称（`keys` 传 nil 用默认，
可用逗号分隔的通配符覆盖）。只看文字内容，不依赖属性块。
来源：private-packages/sd1t 的 sd1t:frame-p 里用 `*有限公司,*名称` 做文字指纹的思路（关键词改为可配）。"
  "T / nil"
  "(frame:title-block-p (car (entsel)) nil)"
  (require 'block:*)
  (require 'entity:*)
  (if (not keys)
      (setq keys "*有限公司*,*工程名称*,*项目名称*,*图名*,*图号*,*名称*"))
  (cond
    ((= 'ENAME (type ref)) (setq bname (entity:getdxf ref 2)))
    ((p:stringp ref) (setq bname ref))
    (t (setq bname nil)))
  (if (and bname (tblsearch "BLOCK" bname))
      (progn
	(setq ents (block:ent-list bname))
	(setq ents (vl-remove-if-not
		    '(lambda (x) (wcmatch (entity:getdxf x 0) "*TEXT"))
		    ents))
	(if (vl-some
	     '(lambda (x)
		(setq pat (entity:getdxf x 1))
		(and pat (wcmatch pat keys)))
	     ents)
	    T
	  nil))
    nil))
