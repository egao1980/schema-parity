(in-package #:schema-parity)

;;; Peer plumbing lives in parity-harness; this file names schema's peers.

(defparameter *harness* (ph:make-harness "schema-parity")
  "SCHEMA_PARITY_* overrides, peers in peers/.")

(defparameter *peer-root* (ph:harness-root *harness*)
  "Directory containing node/ and python/ peer programs.")

(defun peers-enabled-p ()
  (ph:peers-enabled-p *harness*))

(defun node-available-p ()
  (ph:node-available-p *harness* "node/roundtrip.mjs" "node/node_modules"))

(defun python-available-p ()
  (ph:python-available-p *harness* "python/roundtrip.py"))

(defun peer-available-p (kind)
  (ecase kind
    (:node (node-available-p))
    (:python (python-available-p))
    (:lisp t)))

(defun format-supported-p (kind format)
  "JS has no XSD validator. Arrow peers accept field JSON; Lisp parses the re-emit."
  (ecase kind
    (:lisp (member format '(:json :xsd :avro :arrow)))
    (:python (member format '(:json :xsd :avro :arrow)))
    (:node (member format '(:json :avro :arrow)))))

(defun peer-command (kind)
  (ecase kind
    (:node (ph:node-command *harness* "roundtrip.mjs"))
    (:python (ph:python-command *harness* "roundtrip.py"))))
