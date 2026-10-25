(defun library:readme nil "图库（atlisp.cn 在线符号库）检索与插入相关函数。使用 (require 'library:*)"
  (princ "图库（atlisp.cn 在线符号库）检索与插入相关函数。
  索引来自 https://atlisp.cn/dw/library/index/library.tsv（由
  server/scripts/library/build_index.py 生成），本地缓存后支持：
    (library:search \"门\" 20 nil)          跨目录搜索（支持拼音首字母）
    (library:search \"dsm\" 5 \"室内\")        拼音首字母（单扇门）
    (library:info \"建筑/建筑平面/平面门窗/平面门库/单扇门\")
    (library:insert id pt 1 0 nil)          插入并自动修正插入点/单位
    (library:update)                        强制更新索引
  用法： (require 'library:*)")
  (princ))
