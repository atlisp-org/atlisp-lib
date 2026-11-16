(vl-load-com)

(defun ui:select-files-fill (key lst / x)
  "清空并填充 DCL 列表框。"
  "nil"
  "(ui:select-files-fill \"box1\" '(\"a\" \"b\"))"
  (start_list key 3)
  (end_list)
  (start_list key)
  (foreach x lst (add_list x))
  (end_list))

(defun ui:select-files-idx (s / v)
  "把 DCL 返回的 \"0 2\" 转成整数表。"
  "整数表"
  "(ui:select-files-idx \"0 2\") => (0 2)"
  (setq v (read (strcat "(" (if s s "") ")")))
  (if v v nil))

(defun ui:select-files-swap (lst i j / res k x)
  "返回交换第 i、j 项后的新表。"
  "list"
  "(ui:select-files-swap '(\"a\" \"b\") 0 1) => (\"b\" \"a\")"
  (setq k 0 res nil)
  (foreach x lst
    (setq res (append res (list (cond ((= k i) (nth j lst))
                                      ((= k j) (nth i lst))
                                      (t x)))))
    (setq k (1+ k)))
  res)

(defun ui:select-files-browse (dir / app shl hwd fld slf pth)
  "选择文件夹；COM 不可用返回原 dir。"
  "目录字符串"
  "(ui:select-files-browse \"D:/\")"
  (setq app (vl-catch-all-apply 'vlax-get-acad-object nil)
        shl (if (vl-catch-all-error-p app) nil
                (vl-catch-all-apply 'vla-getinterfaceobject (list app "shell.application")))
        hwd (if (vl-catch-all-error-p app) 0
                (vl-catch-all-apply 'vla-get-hwnd (list app))))
  (if (or (null shl) (vl-catch-all-error-p shl))
      dir
      (progn
        (if (vl-catch-all-error-p hwd) (setq hwd 0))
        (setq fld (vl-catch-all-apply 'vlax-invoke-method
                                      (list shl 'browseforfolder hwd "选择文件夹" 0 dir)))
        (if (vl-catch-all-error-p fld)
            dir
            (progn
              (setq slf (vl-catch-all-apply 'vlax-get-property (list fld 'self)))
              (setq pth (if (vl-catch-all-error-p slf)
                            nil
                            (vl-catch-all-apply 'vlax-get-property (list slf 'path))))
              (if fld (vl-catch-all-apply 'vlax-release-object (list fld)))
              (if slf (vl-catch-all-apply 'vlax-release-object (list slf)))
              (if shl (vl-catch-all-apply 'vlax-release-object (list shl)))
              (if (vl-catch-all-error-p pth) dir pth))))))

(defun ui:select-files-add ()
  "把 box1 中选中的文件加入已选列表（去重）。"
  "nil"
  "(ui:select-files-add)"
  (foreach i (ui:select-files-idx (get_tile "box1"))
    (if (and (nth i ui-files) (not (member (nth i ui-files) ui-sel)))
        (setq ui-sel (append ui-sel (list (nth i ui-files))))))
  (ui:select-files-fill "box2" ui-sel))

(defun ui:select-files-del (/ ui-idxs ui-res ui-i)
  "从已选列表移除 box2 中选中的项。"
  "nil"
  "(ui:select-files-del)"
  (setq ui-idxs (ui:select-files-idx (get_tile "box2"))
        ui-res nil
        ui-i 0)
  (foreach f ui-sel
    (if (not (member ui-i ui-idxs)) (setq ui-res (append ui-res (list f))))
    (setq ui-i (1+ ui-i)))
  (setq ui-sel ui-res)
  (ui:select-files-fill "box2" ui-sel))

(defun ui:select-files-move (delta / idxs)
  "把 box2 中选中的项上移（delta=-1）或下移（delta=1）。"
  "nil"
  "(ui:select-files-move -1)"
  (setq idxs (ui:select-files-idx (get_tile "box2")))
  (if (< delta 0)
      (foreach i idxs
        (if (> i 0)
            (setq ui-sel (ui:select-files-swap ui-sel i (1- i)))))
      (foreach i (reverse idxs)
        (if (< i (1- (length ui-sel)))
            (setq ui-sel (ui:select-files-swap ui-sel i (1+ i))))))
  (ui:select-files-fill "box2" ui-sel))

(defun ui:select-files-refresh ()
  "按当前 ui-dir / ui-ext 重新扫描 box1。"
  "nil"
  "(ui:select-files-refresh)"
  (setq ui-files (ui:files-in-dir ui-dir ui-ext))
  (ui:select-files-fill "box1" ui-files))

(defun ui:select-files (msg def ext / dcl dcl-fp dch ui-msg ui-ext ui-dir
                            ui-files ui-sel ui-result)
  "文件多选面板：目录 + 文件列表 + 已选列表，支持添加/移除/上移/下移。
msg: 标题；def: 默认目录；ext: 分号分隔扩展名（\"*\" 全部）。
返回按用户顺序排列的完整路径表；取消返回 nil。目录扫描见 ui:files-in-dir。"
  "字符串列表或 nil"
  "(ui:select-files \"选择要复制的图纸\" \"D:/dwg\" \"dwg;dwt;dws\")"
  (setq dcl (strcat (if @:*tmp-path* @:*tmp-path* "") "tmp-select-files.dcl")
        ui-msg (if (and msg (/= msg "")) msg "选择文件")
        ui-ext (if (and ext (/= ext "")) ext "*")
        ui-result nil
        ui-sel nil)
  (setq dcl-fp (open dcl "w"))
  (if (null dcl-fp)
      (progn (princ "\nui:select-files: 无法创建临时 DCL。") nil)
      (progn
        (foreach x
          '("files : dialog {"
            "  label = \"选择文件\";"
            "  : text { key = \"title\"; width = 58; }"
            "  : row {"
            "    : edit_box { key = \"dir\"; label = \"文件夹:\"; width = 52; }"
            "    : button { key = \"brw\"; label = \"浏览...\"; }"
            "  }"
            "  : row {"
            "    : column {"
            "      : list_box { key = \"box1\"; width = 38; height = 15; multiple_select = true; }"
            "      : button { key = \"add\"; label = \"添加 >\"; }"
            "    }"
            "    : column {"
            "      : button { key = \"up\"; label = \"上移\"; }"
            "      : button { key = \"dn\"; label = \"下移\"; }"
            "      : button { key = \"del\"; label = \"< 移除\"; }"
            "    }"
            "    : list_box { key = \"box2\"; width = 38; height = 15; multiple_select = true; }"
            "  }"
            "  ok_cancel;"
            "}")
          (write-line x dcl-fp))
        (close dcl-fp)
        (setq dch (load_dialog dcl))
        (if (< dch 1)
            (progn
              (vl-file-delete dcl)
              (princ "\nui:select-files: DCL 加载失败。")
              nil)
            (if (not (new_dialog "files" dch))
                (progn
                  (unload_dialog dch)
                  (vl-file-delete dcl)
                  (princ "\nui:select-files: 无法打开面板。")
                  nil)
                (progn
              (set_tile "title" ui-msg)
              (setq ui-dir (ui:dir-normalize
                            (if (and def (/= def "") (vl-file-directory-p def))
                                def
                                (getvar "DWGPREFIX"))))
              (set_tile "dir" ui-dir)
              (ui:select-files-refresh)
              (ui:select-files-fill "box2" ui-sel)
              (mode_tile "add" 1)
              (mode_tile "del" 1)
              (mode_tile "up" 1)
              (mode_tile "dn" 1)
              (action_tile "brw"
                           "(setq ui-dir (ui:dir-normalize (ui:select-files-browse ui-dir))) (set_tile \"dir\" ui-dir) (ui:select-files-refresh)")
              (action_tile "dir"
                           "(if (= 1 $reason) (progn (setq ui-dir (ui:dir-normalize $value)) (set_tile \"dir\" ui-dir) (ui:select-files-refresh)))")
              (action_tile "box1"
                           "(mode_tile \"add\" (if (= $value \"\") 1 0))")
              (action_tile "box2"
                           "(progn (mode_tile \"del\" (if (= $value \"\") 1 0)) (mode_tile \"up\" (if (= $value \"\") 1 0)) (mode_tile \"dn\" (if (= $value \"\") 1 0)))")
              (action_tile "add" "(ui:select-files-add)")
              (action_tile "del" "(ui:select-files-del)")
              (action_tile "up" "(ui:select-files-move -1)")
              (action_tile "dn" "(ui:select-files-move 1)")
              (action_tile "accept" "(setq ui-result ui-sel) (done_dialog 1)")
              (start_dialog)
              (unload_dialog dch)
              (if (findfile dcl) (vl-file-delete dcl))
              ui-result))))))
