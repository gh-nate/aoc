; Copyright (c) 2026 gh-nate
; SPDX-License-Identifier: MIT

(import
  (chicken bitwise)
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

(define-record-type <gate>
  (make-gate p op q r)
  gate?
  (p gate-p set-gate-p!)
  (op gate-op)
  (q gate-q set-gate-q!)
  (r gate-r))

;

(define (maybe-number s) (let ((maybe (string->number s))) (if maybe maybe s)))

;

(define (gates-wires)
  (let ((gates '()) (wires (make-hash-table)))
    (for-each
      (lambda (ln)
        (let ((parts (string-split ln)))
          (case (length parts)
            ((5)
             (set! gates
               (cons (make-gate
                       (maybe-number (car parts))
                       (string->symbol (list-ref parts 1))
                       (maybe-number (list-ref parts 2))
                       (list-ref parts 4))
                     gates)))
            ((4)
             (set! gates
               (cons (make-gate
                       #f
                       'NOT
                       (maybe-number (list-ref parts 1))
                       (list-ref parts 3))
                     gates)))
            ((3)
             (hash-table-set!
               wires
               (list-ref parts 2)
               (maybe-number (car parts)))))))
      (call-with-input-file (car args) (lambda (port) (read-lines port))))
    (values gates wires)))

;

(define (assemble gates wires)
  (let loop ()
    (unless
      (number? (hash-table-ref wires "a"))
      (hash-table-for-each
        wires
        (lambda (k v)
          (hash-table-for-each
            wires
            (lambda (z x)
              (if (and (string? x) (string=? x k))
                (hash-table-set! wires z v))))
          (for-each
            (lambda (gate)
              (let ((p (gate-p gate)) (q (gate-q gate)))
                (if (and (string? p) (string=? p k)) (set-gate-p! gate v))
                (if (and (string? q) (string=? q k)) (set-gate-q! gate v))))
            gates)))
      (for-each
        (lambda (gate)
          (let ((p (gate-p gate)) (op (gate-op gate)) (q (gate-q gate)))
            (cond ((and (symbol=? op 'NOT) (number? q))
                   (hash-table-set! wires (gate-r gate) (bitwise-not q)))
                  ((and (symbol=? op 'AND) (number? p) (number? q))
                   (hash-table-set! wires (gate-r gate) (bitwise-and p q)))
                  ((and (symbol=? op 'OR) (number? p) (number? q))
                   (hash-table-set! wires (gate-r gate) (bitwise-ior p q)))
                  ((and (symbol=? op 'LSHIFT) (number? p))
                   (hash-table-set!
                     wires
                     (gate-r gate)
                     (arithmetic-shift p (gate-q gate))))
                  ((and (symbol=? op 'RSHIFT) (number? p))
                   (hash-table-set!
                     wires
                     (gate-r gate)
                     (arithmetic-shift p (- 0 (gate-q gate))))))))
        gates)
      (loop)))
  (hash-table-ref wires "a"))

;

(define a (call-with-values gates-wires assemble))

(print "Part 1: " a)

(let-values
  (((gates wires) (gates-wires)))
  (hash-table-set! wires "b" a)
  (print "Part 2: " (assemble gates wires)))
