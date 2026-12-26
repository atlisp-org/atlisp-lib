; test-pickset-cluster.lsp - pickset:cluster 函数测试（CAD 内运行）
(load "src/test/init")
(load "src/test/suite")
(load "src/test/add-case")
(load "src/test/run-case")
(load "src/test/run-suite")
(load "src/test/run-all")
(load "src/test/summary")
(load "src/test/assert-equal")
(load "src/pickset/cluster")

(test:suite 'pickset:cluster)

(test:add-case 'pickset:cluster 'test-no-error
  '(lambda ()
     (setq result (vl-catch-all-apply 'pickset:cluster nil))
     (not (vl-catch-all-error-p result)))
  t)

(test:add-case 'pickset:cluster 'test-nil-selection
  '(lambda () (pickset:cluster nil 10))
  nil)

(test:add-case 'pickset:cluster 'test-gap-merge-and-order
  '(lambda ()
     (setq lay "AT_TEST_CLUSTER")
     (if (not (tblsearch "LAYER" lay))
       (entmake (list '(0 . "LAYER")
                      '(100 . "AcDbSymbolTableRecord")
                      '(100 . "AcDbLayerTableRecord")
                      (cons 2 lay) '(70 . 0) '(62 . 7)
                      '(6 . "Continuous"))))
     (setq e1 (entmakex (list '(0 . "LINE") (cons 8 lay)
                              '(10 0.0 0.0 0.0) '(11 10.0 0.0 0.0)))
           e2 (entmakex (list '(0 . "LINE") (cons 8 lay)
                              '(10 12.0 0.0 0.0) '(11 22.0 0.0 0.0)))
           e3 (entmakex (list '(0 . "LINE") (cons 8 lay)
                              '(10 100.0 0.0 0.0) '(11 110.0 0.0 0.0))))
     (setq ss (ssget "X" (list '(0 . "LINE") (cons 8 lay))))
     (setq res (pickset:cluster ss 10))
     (setq ok (and (= (length res) 2)
                   (equal (caar (car res)) -5.0 1e-6)
                   (equal (caar (car (reverse res))) 95.0 1e-6)))
     (foreach e (list e1 e2 e3) (if e (entdel e)))
     ok)
  t)

(test:run-all)
