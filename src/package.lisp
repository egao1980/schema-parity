(defpackage #:schema-parity
  (:use #:cl)
  (:local-nicknames (#:ph #:parity-harness))
  (:export #:*peer-root*
           #:schema-parity-error
           #:schema-parity-peer-error
           #:schema-parity-peer-error-kind
           #:schema-parity-peer-error-cmd
           #:schema-parity-peer-error-stdout
           #:schema-parity-peer-error-stderr
           #:peers-enabled-p
           #:peer-available-p
           #:format-supported-p
           #:catalog
           #:catalog-case
           #:catalog-case-id
           #:catalog-case-schema
           #:catalog-case-instance
           #:catalog-case-formats
           #:catalog-case-instance-formats
           #:catalog-case-peer-instance-formats
           #:catalog-case-parse-formats
           #:catalog-find
           #:emit-document
           #:document-payload
           #:arrow-wire-sources
           #:parse-back
           #:instance-parses-p
           #:lisp-roundtrip
           #:peer-roundtrip
           #:foreign-roundtrip
           #:roundtrip-ok-p
           #:print-matrix))

(in-package #:schema-parity)
