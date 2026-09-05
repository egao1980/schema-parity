(in-package #:schema-parity)

(schema-protocol:defschema addr ()
  (city string :min-length 1))

(schema-protocol:defschema person ()
  (name string :min-length 1)
  (age integer :minimum 0 :optional t)
  (home addr)
  (tags (vector string))
  (:extra :forbid))

(schema-protocol:defschema note ()
  (title string)
  (body (or :null string) :optional t)
  (:extra :forbid))

(schema-protocol:defschema palette ()
  (color (member :red :blue))
  (note (or :null string) :optional t))

(schema-protocol:defschema shape ()
  (kind keyword)
  (:tag kind))

(schema-protocol:defschema circ (shape)
  (kind (eql :circ) :default :circ)
  (r number))

(schema-protocol:defschema rect (shape)
  (kind (eql :rect) :default :rect)
  (w number))

(defstruct (catalog-case (:constructor make-catalog-case))
  id
  schema
  instance
  (formats '(:json :xsd :avro :arrow))
  (instance-formats '(:json :avro))
  (parse-formats '(:json :xsd :avro)))

(defun %ht (&rest plist)
  (let ((ht (make-hash-table :test #'equal)))
    (loop for (k v) on plist by #'cddr
          do (setf (gethash k ht) v))
    ht))

(defun catalog ()
  "Closed corpus of Avro/XSD-safe names (no hyphens, no `%`)."
  (list
   (make-catalog-case
    :id "person"
    :schema 'person
    :instance (%ht "name" "Ada"
                   "age" 36
                   "home" (%ht "city" "London")
                   "tags" #("lisp" "clos")))
   (make-catalog-case
    :id "note"
    :schema 'note
    :instance (%ht "title" "hi" "body" :null))
   (make-catalog-case
    :id "palette"
    :schema 'palette
    :instance (%ht "color" "red" "note" :null))
   (make-catalog-case
    :id "shape"
    :schema 'shape
    :instance (%ht "kind" "circ" "r" 1.5)
    :instance-formats '(:json)
    ;; Avro emit is a union of records — parse-schema has no wrapper class.
    :parse-formats '(:json :xsd)
    :formats '(:json :xsd :avro :arrow))))
