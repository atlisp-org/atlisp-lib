(defun dcl:toggle (key label default style)
  "dcl 开关（checkbox 控件）。get_tile 返回字符串 \"0\" 或 \"1\"。
   key: 标识; label: 标签; default: 初始值 \"0\"/\"1\"; style: 附加 DCL 属性（如 \"width=22;\"）"
  ""
  "(dcl:toggle \"t1\" \"启用\" \"1\" \"width=22;\")"
  (write-line (strcat ": checkbox{key=\""
    key "\";"
    "label=\""
    label "\";"
    "value=\""
    default "\";"
    (dcl:lst2dcl style) "}")
	      dcl-fp))
