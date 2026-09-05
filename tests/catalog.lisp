(in-package #:schema-parity/tests)

(deftest catalog-ids
  (ok (equal '("person" "note" "palette" "shape")
             (mapcar #'catalog-case-id (catalog))))
  (ok (every #'catalog-case-schema (catalog)))
  (let ((shape (catalog-find "shape")))
    (ok (equal '(:json :xsd :avro :arrow) (catalog-case-parse-formats shape)))
    (ok (equal '(:json :avro :arrow) (catalog-case-instance-formats shape)))
    (ok (equal '(:json :arrow) (catalog-case-peer-instance-formats shape)))))
