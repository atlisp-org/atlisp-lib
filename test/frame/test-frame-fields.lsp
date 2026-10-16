; test-frame-fields.lsp - frame:fields 函数测试
; 依赖: @lisp kernel 环境 + 已加载 lib 函数库（frame:* 命名空间）
; 说明: 用 equal 包裹以直接比较含点对的 alist；可选参数位置显式传 nil

(test:suite 'frame-fields)

; 中文 tag 点对表
(test:add-case 'frame-fields 'cn-dotted
  '((lambda ()
      (equal (frame:fields '(("图名" . "车库顶层平面图") ("图号" . "建施-09")) nil)
             '(("title" . "车库顶层平面图") ("number" . "建施-09")))))
  T)

; 英文 tag + 大小写不同 + 前后带空白 + 两元素表形态
(test:add-case 'frame-fields 'en-list-form
  '((lambda ()
      (equal (frame:fields '(("  SCALE  " "1:200") (" Drawn " "张三")) nil)
             '(("scale" . "1:200") ("designer" . "张三")))))
  T)

; 中英文混写 + 未知 tag 被忽略
(test:add-case 'frame-fields 'mixed-ignore-unknown
  '((lambda ()
      (equal (frame:fields '(("DWGNAME" "总图") ("CHECK" "李四") ("未知TAG" "x")) nil)
             '(("title" . "总图") ("checker" . "李四")))))
  T)

; 同一语义字段多个 tag 命中：取按 attrs 顺序第一个非空值
(test:add-case 'frame-fields 'first-nonempty
  '((lambda ()
      (equal (frame:fields '(("图名" . "") ("TITLE" . "备选") ("图纸名称" . "第二")) nil)
             '(("title" . "备选")))))
  T)

; 图号别名（DWGNO. 带点）
(test:add-case 'frame-fields 'dwgno-dot
  '((lambda ()
      (equal (frame:fields '(("DWGNO." . "结施-01")) nil)
             '(("number" . "结施-01")))))
  T)

; 无命中 → nil
(test:add-case 'frame-fields 'no-hit
  '((lambda () (frame:fields '(("FOO" . "bar")) nil)))
  nil)

; 空 attrs → nil
(test:add-case 'frame-fields 'empty
  '((lambda () (frame:fields nil nil)))
  nil)

(test:run-all)
