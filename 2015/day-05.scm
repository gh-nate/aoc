; Copyright (c) 2026 gh-nate
; SPDX-License-Identifier: MIT

(import
  (chicken io)
  (chicken process-context)
  (chicken string)
  (scheme base)
  (scheme process-context)
  (srfi 69))

;

(define args (command-line-arguments))
(define nargs (length args))
(unless
  (= nargs 1)
  (print (string-append "usage: csi -s " (program-name) " filepath"))
  (exit #f))

;

(define (is-nice-part-1? s)
  (let ((vowels 0) (has-twin? #f) (eww? #f) (p #\null))
    (string-for-each
      (lambda (c)
        (if (or (char=? c #\a)
                (char=? c #\e)
                (char=? c #\i)
                (char=? c #\o)
                (char=? c #\u))
          (set! vowels (add1 vowels)))
        (if (char=? p c) (set! has-twin? #t))
        (let ((pair (string p c)))
          (if (or (string=? pair "ab")
                  (string=? pair "cd")
                  (string=? pair "pq")
                  (string=? pair "xy"))
            (set! eww? #t)))
        (set! p c))
      s)
    (and (> vowels 2) has-twin? (not eww?))))

(define (is-nice-part-2? s)
  (let* ((has-non-overlapping-pair? #f)
         (has-sandwich? #f)
         (h (make-hash-table))
         (n (string-length s))
         (k (sub1 n))
         (l (sub1 k)))
    (let loop ((i 0))
      (when (< i k)
            (let* ((c (string-ref s i))
                   (j (add1 i))
                   (pair (string c (string-ref s j))))
              (if (and (hash-table-exists? h pair)
                       (not (= (hash-table-ref h pair) i)))
                (set! has-non-overlapping-pair? #t))
              (hash-table-set! h pair j)
              (if (and (< i l) (char=? c (string-ref s (add1 j))))
                (set! has-sandwich? #t))
              (loop j))))
    (and has-non-overlapping-pair? has-sandwich?)))

;

(let ((i 0) (j 0))
  (for-each
    (lambda (ln)
      (if (is-nice-part-1? ln) (set! i (add1 i)))
      (if (is-nice-part-2? ln) (set! j (add1 j))))
    (call-with-input-file (car args) (lambda (port) (read-lines port))))
  (print "Part 1: " i)
  (print "Part 2: " j))
