;;; test-geometry-collinear-most.lsp - geometry:collinear-most 测试
;;; 依赖: @lisp kernel 环境（提供 vl-some / distance 等）

(test:suite 'geometry)

;; 1. 平面点集：3 点共线，另 1 点在外
(test:add-case 'geometry 'collinear-most-2d
  '((lambda ()
      (geometry:collinear-most '((0 0) (1 1) (2 2) (3 5)) nil)))
  '((0 0) (1 1) (2 2)))

;; 2. 竖直方向的共线点
(test:add-case 'geometry 'collinear-most-vertical
  '((lambda ()
      (geometry:collinear-most '((0 0) (0 1) (0 2) (1 1)) nil)))
  '((0 0) (0 1) (0 2)))

;; 3. 基准点两侧的点也应计入（方向相反但同一条直线）
(test:add-case 'geometry 'collinear-most-both-sides
  '((lambda ()
      (geometry:collinear-most '((-1 -1) (0 0) (1 1) (2 5)) nil)))
  '((-1 -1) (0 0) (1 1)))

;; 4. 斜率为 2 的点集
(test:add-case 'geometry 'collinear-most-slope-2
  '((lambda ()
      (geometry:collinear-most '((0 0) (1 2) (2 4) (3 6) (0 5)) nil)))
  '((0 0) (1 2) (2 4) (3 6)))

;; 5. 三维点集沿体对角线共线
(test:add-case 'geometry 'collinear-most-3d
  '((lambda ()
      (geometry:collinear-most '((0 0 0) (1 1 1) (2 2 2) (1 0 0)) nil)))
  '((0 0 0) (1 1 1) (2 2 2)))

;; 6. 重合点应先剔除，不参与计数
(test:add-case 'geometry 'collinear-most-duplicates
  '((lambda ()
      (geometry:collinear-most '((0 0) (0 0) (1 1) (2 2) (2 2)) nil)))
  '((0 0) (1 1) (2 2)))

;; 7. 点数不足 2 时原样返回
(test:add-case 'geometry 'collinear-most-single
  '((lambda ()
      (geometry:collinear-most '((3 4)) nil)))
  '((3 4)))

;; 8. 空表返回 nil
(test:add-case 'geometry 'collinear-most-nil
  '((lambda ()
      (geometry:collinear-most nil nil)))
  nil)

(test:run-all)
