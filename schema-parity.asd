(defsystem "schema-parity"
  :version "0.1.2"
  :description "Interop canary: schema-protocol emit/parse vs Python/JS schema implementations"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("schema-protocol"
               "schema-protocol-json"
               "schema-protocol-xsd"
               (:version "schema-protocol-avro" "0.1.3")
               "schema-protocol-arrow"
               "json-protocol"
               "json-backend-jzon"
               "xml-protocol"
               "arrow-protocol"
               "avro-protocol"
               (:version "parity-harness" "0.1.0")
               "uiop"
               (:version "rove" "0.15.1"))
  :properties (:cl-repo (:ci (:with ("dissect"))))
  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "conditions")
               (:file "catalog")
               (:file "document")
               (:file "peers")
               (:file "harness")
               (:file "report"))
  :in-order-to ((test-op (test-op "schema-parity/tests"))))

(defsystem "schema-parity/tests"
  :depends-on ("schema-parity" (:version "rove" "0.15.1")
               (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "catalog")
               (:file "lisp-roundtrip")
               (:file "arrow-wire")
               (:file "foreign-roundtrip"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "schema-parity tests failed"))))
