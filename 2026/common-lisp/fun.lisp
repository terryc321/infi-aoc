

(defpackage :fun
  (:use :cl))

(in-package :fun)


(ql:quickload :uiop)
;; read lines from 

(declaim (optimize (debug 3)))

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
  (assert (grid-p g))
  (let ((wid (grid-width g))
        (hgt (grid-height g)))    
    (loop for y from 1 to hgt do 
      (loop for x from 1 to wid do 
        (format t "~a" (grid-get g x y)))
      (format t "~%"))))

(defun deep-copy-grid(g)
  (assert (grid-p g))
  (let* ((wid (grid-width g))
         (hgt (grid-height g))
         (g2 (make-grid :width wid :height hgt :data (make-arr2d wid hgt))))
    (loop for y from 1 to hgt do 
      (loop for x from 1 to wid do 
        (grid-set g2 x y (grid-get g x y) )))
    g2))

;;=== read 
(defun input-grid ()  (grid-from (read-file "../input.txt")))
(defun example-grid () (grid-from (read-file "../example.txt")))


;; check input & example grids were correctly loaded
;; --- that worked great --- t is shortform for *standard-output*
(defun check1 ()
  (with-open-file (stream "../check-input.txt" :direction :output :if-exists :supersede)
    (let ((*standard-output* stream))
      (show-grid (input-grid))))
  (with-open-file (stream "../check-example.txt" :direction :output :if-exists :supersede)
    (let ((*standard-output* stream))
      (show-grid (example-grid))))
)

