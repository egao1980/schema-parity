(in-package #:schema-parity/tests)

(deftest-parametrize lisp-emit-parse
    ((id format)
     :rows (loop for c in (catalog)
                 nconc (loop for fmt in (catalog-case-parse-formats c)
                             collect (list (catalog-case-id c) fmt))))
  (let ((case (find id (catalog) :key #'catalog-case-id :test #'string=)))
    (ok (roundtrip-ok-p (lisp-roundtrip case format)
                        :want-parse t
                        :want-instance (member format (catalog-case-instance-formats case))))))

(deftest lisp-arrow-emit
  (dolist (c (catalog))
    (when (member :arrow (catalog-case-formats c))
      (let ((doc (emit-document (catalog-case-schema c) :arrow)))
        (ok (arrow-protocol:arrow-schema-p doc)
            (format nil "arrow emit ~a" (catalog-case-id c)))))))
