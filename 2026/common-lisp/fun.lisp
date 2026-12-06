

(defpackage :fun
  (:use :cl))

(in-package :fun)


(ql:quickload :uiop)
;; read lines from 

;; input is dirty
(defun read-file (name)
  (let ((lines (uiop:read-file-lines name)))
    (remove-if (lambda (line) (zerop (length line)))
               lines)))
(defstruct grid
  (width 0 :type integer)
  (height 0 :type integer)
  (data nil :type (simple-array)))

(defun make-arr2d(x y)
  (let ((arr (make-array (+ y 1) :initial-element nil)))
    (loop for iy from 1 to y do
      (setf (aref arr iy) (make-array (+ x 1) :initial-element nil)))
    ;; (loop for ix from 1 to x do 
    ;;   (loop for iy from 1 to y do 
    ;;     (let ((yarr (aref arr iy)))
    ;;       (setf (aref yarr ix) (list ix iy)))))
    arr))

(defun arr2d-set(arr x y v)
  (setf (aref (aref arr y) x) v))

(defun arr2d-get(arr x y)
  (aref (aref arr y) x))
  


(defun grid-from(xs) 
  (let* ((size (length xs))
         (arr (make-arr2d size size))
         (grid (make-grid :width size :height size :data arr)))
    (let ((y 0)(x 0))
      (loop for str in xs do 
        (incf y)
        (setq x 0)
        (loop for ch across str do
          (incf x)
          (arr2d-set arr x y ch)))
      grid)))

(defun grid-get (g x y)
  (eq 'grid (type-of g))
  (arr2d-get (grid-data g) x y))

(defun grid-set(g x y v)
  (assert (eq 'grid (type-of g)))
  (arr2d-set (grid-data g) x y v))

(defun show-grid(g)
  (assert (eq 'grid (type-of g)))
  (let ((wid (grid-width g))
        (hgt (grid-height g)))    
    (loop for y from 1 to hgt do 
      (loop for x from 1 to wid do 
        (format t "~a" (grid-get g x y)))
      (format t "~%"))))

;; check input & example grids were correctly loaded
;; --- that worked great --- t is shortform for *standard-output*
(defun check1 ()
  (with-open-file (stream "../check-input.txt" :direction :output :if-exists :supersede)
    (let ((*standard-output* stream))
      (show-grid (test))))
  (with-open-file (stream "../check-example.txt" :direction :output :if-exists :supersede)
    (let ((*standard-output* stream))
      (show-grid (test2))))
)


    



;; (defun grid-from-string-list (xs)
;;   (let ((len (length xs)))
;;     (format t "expected square grid of size ~a ~%" len)
;;     (loop for x in xs do 
;;       (assert (= len (length x))))
;;     ;; 
;;     (let* ((x 1)
;;            (y 0)
;;            (data (let ((rows (make-array (+ len 1) :initial-element nil)))
;;                    (loop for i from 1 to len do 
;;                      (setf (aref rows i) (make-array (+ len 1) :initial-element #\.)))))
;;            (grid (make-grid :width len :height len :data data)))
;;       (incf y)
;;       (let ((row (aref data y)))
;;         (setq x 1)
;;       (loop for str in xs do
;;         (loop for ch across str do 
;;           (setf (aref row x) ch)
;;           (incf x))))
;;       grid)))


(defun test ()  (grid-from (read-file "../input.txt")))
(defun test2 () (grid-from (read-file "../example.txt")))


            
