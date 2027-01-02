(define (sqrt x)
	(sqrt-iter 1.0 x))
(define (sqrt-iter guess x)
	(if (good-enough? guess x)
	    guess
	  (sqrt-iter (improve guess x) x)))
(define (improve guess x)
	(average guess (/ x guess)))
(define (average x y)
	(/ (+ x y) 2))
(define (good-enough? guess x)
	(< (abs (- (square guess) x)) tolerance))


(define (p) (p))
(define (test x y)
	(if (= x 0) 0 y))

normal order:
(test 0 (p)) => (if (= x 0) 0 (p)) => 0
applicative order:
(test 0 (p)) => (test 0 ((p))) => (test 0 (((p)))) => ...


(define (gcd a b)
	(if (= b 0)
	    a
	  (gcd b (remainder a b))))

the rule of `if' evaluation: evaluate predicate first, then choose the corresponding clause

normal order:
(gcd 206 40)
=> (if (= 40 0)
       206
     (gcd 40 (remainder 206 40)))
=> (gcd 40 (remainder 206 40)) 
=> (if (= (remainder 206 40) 0)
       40
     (gcd (remainder 206 40) (remainder 40 (remainder 206 40))))
=> (gcd (remainder 206 40) (remainder 40 (remainder 206 40))) ;; 0 + 1 = 1
=> (if (= (remainder 40 (remainder 206 40)) 0)
       (remainder 206 40)
     (gcd (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))))
=> (gcd (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))) ;; 1 + 2 = 3
=> (if (= (remainder (remainder 206 40) (remainder 40 (remainder 206 40))) 0)
       (remainder 40 (remainder 206 40))
     (gcd (remainder (remainder 206 40) (remainder 40 (remainder 206 40))) (remainder (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40))))))
;; => (remainder (remainder 206 40) (remainder 40 (remainder 206 40))) = (remainder 6 4) = 2 ;; 3 + 4 = 7
=> (gcd (remainder (remainder 206 40) (remainder 40 (remainder 206 40))) (remainder (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))))
=> (if (= (remainder (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))) 0)
       (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))
     (gcd (remainder (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))) (remainder (remainder (remainder 206 40) (remainder 40 (remainder 206 40))) (remainder (remainder 40 (remainder 206 40)) (remainder (remainder 206 40) (remainder 40 (remainder 206 40)))))))
;; => (remainder 4 2) = 0 ;; 7 + 7 = 14
=> (remainder (remainder 206 40) (remainder 40 (remainder 206 40))) ;; 14 + 4 = 18
;; (remainder 6 4) = 2


applicative order:
(gcd 206 40)
=> (if (= 40 0)
       206
     (gcd 40 (remainder 206 40)))
=> (gcd 40 (remainder 206 40)) => (gcd 40 6) ;; 0 + 1 = 1
=> (if (= 6 0)
       40
     (gcd 6 (remainder 40 6)))
=> (gcd 6 (remainder 40 6)) => (gcd 6 4) ;; 1 + 1 = 2
=> (if (= 4 0)
       6
     (gcd 4 (remainder 6 4)))
=> (gcd 4 (remainder 6 4)) => (gcd 4 2) ;; 2 + 1 = 3
=> (if (= 2 0)
       4
     (gcd 2 (remainder 4 2)))
=> (gcd 2 (remainder 4 2)) => (gcd 2 0) ;; 3 + 1 = 4
=> (gcd 2 0)

n => prime
a any positive number but <n
a^n===a mod n

n => 7
a = 4
4^7 4

(define (smallest-divisor n) (find-divisor n 2))
(define (find-divisor n test-divisor)
	(cond ( (> (square test-divisor) n) n)
	      ( (divides? test-divisor n) test-divisor)
	      (else (find-divisor n (+ test-divisor 1)))))
(define (divides? a b) (= (remainder b a) 0))

(define (prime? n)
	(= n (smallest-divisor n)))

(define (expmod base exp m)
	(cond ( (= exp 0) 1 )
	      ( (even? exp)
		(remainder
		 (square (expmod base (/ exp 2) m))
		 m))
	      (else
	       (remainder
		(* base (expmod base (- exp 1) m))
		m))))
(define (fermat-test n)
	(define (try-it a)
		(= (expmod a n n) a))
	(try-it (+ 1 (random (- n 1)))))
(define (fast-prime? n times)
	(cond ( (= times 0) true )
	      ( (fermat-test n) (fast-prime? n (- times 1)) )
	      ( else false)))

(define (timed-prime-test n)
	(newline)
	(display n)
	(start-prime-test n (runtime)))
(define (start-prime-test n start-time)
	(if (prime? n)
	    (report-prime (- (runtime) start-time))))
(define (report-prime elapsed-time)
	(display " *** ")
	(display elapsed-time))

(define (check-consecutive x)    
	(if (and (prime? x)      
		 (prime? (+ x 2))
		 (prime? (+ x 4))
		 )               
	    true
	  false))               

(define (search-for-primes a b)
	(if (even? a) (+ a 1) )
	(cond ( (prime? a) (display a) )
	      ( else (search-for-primes (+ a 2) b ))))

(define (next x)
	(if (= x 2) 3 (+ x 2)))
(define (smallest-divisor n) (find-divisor n (next n)))

(define (sum term a next b)
	(define (iter a result)
		(if (> a b)
		    result
		  (iter (next a) (+ result (term a)))))
	(iter a 0))

;; (f(a + dx/2) + f(a + dx + dx/2) + f(a + 2dx + dx/2) ... ) * dx
(define (integral f a b dx)
	(define (add-dx x)
		(+ x dx))
	(* (sum f (+ a (/ dx 2.0)) add-dx b) dx))

(define (sum term a next b)
	(if (> a b)
	    0
	  (+ (term a)
	     (sum term (next a) next b))))
;; h/3(y0 + 4y1 + 2y2 + ... 2yn-2 + 4yn-1 + yn) h = (b-a)/n
;; 2y1 + 2y2 ...
;; 2y1 + 2y3 ...
;; + y0 + yn
;; sum = f(a) + f(b) + (odd? 4 2)f(a + counter * h)
(define (simpson f a b n)
	(define (simpson-next x) (+ x (/ (- b a) n)))
	(define (simpson-next-odd x) (+ x (* (/ (- b a) n) 2)))
	(* (+ (f a) (f b)
	      (* 2 (sum f (+ a (/ (- b a) n)) simpson-next (- b (/ (- b a) n))))
	      (* 2 (sum f (+ a (/ (- b a) n)) simpson-next-odd (- b (/ (- b a) n)))))
	   (/ (/ (- b a) n) 3.0)
	   ))

(define (cube x) (* x x x))

(define (product term a next b)
	(if (> a b)
	    1
	  (* (term a)
	     (product term (next a) next b))))
(define (product term a next b)
	(define (iter a result)
		(if (> a b)
		    result
		  (iter (next a) (* result (term a)))))
	(iter a 1))


;; n n-1 n-2 ... 1
(define (factorial n)
	(define (identity x) x)
	(define (factorial-next x) (+ x 1))
	(product identity 1 factorial-next n))

(define (wallis n)
	(define (wallis-term x) (/ x (+ x 1)))
	(define (wallis-term-adj x) (/ 1 (wallis-term x)))
	(define (wallis-next x) (+ x 2.0))
	(* (product wallis-term 2 wallis-next n)
	   (product wallis-term-adj 3 wallis-next n)
	   4))

(define (accumulate combinator null-value term a next b)
	(if (> a b)
	    null-value
	  (combinator (term a) (accumulate combinator null-value term (next a) next b))))
(define (accumulate combinator null-value term a next b)
	(define (iter a result)
		(if (> a b)
		    result
		  (iter (next a) (combinator result (term a)))))
	(iter a null-value))
(define (sum term a next b)
	(accumulate + 0 term a next b))
(define (product term a next b)
	(accumulate * 1 term a next b))
(define (filtered-accumulate combinator null-value term a next b filter)
	(if (filter a b)
	    null-value
	    (combinator (term a) (filtered-accumulate combinator null-value term (next a) next b filter))))
(define (accumulate combinator null-value term a next b)
	(filtered-accumulate combinator null-value term a next b >))
(define (filtered-accumulate combinator null-value term a next b filter)
	(define (iter a result)
		(if (> a b)
		    result
		  (if (filter a)
		      (iter (next a) (combinator result (term a)))
		      (iter (next a) result))))
	(iter a null-value))
(define (sum-fo-primes a b)
	(define (inc x) (+ x 1))
	(filtered-accumulate + 0 square a inc b prime?))

(define (gcd a b)
	(if (= b 0)
	    a
	  (gcd b (remainder a b))))
(define (identify x) x)
(define (weird-sum n)
	(define (weird-condition x)
		(= (gcd x n) 1))
	(filtered-accumulate + 0 identify 1 inc n weird-condition))

;; f(x, y) = x(1 + xy)^2 + y(1-y) + (1 + xy)(1 - y)
a = 1 + xy
b = 1 - y
f(x, y) = xa^2 + yb + ab
(define (f x y)
	(define (f-helper a b)
		(+ (* x (square a))
		   (* y b)
		   (* a b)))
	(f-helper (+ 1 (* x y)) (- 1 y)))
;; lambda
(define (f x y)
	((lambda (a b)
	   (+ (* x (square a))
	      (* y b)
	      (* a b))))
	(+ 1 (* x y))
	(- 1 y))
(define (f x y)
	(let ((a (+ 1 (* x y)))
	      (b (- 1 y)))
	  (+ (* x (square a))
	     (* y b)
	     (* a b))))

(define (close-enough? a b) (< (abs (- a b)) 0.001))
(define (negative? x) (< x 0))
(define (positive? x) (> x 0))
(define (average x y) (/ (+ x y) 2))
(define (search f neg-point pos-point)
	(let ((midpoint (average neg-point pos-point)))
	  (if (close-enough? neg-point pos-point) 
	      midpoint
	    (let ((test-value (f midpoint)))
	      (cond ((positive? test-value)
		     (search f neg-point midpoint))
		    ((negative? test-value)
		     (search f midpoint pos-point))
		    (else midpoint))))))

(define (half-interval-method f a b)
	(let ( (a-value (f a))
	       (b-value (f b)) )
	  (cond ( (and (negative? a-value) (positive? b-value)) (search f a b) )
		( (and (negative? b-value) (positive? a-value)) (search f b a) )
		(else
		 (error "Values are not of opposite sign" a b)))))

(define tolerance 0.00001)
(define (fixed-point f first-guess)
	(define (close-enough? v1 v2)
		(< (abs (- v1 v2)) tolerance))
	(define (try guess)
		(display "Try ")
		(display guess)
		(newline)
		(let ( (next (f guess)) )
		  (if (close-enough? guess next)
		      next
		    (try next))))
	(try first-guess))
(define (sqrt x)
	(fixed-point (lambda (y) (average y (/ x y))) 1.0))

(define tolerance 0.001)
(define (phi guess) (fixed-point (lambda (y) (+ 1 (/ 1.0 y))) guess))

;; self-power
(fixed-point (lambda (x) (/ (log 1000) (log x))) 2.0)
(fixed-point (lambda (x) (average x (/ (log 1000) (log x)))) 2.0)

;; (cont-frac (lambda (i) 1.0) (lambda (i) 1.0) k)
;; f(th) = n_th / (d_th + f(th+1)) 
(define (cont-frac n d k)
	(define (cont-frac-recur n d k th)
		(if (= k th)
		    (/ (n th) (d th))
		  (/ (n th) (+ (d th) (cont-frac-recur n d k (+ th 1))))))
	(cont-frac-recur n d k 1))

(define (cont-frac n d k)
k	(define (cont-frac-iter n d k result)
		(let ( (inter (/ (n k) (+ (d k) result))) )
		  (if (< k 1)
		      result
		    (cont-frac-iter n d (- k 1) inter))))
	(cont-frac-iter n d k 0))

(cont-frac (lambda (i) 1.0) (lambda (n) (if (= (remainder n 3) 2) (* (/ (+ n 1) 3) 2) 1)) 6)
((lambda (n) (if (= (remainder n 3) 2) (* (/ (+ n 1) 3) 2) 1)) 6)
;; D2: 2 -> 2 0
;; D5: 5 -> 4 1 
;; D8: 8 -> 6 2 
;; D11: 11 -> 8 3
;; order + 3, but number + 2

;; 2 5 8 11 14 17 20 3n-1 (if (= (remainder n 3) 2) (/ (+ n 1) 3) 1)
;; 2 4 6 8  10 12 14 2n

(define (tan-cf x k)
	(let ( (square-of-x (square x)) )
	  (/ (cont-frac (lambda (n) (- square-of-x)) (lambda (n) (- (* 2 n) 1)) k) (- x))))
(define (square x) (* x x))
(define (expt b n) (fast-expt b n 1))
(define (fast-expt b n a)
	(cond ( (= n 0) a)
	      ( (= (remainder n 2) 0) (fast-expt (square b) (/ n 2) a) )
	      ( else (fast-expt b (- n 1) (* a b)) )))
;; (tan-cf (/ (pi) 3) k)

(define (average-damp f)
	(lambda (x) (average x (f x))))
(define (sqrt x)
	(fixed-point (average-damp (lambda (y) (/ x y))) 1.0))
(define dx 0.000000001)
(define (deriv g)
	(lambda (x) (/ (- (g (+ x dx)) (g x)) dx)))
(define (newton-transform g)
	(lambda (x) (- x (/ (g x) ((deriv g) x)))))
(define (newtons-method g guess)
	(fixed-point (newton-transform g) guess))
(define (sqrt x)
	(newtons-method
	 (lambda (y) (- (square y) x)) 1.0))

(define (fixed-point-of-transform g transform guess)
	(fixed-point (transform g) guess))
(define (sqrt x)
	(fixed-point-of-transform
	 (lambda (y) (/ x y)) average-damp 1.0))
(define (sqrt x)
	(fixed-point-of-transform
	 (lambda (y) (- (square y) x)) newton-transform 1.0))

(newtons-method (cubic a b c) 1)
(define (cubic a b c)
	(lambda (x) (+ (* x x x)
	   (* a x x)
	   (* b 1 x)
	   (* 1 1 c))))

;;(p one-argu)
(define (double p)
	(lambda (i) (p (p i))))

(((double (double double)) inc) 5)

first try:
g = (double double) = (lambda (f)(double (double f)));; so f is a high-order func, it accept one f and return a f
(double g) ;; also a high order func, accepting one and return one
g(add4) ;; g(inc) = (double (double inc)) = +4
=> (double add8) = add16

again:
g = (double double) ;; semantic: g(f) = h, h(inc) = 
(((double (lambda (i) (double (double i)))) inc) 5)
(double (lambda (i) (double (double i)))) = (lambda (j) ((lambda (i) (double (double i))) ((lambda (i) (double (double i))) j)))
((double (lambda (i) (double (double i)))) inc)
= ((lambda (j) ((lambda (i) (double (double i))) ((lambda (i) (double (double i))) j))) inc)
= ((lambda (i) (double (double i))) ((lambda (i) (double (double i))) inc))
= ((lambda (i) (double (double i))) add4)
= (add 16)

(define (compose f g)
	(lambda (x) (f (g x))))
((compose square inc) 6)

(define (repeated f n)
	(define (iter f n result)
		(if (< n 1)
		    result
		  (iter f (- n 1) (f result))))
	(lambda (x) (iter f n x)))
(define (repeated f n)
	(if (= n 1)
	    f
	  (compose f (repeated f (- n 1)))))
((repeated square 1) 5) ;; 625 = 25^2

(define dx 0.00000001)
(define (smooth f)
	(lambda (x)
	  (/ (+ (f (- x dx))
		(f x)
		(f (+ x dx)))
	     3)))
((repeated smooth) f)
((repeated average-damp 1) )
(define (root-nth x n)
	(define (number-of-damp n ret)
		(if (< n (expt 2 ret))
		    (- ret 1)
		  (number-of-damp n (+ ret 1))))
	(define (damp-times n) (number-of-damp n 0))
	(fixed-point ((repeated average-damp (damp-times n)) (lambda (y) (/ x (expt y (- n 1))))) 1.0))

nth  =>   number-of-damp
2    3  => 1
4 ...7  => 2
8 ...15 => 3
16...31 => 4
32
2^n -> 2^(n+1) - 1   :=> n

(define (iterative-improve good-enough? improve)
	(lambda (arg1 arg2) 
	  (if (good-enough? arg1 arg2) 
	      arg1 
	    ((iterative-improve good-enough? improve) (improve arg1 arg2) arg2))))
;; (define (sqrt x) ((iterative-improve good-enough? improve) 1.0 x))
(define (close-enough? test f)
	(< (abs (- test (f test))) tolerance))
(define (improve test f)
	(f test))
(define (fixed-point guess f)
	((iterative-improve close-enough? improve) guess f))
;; (define (phi guess) (fixed-point guess (lambda (y) (+ 1 (/ 1.0 y)))))
(fixed-point 1.0 (lambda (y) (+ 1 (/ 1.0 y))))
(fixed-point 2.0 (lambda (y) (+ 1 (/ 1.0 y))))
(fixed-point 1.5 (lambda (y) (+ 1 (/ 1.0 y))))
... 

(define (iterative-improve good-enough? improve)
	(lambda (guess)
	  (if (good-enough? guess)
	      guess
	    ((iterative-improve good-enough? improve) (improve guess)))))
(define (sqrt x)
	(define (average x y)
		(/ (+ x y) 2))
	(define (good-enough? guess)
		(< (abs (- (square guess) x)) tolerance))
	(define (improve guess)
		(average guess (/ x guess)))
	((iterative-improve good-enough? improve) 1.0))

(define (fixed-point f guess)
	(define (close-enough? guess)
		(< (abs (- guess (f guess))) tolerance))
	(define (improve guess)
		(f guess))
	((iterative-improve close-enough? improve) guess))
(fixed-point (lambda (y) (+ 1 (/ 1.0 y))) 1.0)
