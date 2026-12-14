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

(define (pqrs instruction)
  (let ((parts (string-split instruction)) (delim ","))
    (define t (if (= (length parts) 5) 2 1))
    (let ((pq (string-split (list-ref parts t) delim))
          (rs (string-split (list-ref parts (+ 2 t)) delim)))
      (values
        (string->number (car pq))
        (string->number (cadr pq))
        (string->number (car rs))
        (string->number (cadr rs))))))

;

(define instructions
  (call-with-input-file (car args) (lambda (port) (read-lines port))))

;

(define dimension 1000)
(define grid (make-vector dimension))
(let loop ((i 0))
  (when (< i dimension)
    (vector-set! grid i (make-vector dimension 0))
    (loop (add1 i))))

;

(define (process fn nxn l)
  (for-each
    (lambda (instruction)
      (let-values
        (((p q r s) (pqrs instruction)))
        (let loop ((i p))
          (when (<= i r)
                (let ((row (vector-ref nxn i)))
                  (let pool ((j q))
                    (when (<= j s)
                          (vector-set!
                            row
                            j
                            (fn (vector-ref row j) instruction))
                          (pool (add1 j)))))
                (loop (add1 i))))))
    l))

;

(define (lit nxn)
  (let ((sum 0))
    (vector-for-each
      (lambda (row)
        (vector-for-each (lambda (column) (set! sum (+ sum column))) row))
      nxn)
    sum))

;

(define toggle "toggle")
(define turn-off "turn off")
(define turn-on "turn on")

;

(process
  (lambda (v instruction)
    (cond ((substring=? toggle instruction) (case v ((0) 1) ((1) 0)))
          ((substring=? turn-off instruction) 0)
          ((substring=? turn-on instruction) 1)))
  grid
  instructions)

(print "Part 1: " (lit grid))

;

(vector-for-each (lambda (row) (vector-fill! row 0)) grid)

;

(process
  (lambda (v instruction)
    (cond ((substring=? toggle instruction) (+ 2 v))
          ((substring=? turn-off instruction) (if (positive? v) (sub1 v) 0))
          ((substring=? turn-on instruction) (add1 v))))
  grid
  instructions)

(print "Part 2: " (lit grid))
