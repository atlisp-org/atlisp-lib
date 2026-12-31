(defun sync:readme nil
  "函数库同步（gitee/github 与最终用户服务器间）相关函数说明。使用 (require 'sync:*)"
  "nil"
  "(sync:readme)"
  (princ "函数库同步（gitee/github 与最终用户服务器间）。
  以 src/ 下的 .lsp 文件为单位，按清单校验和做增量同步：
    (sync:manifest \"src\")                         生成目录清单（路径/校验和/大小）
    (sync:manifest-json \"src\")                    清单编码为 JSON
    (sync:diff local-manifest remote-manifest)     计算 added/updated/deleted
    (sync:sync-dir \"upstream/src\" \"local/src\")   离线按目录增量同步
    (sync:apply-diff target source diff)           按 diff 复制/删除文件
    (sync:source-url \"gitee\" \"atlisp/atlisp-lib\" \"main\" \"src/string/split.lsp\")
    (sync:pull \"local/src\" remote-manifest \"github\" \"atlisp/atlisp-lib\" \"main\")
    (sync:fetch url dest)                          下载单个文件（原子写入）
  用法： (require 'sync:*)")
  (princ))
