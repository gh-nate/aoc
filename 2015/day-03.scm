; Copyright (c) 2026 gh-nate
; SPDX-License-Identifier: MIT

(import
  (chicken io)
  (chicken process-context)
  (chicken string)
  (scheme base)
  (scheme process-context))

;

(define args (command-line-arguments))
(define nargs (length args))
(unless
  (= nargs 1)
  (print (string-append "usage: csi -s " (program-name) " filepath"))
  (exit #f))

;

(let ((visited (list (cons 0 0))) (x 0) (y 0))
  (string-for-each
    (lambda (c)
      (case c
        ((#\^) (set! y (add1 y)))
        ((#\v) (set! y (sub1 y)))
        ((#\>) (set! x (add1 x)))
        ((#\<) (set! x (sub1 x))))
      (let ((point (cons x y)))
        (unless (member point visited) (set! visited (cons point visited)))))
    (call-with-input-file (car args) (lambda (port) (read-string #f port))))
  (print "Part 1: " (length visited)))

;

(let ((visited (list (cons 0 0))) (x 0) (y 0) (p 0) (q 0) (i 0))
  (string-for-each
    (lambda (c)
      (case c
        ((#\^) (if (even? i) (set! y (add1 y)) (set! q (add1 q))))
        ((#\v) (if (even? i) (set! y (sub1 y)) (set! q (sub1 q))))
        ((#\>) (if (even? i) (set! x (add1 x)) (set! p (add1 p))))
        ((#\<) (if (even? i) (set! x (sub1 x)) (set! p (sub1 p)))))
      (let ((point (if (even? i) (cons x y) (cons p q))))
        (unless (member point visited) (set! visited (cons point visited))))
      (set! i (add1 i)))
    (call-with-input-file (car args) (lambda (port) (read-string #f port))))
  (print "Part 2: " (length visited)))
