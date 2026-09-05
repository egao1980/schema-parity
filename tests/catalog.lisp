(in-package #:schema-parity/tests)

(deftest catalog-ids
  (ok (equal '("person" "note" "palette" "shape")
             (mapcar #'catalog-case-id (catalog))))
  (ok (every #'catalog-case-schema (catalog))))
