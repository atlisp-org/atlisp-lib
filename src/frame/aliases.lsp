(defun frame:aliases ()
  "图框属性块字段的默认别名表（语义字段 → 常见 tag，匹配时大小写不敏感）。"
  "list - 别名表 ((\"title\" \"图名\" ...) (\"number\" ...) ...)"
  "(frame:aliases) => ((\"title\" \"图名\" \"TITLE\" ...) ...)"
  '(("title" "图名" "图纸名称" "图纸名" "图幅名称" "TITLE" "DWGNAME" "SHEETTITLE")
    ("number" "图号" "图纸编号" "图纸代号" "DWGNO" "DWGNO." "SHEETNO")
    ("scale" "比例" "出图比例" "SCALE")
    ("date" "日期" "出图日期" "时间" "DATE")
    ("designer" "设计" "设计人" "制图" "绘图" "DESIGN" "DESIGNER" "DRAWN" "DRAWNBY")
    ("checker" "审核" "校对" "校核" "CHECK" "CHECKER" "AUDIT")
    ("project" "工程名称" "项目名称" "工程" "PROJECT" "PROJECTNAME")
    ("discipline" "专业" "DISCIPLINE")))
