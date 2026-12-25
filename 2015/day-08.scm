; Copyright (c) 2026 gh-nate
; SPDX-License-Identifier: MIT

(import (chicken io) (chicken process-context) (scheme process-context))

;

(define args (command-line-arguments))
(define nargs (length args))
(unless
  (= nargs 1)
  (print (string-append "usage: csi -s " (program-name) " filepath"))
  (exit #f))

;

(define (do-p1 s)
  (let* ((k 0)
         (l 0)
         (m 0)
         (slen (string-length s))
         (j (sub1 slen))
         (p #\null)
         (c #\null))
    (let loop ((i 1))
      (when (< i j)
            (set! l (sub1 i))
            (set! p (string-ref s l))
            (set! c (string-ref s i))
            (let ((is-c-x? (char=? c #\x)))
              (when (and (not (= k l))
                         (char=? p #\\)
                         (or (char=? c #\\) (char=? c #\") is-c-x?))
                    (set! m (- m (if is-c-x? 3 1)))
                    (set! k i)))
            (set! m (add1 m))
            (loop (add1 i))))
    (- slen m)))

;

(define (do-p2 s)
  (let ((m 2) (slen (string-length s)))
    (let loop ((i 0))
      (when (< i slen)
            (case (string-ref s i)
              ((#\\) (set! m (add1 m)))
              ((#\") (set! m (add1 m))))
            (set! m (add1 m))
            (loop (add1 i))))
    (- m slen)))

;

(let ((p1 0) (p2 0))
  (for-each
    (lambda (line)
      (set! p1 (+ p1 (do-p1 line)))
      (set! p2 (+ p2 (do-p2 line))))
    (call-with-input-file (car args) (lambda (port) (read-lines port))))
  (print "Part 1: " p1)
  (print "Part 2: " p2))
