(defun library:--shift (ent dx dy)
  "平移图元（WCS）。"
  (vla-move (vlax-ename->vla-object ent) (vlax-3d-point '(0.0 0.0 0.0))
	    (vlax-3d-point (list dx dy 0.0)))
  ent)
