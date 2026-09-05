(in-package #:schema-parity)

(defun %ensure-json ()
  (unless json-protocol:*json-backend*
    (json-backend-jzon:use-jzon-backend)))

(defun parse-back (payload format &key name)
  (schema-protocol:parse-schema payload :format format :name name))

(defun instance-parses-p (class instance)
  (let ((obj (schema-protocol:parse class instance)))
    (and obj (schema-protocol:schema-class-p (class-of obj)))))

(defun %native-emit-p (format)
  "Formats whose emit tree is what parse-schema wants (not the JSON peer payload)."
  (member format '(:xsd :arrow)))

(defun arrow-wire-sources (case)
  "Sources `parse-schema` `:format :arrow` accepts for CASE.
   :schema native emit, :fields peer JSON, :ipc stream, :parquet field-5,
   :parquet-tree SchemaElement fallback (no ARROW:schema key)."
  (let* ((schema (catalog-case-schema case))
         (doc (emit-document schema :arrow))
         (obj (schema-protocol:parse schema (catalog-case-instance case)))
         (table (schema-protocol-arrow:table-from-objects schema (list obj))))
    (list :schema doc
          :fields (document-payload doc :arrow)
          :ipc (arrow-protocol:encode-ipc table :format :stream)
          :parquet (arrow-protocol:encode table :format :parquet
                                         :compression :uncompressed)
          :parquet-tree (arrow-protocol:encode table :format :parquet
                                              :compression :uncompressed
                                              :store-schema nil))))

(defun lisp-roundtrip (case format)
  "Emit CASE for FORMAT, optionally parse-schema + parse instance."
  (let* ((doc (emit-document (catalog-case-schema case) format))
         (payload (document-payload doc format))
         (source (if (%native-emit-p format) doc payload))
         (parsed (when (member format (catalog-case-parse-formats case))
                   (parse-back source
                               format
                               :name (intern (format nil "LISP-~A-~A"
                                                     (string-upcase (catalog-case-id case))
                                                     (symbol-name format))
                                             :schema-parity))))
         (ok-instance (and parsed
                           (member format (catalog-case-instance-formats case))
                           (instance-parses-p parsed (catalog-case-instance case)))))
    (list :id (catalog-case-id case)
          :format format
          :peer :lisp
          :accepted t
          :parsed (and parsed t)
          :instance (and ok-instance t)
          :schema payload)))

(defun %ht-get (table key)
  (and (hash-table-p table) (gethash key table)))

(defun peer-roundtrip (kind case format &key (action "reemit"))
  "Send emitted document to KIND (:node / :python). Returns decoded JSON object."
  (%ensure-json)
  (let* ((doc (emit-document (catalog-case-schema case) format))
         (payload (document-payload doc format))
         (req (let ((ht (make-hash-table :test #'equal)))
                (setf (gethash "format" ht) (string-downcase (symbol-name format))
                      (gethash "action" ht) action
                      (gethash "schema" ht) payload)
                (when (and (member format (catalog-case-peer-instance-formats case))
                           (catalog-case-instance case))
                  (setf (gethash "instance" ht) (jsonable (catalog-case-instance case))))
                ht))
         (cmd (peer-command kind))
         (stdin (json-protocol:encode req)))
    (multiple-value-bind (out err status)
        (uiop:run-program cmd
                          :input (make-string-input-stream stdin)
                          :output :string
                          :error-output :string
                          :ignore-error-status t)
      (let ((parsed (ignore-errors (json-protocol:decode out))))
        (unless (and (zerop status) (hash-table-p parsed) (%ht-get parsed "ok"))
          (error 'schema-parity-peer-error
                 :kind kind
                 :cmd cmd
                 :stdout out
                 :stderr err
                 :message (or (and (hash-table-p parsed) (%ht-get parsed "error"))
                              (format nil "exit ~A" status))))
        parsed))))

(defun foreign-roundtrip (kind case format)
  "Peer accept/reemit, then Lisp parse-schema of the re-emit when the format supports it."
  (let* ((reply (peer-roundtrip kind case format :action "reemit"))
         (schema (%ht-get reply "schema"))
         (validated (%ht-get reply "validated"))
         (name (intern (format nil "~A-~A-~A"
                               (symbol-name kind)
                               (string-upcase (catalog-case-id case))
                               (symbol-name format))
                       :schema-parity))
         (parsed (when (and schema (member format (catalog-case-parse-formats case)))
                   (parse-back schema format :name name)))
         (ok-instance (and parsed
                           (member format (catalog-case-peer-instance-formats case))
                           (instance-parses-p parsed (catalog-case-instance case)))))
    (list :id (catalog-case-id case)
          :format format
          :peer kind
          :accepted t
          :validated (and validated t)
          :parsed (and parsed t)
          :instance (and ok-instance t)
          :schema schema)))

(defun roundtrip-ok-p (report &key (want-parse t) (want-instance nil))
  (and (getf report :accepted)
       (or (not want-parse) (getf report :parsed))
       (or (not want-instance) (getf report :instance))))
