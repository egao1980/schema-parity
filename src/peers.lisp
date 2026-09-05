(in-package #:schema-parity)

(defparameter *peer-root*
  (asdf:system-relative-pathname "schema-parity" "peers/")
  "Directory containing node/ and python/ peer programs.")

(defun %env-off-p (name)
  (member (uiop:getenv name) '("0" "false" "no" "off") :test #'string-equal))

(defun peers-enabled-p ()
  (not (%env-off-p "SCHEMA_PARITY_PEERS")))

(defun which (program)
  (or (uiop:getenv (format nil "SCHEMA_PARITY_~a" (string-upcase program)))
      (ignore-errors
        (string-trim '(#\space #\newline #\return)
                     (uiop:run-program (list "which" program)
                                       :output :string :error-output nil)))))

(defun node-available-p ()
  (and (peers-enabled-p)
       (which "node")
       (probe-file (merge-pathnames "node/roundtrip.mjs" *peer-root*))
       (probe-file (merge-pathnames "node/node_modules" *peer-root*))))

(defun python-venv ()
  (let ((root (merge-pathnames "python/" *peer-root*)))
    (find-if #'probe-file
             (list (merge-pathnames ".venv/bin/python" root)
                   (merge-pathnames ".venv/bin/python3" root)
                   (merge-pathnames ".venv/Scripts/python.exe" root)))))

(defun python-available-p ()
  (and (peers-enabled-p)
       (or (python-venv) (which "uv") (which "python3"))
       (probe-file (merge-pathnames "python/roundtrip.py" *peer-root*))))

(defun peer-available-p (kind)
  (ecase kind
    (:node (node-available-p))
    (:python (python-available-p))
    (:lisp t)))

(defun format-supported-p (kind format)
  "JS has no XSD validator. Arrow peers accept field JSON; Lisp parses the re-emit.")
  (ecase kind
    (:lisp (member format '(:json :xsd :avro :arrow)))
    (:python (member format '(:json :xsd :avro :arrow)))
    (:node (member format '(:json :avro :arrow)))))

(defun python-cmd (script &rest args)
  (let ((script-path (uiop:native-namestring
                      (merge-pathnames script (merge-pathnames "python/" *peer-root*))))
        (project (uiop:native-namestring (merge-pathnames "python/" *peer-root*))))
    (cond
      ((python-venv)
       (list* (uiop:native-namestring (python-venv)) "-u" script-path args))
      ((which "uv")
       (list* (which "uv") "run" "--no-sync"
              "--project" project
              "python" "-u" script-path args))
      ((which "python3")
       (list* (which "python3") "-u" script-path args))
      (t
       (error 'schema-parity-error :message (format nil "no python runtime for ~a" script))))))

(defun peer-command (kind)
  (ecase kind
    (:node
     (list (which "node")
           (uiop:native-namestring (merge-pathnames "node/roundtrip.mjs" *peer-root*))))
    (:python
     (python-cmd "roundtrip.py"))))
