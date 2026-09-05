(in-package #:schema-parity)

(define-condition schema-parity-error (error)
  ((message :initarg :message :reader schema-parity-error-message :initform nil))
  (:report (lambda (c s)
             (format s "schema-parity error~@[: ~A~]" (schema-parity-error-message c)))))

(define-condition schema-parity-peer-error (schema-parity-error)
  ((kind :initarg :kind :reader schema-parity-peer-error-kind :initform nil)
   (cmd :initarg :cmd :reader schema-parity-peer-error-cmd :initform nil)
   (stdout :initarg :stdout :reader schema-parity-peer-error-stdout :initform nil)
   (stderr :initarg :stderr :reader schema-parity-peer-error-stderr :initform nil))
  (:report (lambda (c s)
             (format s "schema-parity peer ~A failed~@[: ~A~]~%~
                        cmd: ~S~%stdout:~%~A~%stderr:~%~A"
                     (schema-parity-peer-error-kind c)
                     (schema-parity-error-message c)
                     (schema-parity-peer-error-cmd c)
                     (or (schema-parity-peer-error-stdout c) "")
                     (or (schema-parity-peer-error-stderr c) "")))))
