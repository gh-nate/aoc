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

(let ((wp 0) (rb 0))
  (for-each
    (lambda (ln)
      (let* ((ls (map string->number (string-split ln "x")))
             (l (car ls))
             (w (list-ref ls 1))
             (h (list-ref ls 2))
             (lw (* l w))
             (wh (* w h))
             (hl (* h l))
             (l2 (* l 2))
             (w2 (* w 2))
             (h2 (* h 2)))
        (set! wp (+ wp (* 2 lw) (* 2 wh) (* 2 hl) (min lw wh hl)))
        (set! rb (+ rb (min (+ l2 w2) (+ w2 h2) (+ h2 l2)) (* lw h)))))
    (call-with-input-file (car args) (lambda (port) (read-lines port))))
  (print "Part 1: " wp)
  (print "Part 2: " rb))
