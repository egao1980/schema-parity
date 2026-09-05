(in-package #:schema-parity/tests)

(defun %rows (kind)
  (loop for c in (catalog)
        nconc (loop for fmt in (catalog-case-formats c)
                    when (format-supported-p kind fmt)
                      collect (list (catalog-case-id c) fmt))))

(deftest-parametrize python-roundtrip
    ((id format) :rows (%rows :python))
  (if (peer-available-p :python)
      (let* ((case (find id (catalog) :key #'catalog-case-id :test #'string=))
             (want-parse (member format (catalog-case-parse-formats case)))
             (want-instance (member format (catalog-case-instance-formats case))))
        (ok (roundtrip-ok-p (foreign-roundtrip :python case format)
                            :want-parse want-parse
                            :want-instance want-instance)))
      (skip "python peer not available")))

(deftest-parametrize node-roundtrip
    ((id format) :rows (%rows :node))
  (if (peer-available-p :node)
      (let* ((case (find id (catalog) :key #'catalog-case-id :test #'string=))
             (want-parse (member format (catalog-case-parse-formats case)))
             (want-instance (member format (catalog-case-instance-formats case))))
        (ok (roundtrip-ok-p (foreign-roundtrip :node case format)
                            :want-parse want-parse
                            :want-instance want-instance)))
      (skip "node peer not available")))
