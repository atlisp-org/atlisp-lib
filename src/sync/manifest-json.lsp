(defun sync:manifest-json (root / data)
  "扫描目录生成函数同步清单并编码为 JSON 字符串，供同步端发布/比对。"
  "JSON 字符串；目录无效时返回 nil"
  "(sync:manifest-json \"src/string\")"
  (if (or (null sync:manifest) (null json:encode))
      (require '(sync:* json:*)))
  (setq data (sync:manifest root))
  (if data (json:encode data) nil))
