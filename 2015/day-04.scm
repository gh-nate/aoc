; Copyright (c) 2026 gh-nate
; SPDX-License-Identifier: MIT

(import
  (chicken io)
  (chicken process-context)
  (chicken string)
  (scheme base)
  (scheme process-context)
  (simple-md5))

;

(define args (command-line-arguments))
(define nargs (length args))
(unless
  (= nargs 1)
  (print (string-append "usage: csi -s " (program-name) " input"))
  (exit #f))

;

(define (mine secret-key prefix n)
  (if (substring=? prefix (string->md5sum (conc secret-key n)))
    n
    (mine secret-key prefix (add1 n))))

(let ((secret-key (car args)))
  (print "Part 1: " (mine secret-key "00000" 1))
  (print "Part 2: " (mine secret-key "000000" 1)))
