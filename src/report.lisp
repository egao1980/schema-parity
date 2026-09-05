(in-package #:schema-parity)

(defun print-matrix ()
  (format t "~&schema-parity matrix~%")
  (format t "  peers: node=~a python=~a~%"
          (if (node-available-p) "yes" "no")
          (if (python-available-p) "yes" "no"))
  (format t "  formats: json xsd avro arrow~%")
  (format t "  catalog:")
  (dolist (c (catalog))
    (format t " ~a" (catalog-case-id c)))
  (format t "~%")
  (values))
