(in-package #:schema-parity/tests)

(deftest-parametrize lisp-emit-parse
    ((id format)
     :rows (loop for c in (catalog)
                 nconc (loop for fmt in (catalog-case-parse-formats c)
                             collect (list (catalog-case-id c) fmt))))
  (let ((case (catalog-find id)))
    (ok (roundtrip-ok-p (lisp-roundtrip case format)
                        :want-parse t
                        :want-instance (member format (catalog-case-instance-formats case))))))
