(in-package #:schema-parity)

(defun jsonable (value)
  "Walk an emit tree so json-protocol can stringify it.
   Keywords / symbols become lowercase strings. :null stays :null."
  (cond
    ((eq value :null) :null)
    ((null value) nil)
    ((keywordp value) (string-downcase (symbol-name value)))
    ((and (symbolp value) (not (eq value t)))
     (string-downcase (symbol-name value)))
    ((stringp value) value)
    ((numberp value) value)
    ((eq value t) t)
    ((hash-table-p value)
     (let ((out (make-hash-table :test #'equal)))
       (maphash (lambda (k v)
                  (setf (gethash (if (stringp k) k (string-downcase (string k))) out)
                        (jsonable v)))
                value)
       out))
    ((and (vectorp value) (not (stringp value)))
     (map 'vector #'jsonable value))
    ((listp value)
     (mapcar #'jsonable value))
    (t value)))

(defun arrow-type-json (spec)
  (let ((head (arrow-protocol:type-head spec)))
    (case head
      (:struct
       (let ((ht (make-hash-table :test #'equal)))
         (setf (gethash "kind" ht) "struct"
               (gethash "fields" ht)
               (map 'vector #'arrow-field-json (arrow-protocol:type-args spec)))
         ht))
      (:list
       (let ((ht (make-hash-table :test #'equal)))
         (setf (gethash "kind" ht) "list"
               (gethash "item" ht)
               (arrow-type-json (first (arrow-protocol:type-args spec))))
         ht))
      (t (string-downcase (symbol-name head))))))

(defun arrow-field-json (field)
  (let ((ht (make-hash-table :test #'equal)))
    (setf (gethash "name" ht) (arrow-protocol:arrow-field-name field)
          (gethash "type" ht) (arrow-type-json (arrow-protocol:arrow-field-type field))
          (gethash "nullable" ht) (and (arrow-protocol:arrow-field-nullable field) t))
    ht))

(defun arrow-schema-json (schema)
  (map 'vector #'arrow-field-json (arrow-protocol:arrow-schema-fields schema)))

(defun emit-document (schema format)
  "Emit SCHEMA via the format registry."
  (schema-protocol:emit-schema schema :format format))

(defun document-payload (document format)
  "Wire form sent to peers: JSON-schema/Avro trees, XSD string, Arrow field vector."
  (ecase format
    ((:json :avro) (jsonable document))
    (:xsd (if (stringp document)
              document
              (error 'schema-parity-error
                     :message (format nil "XSD emit is not a string: ~S" (type-of document)))))
    (:arrow (arrow-schema-json document))))

(defun parse-formats-p (format)
  (member format '(:json :xsd :avro)))
