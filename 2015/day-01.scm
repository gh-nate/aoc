; Copyright (c) 2026 gh-nate
; SPDX-License-Identifier: MIT

(import (chicken process-context) (scheme base) (scheme process-context))

;

(define args (command-line-arguments))
(define nargs (length args))
(unless
  (= nargs 1)
  (print (string-append "usage: csi -s " (program-name) " filepath"))
  (exit #f))

;

(let ((basement-at-position 0) (current-floor 0) (position 0))
  (string-for-each
    (lambda (c)
      (set! position (add1 position))
      (set! current-floor ((case c ((#\() add1) ((#\)) sub1)) current-floor))
      (if (and (= current-floor -1) (zero? basement-at-position))
        (set! basement-at-position position)))
    (call-with-input-file (car args) (lambda (port) (read-string #f port))))
  (print "Part 1: " current-floor)
  (print "Part 2: " basement-at-position))
