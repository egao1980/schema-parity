(in-package #:schema-parity/tests)

(defparameter *arrow-wires* '(:schema :fields :ipc :parquet :parquet-tree))

(deftest-parametrize lisp-arrow-wire
    ((id source)
     :rows (loop for c in (catalog)
                 when (member :arrow (catalog-case-parse-formats c))
                   nconc (loop for src in *arrow-wires*
                               collect (list (catalog-case-id c) src))))
  (let* ((case (catalog-find id))
         (payload (getf (arrow-wire-sources case) source))
         (class (parse-back payload :arrow
                            :name (intern (format nil "WIRE-~A-~A"
                                                  (string-upcase id)
                                                  (symbol-name source))
                                          :schema-parity))))
    (ok (schema-protocol:schema-class-p class)
        (format nil "parse-schema ~a ~a" id source))
    (ok (instance-parses-p class (catalog-case-instance case))
        (format nil "instance ~a ~a" id source))))
