(defun system:open-file (path / pf win ext cad)
  "按文件类型打开文件：DWG/DXF 优先用 acad.exe，其他用资源管理器。
path: 文件完整路径；返回 T 或 nil，不弹窗。"
  "T 或 nil"
  "(system:open-file \"D:/dwg/a.dwg\")"
  (cond
    ((or (null path) (not (eq 'str (type path))) (= path ""))
     (princ "\nsystem:open-file: 路径为空")
     nil)
    ((not (findfile path))
     (princ (strcat "\nsystem:open-file: 文件不存在 " path))
     nil)
    (t
     (setq pf (vl-catch-all-apply 'getvar (list "PLATFORM"))
           win (if (vl-catch-all-error-p pf)
                   (not (and (boundp '$platform) (eq $platform 'linux)))
                   (and (eq 'str (type pf))
                        (vl-string-search "Window" pf))))
     (if (not win)
         (progn
           (princ "\nsystem:open-file: 非 Windows 平台，跳过打开")
           nil)
         (progn
           (setq ext (vl-filename-extension path)
                 ext (strcase (if ext ext "") T)
                 cad (if (or (= ext ".dwg") (= ext ".dxf"))
                         (findfile "acad.exe")
                         nil))
           (if cad
               (startapp cad path)
               (startapp "explorer" path))
           t)))))