(defun check2 () ;; grid copy alteration works without mutating original
  (let* ((gorig (example-grid))
         (gcopy (deep-copy-grid gorig)))
    (grid-set gcopy 1 1 #\?)    
    (assert (equalp (grid-get gorig 1 1) #\/))
    (assert (equalp (grid-get gcopy 1 1) #\?)))
  (let* ((gorig2 (input-grid))
         (gcopy2 (deep-copy-grid gorig2)))
    (grid-set gcopy2 1 1 #\?)    
    (assert (equalp (grid-get gorig2 1 1) #\\))
    (assert (equalp (grid-get gcopy2 1 1) #\?))))
   
;; status 
;; ====== ok passed reproduce text files input.txt example.txt with check- versions
;;        verified with wc word count and diff 
;; ====== ok passed grid copy & mutation tests =========


;; (1,1) is the playfield ...
(defstruct sno 
  (d 'right :type symbol) ;; direction
  (x 0 :type integer) ;; position 
  (y 1 :type integer) ;; 
  (e 0 :type integer) ;; energy
  (ls 1 :type integer) ;; left spin
  (rs 1 :type integer)) ;; right spin
  
(defun right-slant-mirror(g x y s)
  (let ((d (sno-d s)))
    ;; remove mirror
    (grid-set g x y #\.)
    (cond
      ((eq d 'right) (turn-left s));; change direction & remove mirror  ->/ : ^^
      ((eq d 'left) (turn-left s));; change direction & remove mirror /<-  : vv
      ((eq d 'up) (turn-right s)) ;; change direction & remove mirror  /^ : ==>
      ((eq d 'down) (turn-right s));; change direction & remove mirror v/  : <==
      (t (error "bad right-slant-mirror direction")))))


(defun left-slant-mirror(g x y s)
  (let ((d (sno-d s)))
    ;; remove mirror
    (grid-set g x y #\.)
    (cond
      ((eq d 'right) (turn-right s));; change direction & remove mirror  ->\ : vv
      ((eq d 'left) (turn-right s)) ;; change direction & remove mirror \<-  : ^^
      ((eq d 'up) (turn-left s)) ;; change direction & remove mirror  ^\ : <==
      ((eq d 'down) (turn-left s)) ;; change direction & remove mirror \v  : ==>
      (t (error "bad left-slant-mirror direction")))))

      

(defun turn-right (s)
  ;; change right-spin by 1
  (setf (sno-rs s) (+ 1 (mod (sno-rs s) 23)))
  (let ((d (sno-d s)))
    (cond
      ((eq d 'right) ;; => : vv 
       (setf (sno-d s) 'down))
      ((eq d 'left)  ;; <= : ^^
       (setf (sno-d s) 'up))
      ((eq d 'up)  ;;  ^^ : >>
       (setf (sno-d s) 'right))
      ((eq d 'down)  ;; vv : <<
       (setf (sno-d s) 'left))
       )))


(defun turn-left (s)
  ;; change left-spin by 1
  (setf (sno-ls s) (+ 1 (mod (sno-ls s) 23)))
  (let ((d (sno-d s)))
    (cond
      ((eq d 'right) ;; => : ^^ 
       (setf (sno-d s) 'up))
      ((eq d 'left)  ;; <= : vv
       (setf (sno-d s) 'down))
      ((eq d 'up)  ;;  ^^ : <<
       (setf (sno-d s) 'left))
      ((eq d 'down)  ;; vv : >>
       (setf (sno-d s) 'right))
       )))
  



(defun spinner(g s)
  (let ((x (sno-x s))
        (y (sno-y s))
        (ls (sno-ls s))
        (rs (sno-rs s)))
    ;; remove spinner
    (grid-set g x y #\.)
    ;; change direction 
    (cond 
      ((< ls rs) (turn-left s))
      ((> ls rs) (turn-right s))
      (t nil))
  t))


(defun move-up(s)
  (let ((y (sno-y s)))
    (cond 
      ((= y 1) (turn-right s))
      (t (decf (sno-y s))))))

(defun move-left(g s)
  (let* ((x (sno-x s))
         (y (sno-y s))
         (hgt (grid-height g))
         (hgt2 (progn (assert (evenp hgt))
               (/ hgt 2))))
    (cond 
      ((= x 1) (cond 
                 ((<= y hgt2) (turn-right s))
                 (t (turn-left s))))
      (t (decf (sno-x s))))))


(defun move-down(g s) 
  (let ((y (sno-y s))
        (hgt (grid-height g)))
    (cond 
      ((= y hgt) (turn-left s))
      (t (incf (sno-y s))))))



(defun move-right(g s) 
  (let ((x (sno-x s))        
        (wid (grid-width g)))
    (cond 
      ((= x wid) ;;(format t "particle leaves the box to right at ~a ~a~%" x y)
                 (throw 'leave-box s))
      (t (incf (sno-x s))))))


        


(defun sim (gorig s)
  (let* ((g (deep-copy-grid gorig))         
         (ch #\.))
    (catch 'out 
    (loop while t do 
      ;;(format t "~%")
      ;; step in direction == could end up off the board !
      (cond
        ((eq (sno-d s) 'right) (move-right g s))
        ((eq (sno-d s) 'left) (move-left g s))
        ((eq (sno-d s) 'up) (move-up s));;
        ((eq (sno-d s) 'down) (move-down g s))
        (t (error "bad direction")))
      ;; when snow still on the board ??
      ;; (when (and (<= (sno-x s) (grid-width g))
      ;;            (<= (sno-y s) (grid-height g))
      ;;            (>= (sno-x s) 1)
      ;;            (>= (sno-y s) 1))        
      ;; what is at x y 
      (setq ch (grid-get g (sno-x s) (sno-y s)))
      ;;(format t "BEFORE {~a} : ~%~a~%" ch s)
      (cond 
        ((char= ch #\/) (right-slant-mirror g (sno-x s) (sno-y s) s))
        ((char= ch #\\) (left-slant-mirror g (sno-x s) (sno-y s) s))
        ((char= ch #\.) nil)
        ((char= ch #\+) (spinner g s))
        (t (error "bad char")))
      ;;(format t "~a~%" s)
))))




(defun sim2 (gorig)
  (let ((s (make-sno)))
    ;; put snowball at (0,1) 
    ;; (setf (sno-x s) 0)
    ;; (setf (sno-d s) 'right)
    ;; (setf (sno-y s) 1)
    ;; ten loops 
    (format t "i(~a) : y(~a): l(~a) : r(~a) : e(~a)~%" 0 (- (sno-y s) 1) (sno-ls s) (sno-rs s) (sno-e s))
    (loop for i from 1 to 1e15 do 
      (setq s (catch 'leave-box
                (sim gorig s)))
      ;; change energy of particle
      ;; (e + l * r) % 94905947
      (setf (sno-e s) (mod (+ (sno-e s) (* (sno-ls s) (sno-rs s))) 94905947))
      (format t "i(~a) : y(~a): l(~a) : r(~a) : e(~a)~%" i (- (sno-y s) 1) (sno-ls s) (sno-rs s) (sno-e s))
      (setf (sno-x s) 0))))
      

(defun sim-example () (sim2 (example-grid)))
(defun sim-input () (sim2 (input-grid)))
(defun part1 () (sim-input))

;; now want to know energy after 1e15 iterations ????
;; == (expt 10 15)
;; == 1000000000000000
;; well , we arent going to brute force this are we ??? 
;; how is it expected to understand this ?? ./... PASS !!


(defun part2 ()
  (let ((gorig (input-grid))
        (s (make-sno)))
    ;; put snowball at (0,1) 
    ;; (setf (sno-x s) 0)
    ;; (setf (sno-d s) 'right)
    ;; (setf (sno-y s) 1)
    ;; ten loops 
    (format t "i(~a) : y(~a): l(~a) : r(~a) : e(~a)~%" 0 (- (sno-y s) 1) (sno-ls s) (sno-rs s) (sno-e s))
    (loop for i from 1 to 1000000000000000 do 
      (setq s (catch 'leave-box
                (sim gorig s)))
      ;; change energy of particle
      ;; (e + l * r) % 94905947
      (setf (sno-e s) (mod (+ (sno-e s) (* (sno-ls s) (sno-rs s))) 94905947))
      (format t "i(~a) : y(~a): l(~a) : r(~a) : e(~a)~%" i (- (sno-y s) 1) (sno-ls s) (sno-rs s) (sno-e s))
      (setf (sno-x s) 0))))
      

      
    
