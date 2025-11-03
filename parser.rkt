#lang racket

;; Recursive descent parser for the assignment grammar
;; Grammar summary:
;;   program -> stmt-list EOF
;;   stmt-list -> stmt stmt-list | epsilon
;;   stmt -> if-stmt | while-stmt | assign-stmt | read-stmt | print-stmt | compound-stmt
;;   compound-stmt -> stmt {; stmt}*
;;   if-stmt -> if expr comp-op expr then begin stmt-list end {else begin stmt-list end}
;;   while-stmt -> while expr comp-op expr begin stmt-list end
;;   assign-stmt -> id := expr
;;   read-stmt -> read id
;;   print-stmt -> print expr
;;   expr -> term + expr | term - expr | term comp-op term | term
;;   term -> factor * term | factor / term | factor
;;   factor -> id | num | (expr)
;;   comp-op -> = | > | < | >= | <= | <>

(struct token (type value line) #:transparent)

;; Keywords
(define keywords (hash
  "if" 'IF
  "while" 'WHILE
  "then" 'THEN
  "begin" 'BEGIN
  "end" 'END
  "else" 'ELSE
  "read" 'READ
  "print" 'PRINT))

;; Lexer
(define (tokenize ip)
  (port-count-lines! ip)
  (define tokens (list))
  (define current-line 1)
  
  (define (add-token type value)
    (set! tokens (cons (token type value current-line) tokens)))
  
  (let loop ()
    (define ch (peek-char ip))
    (cond
      [(eof-object? ch)
       (add-token 'EOF #f)
       (reverse tokens)]
      [(char-whitespace? ch)
       (when (char=? ch #\newline)
         (set! current-line (+ current-line 1)))
       (read-char ip)
       (loop)]
      ;; Comments: /* ... */
      [(char=? ch #\/)
       (define next-ch (peek-next-char ip))
       (if (char=? next-ch #\*)
           (begin
             (read-char ip) ; consume /
             (read-char ip) ; consume *
             (read-comment ip (λ () (set! current-line (+ current-line 1))))
             (loop))
           (begin
             (read-char ip)
             (add-token 'DIVIDE "/")
             (loop)))]
      ;; Comparison operators: :=, >=, <=, <>
      [(char=? ch #\:)
       (read-char ip)
       (if (char=? (peek-char ip) #\=)
           (begin
             (read-char ip)
             (add-token 'ASSIGN ":="))
           (begin
             (set! error-line current-line)
             (error "Expected = after :")))
       (loop)]
      [(char=? ch #\>)
       (read-char ip)
       (if (char=? (peek-char ip) #\=)
           (begin
             (read-char ip)
             (add-token 'COMP_OP ">="))
           (add-token 'COMP_OP ">"))
       (loop)]
      [(char=? ch #\<)
       (read-char ip)
       (cond
         [(char=? (peek-char ip) #\=)
          (read-char ip)
          (add-token 'COMP_OP "<=")]
         [(char=? (peek-char ip) #\>)
          (read-char ip)
          (add-token 'COMP_OP "<>")]
         [else
          (add-token 'COMP_OP "<")])
       (loop)]
      [(char=? ch #\=)
       (read-char ip)
       (add-token 'COMP_OP "=")
       (loop)]
      [(char=? ch #\;)
       (read-char ip)
       (add-token 'SEMICOLON ";")
       (loop)]
      [(char=? ch #\+)
       (read-char ip)
       (add-token 'PLUS "+")
       (loop)]
      [(char=? ch #\-)
       (read-char ip)
       (add-token 'MINUS "-")
       (loop)]
      [(char=? ch #\*)
       (read-char ip)
       (add-token 'MULTIPLY "*")
       (loop)]
      [(char=? ch #\/)
       (read-char ip)
       (add-token 'DIVIDE "/")
       (loop)]
      [(char=? ch #\()
       (read-char ip)
       (add-token 'LPAREN "(")
       (loop)]
      [(char=? ch #\))
       (read-char ip)
       (add-token 'RPAREN ")")
       (loop)]
      [(char-alphabetic? ch)
       (define id-str (read-identifier ip))
       (define kw (hash-ref keywords id-str #f))
       (if kw
           (add-token kw id-str)
           (add-token 'IDENTIFIER id-str))
       (loop)]
      [(or (char-numeric? ch) (char=? ch #\+) (char=? ch #\-))
       (define num-str (read-number ip current-line
                                    (λ (line msg) 
                                      (set! error-line line)
                                      (error msg))))
       (add-token 'NUMBER (string->number num-str))
       (loop)]
      [else
       (read-char ip)
       (loop)])))

(define (peek-next-char ip)
  (define pos (file-position ip))
  (read-char ip)
  (define ch (peek-char ip))
  (file-position ip pos)
  ch)

(define (read-comment ip inc-line)
  (let loop ()
    (define ch (read-char ip))
    (cond
      [(eof-object? ch)
       (error "Unclosed comment")]
      [(and (char=? ch #\*) (char=? (peek-char ip) #\/))
       (read-char ip) ; consume /
       (void)] ; comment closed
      [else
       (when (char=? ch #\newline)
         (inc-line))
       (loop)])))

(define (read-identifier ip)
  (define chars (list))
  ;; First character must be alpha
  (set! chars (cons (read-char ip) chars))
  (let loop ([ch (peek-char ip)])
    (when (and (not (eof-object? ch))
               (or (char-alphabetic? ch) 
                   (char-numeric? ch) 
                   (char=? ch #\_) 
                   (char=? ch #\-)))
      (set! chars (cons (read-char ip) chars))
      (loop (peek-char ip))))
  (list->string (reverse chars)))

(define (read-number ip start-line report-error)
  (define chars (list))
  
  ;; Handle optional sign
  (when (or (char=? (peek-char ip) #\+) (char=? (peek-char ip) #\-))
    (set! chars (cons (read-char ip) chars)))
  
  ;; First digit must be nonzero if more digits follow
  (define first-digit (peek-char ip))
  (when (char-numeric? first-digit)
    (set! chars (cons (read-char ip) chars))
    (when (char=? (car (reverse chars)) #\0)
      ;; Check if more digits follow
      (when (char-numeric? (peek-char ip))
        (report-error start-line "Integer cannot start with 0")))
    
    ;; Read remaining digits before decimal point
    (let loop ([ch (peek-char ip)])
      (when (and (not (eof-object? ch)) (char-numeric? ch))
        (set! chars (cons (read-char ip) chars))
        (loop (peek-char ip))))
    
    ;; Handle decimal point
    (when (char=? (peek-char ip) #\.)
      (set! chars (cons (read-char ip) chars))
      ;; Must have at least one digit after decimal
      (when (not (char-numeric? (peek-char ip)))
        (report-error start-line "Floating point number must have at least one digit after decimal point"))
      ;; Read digits after decimal
      (let loop ([ch (peek-char ip)])
        (when (and (not (eof-object? ch)) (char-numeric? ch))
          (set! chars (cons (read-char ip) chars))
          (loop (peek-char ip))))))
  
  (list->string (reverse chars)))

;; Parser state
(define tokens #f)
(define current-index 0)
(define error-line #f)
(define expr-start-line #f)

(define (current-token)
  (if (< current-index (length tokens))
      (list-ref tokens current-index)
      (token 'EOF #f #f)))

(define (peek-token)
  (if (< current-index (length tokens))
      (list-ref tokens current-index)
      (token 'EOF #f #f)))

(define (advance)
  (set! current-index (+ current-index 1)))

(define (match? expected-type)
  (define tok (peek-token))
  (eq? (token-type tok) expected-type))

(define (expect expected-type)
  (if (match? expected-type)
      (let ([tok (peek-token)])
        (advance)
        tok)
      (begin
        (set! error-line (token-line (peek-token)))
        (error (format "Expected ~a but found ~a" expected-type (token-type (peek-token)))))))

(define (check-expr-line-break)
  (when expr-start-line
    (define current-tok-line (token-line (peek-token)))
    (when (not (= expr-start-line current-tok-line))
      (set! error-line expr-start-line)
      (error "Expression cannot cross a line break"))))

;; Parser functions
(define (parse-program)
  (let ([stmt-list (parse-stmt-list)])
    (expect 'EOF)
    (list 'program stmt-list)))

(define (parse-stmt-list)
  (cond
    [(or (match? 'EOF) 
         (match? 'END)  ; end can terminate stmt-list in if/while
         (match? 'ELSE)) ; else can terminate stmt-list
     '()] ; epsilon
    [else
     (let ([stmt (parse-stmt-or-compound)])
       (cons stmt (parse-stmt-list)))]))

(define (parse-stmt)
  (cond
    [(match? 'IF) (parse-if-stmt)]
    [(match? 'WHILE) (parse-while-stmt)]
    [(match? 'READ) (parse-read-stmt)]
    [(match? 'PRINT) (parse-print-stmt)]
    [(match? 'IDENTIFIER) (parse-assign-stmt)]
    [else
     (set! error-line (token-line (peek-token)))
     (error (format "Unexpected token in statement: ~a" (token-type (peek-token))))]))

(define (parse-stmt-or-compound)
  (let ([first-stmt (parse-stmt)])
    (if (match? 'SEMICOLON)
        ;; This is part of a compound statement: stmt {; stmt}*
        (let ([stmts (list first-stmt)])
          (while (match? 'SEMICOLON)
            (advance) ; consume semicolon
            (set! stmts (cons (parse-stmt) stmts)))
          ;; Check if there are more statements after the last semicolon
          (if (null? (cdr stmts))
              first-stmt  ; Only one statement, return it as-is
              (list 'compound-stmt (reverse stmts))))
        ;; Regular statement (no semicolon following)
        first-stmt)))

(define (parse-expr-no-comp)
  ;; Parse expression but don't consume comparison operators
  (set! expr-start-line (token-line (peek-token)))
  (define left (parse-term))
  (cond
    [(match? 'PLUS)
     (check-expr-line-break)
     (advance)
     (list 'plus left (parse-expr-no-comp))]
    [(match? 'MINUS)
     (check-expr-line-break)
     (advance)
     (list 'minus left (parse-expr-no-comp))]
    [else
     left]))

(define (parse-if-stmt)
  (expect 'IF)
  (set! expr-start-line (token-line (peek-token)))
  (define left-expr (parse-expr-no-comp))
  (define comp-op-tok (expect 'COMP_OP))
  (set! expr-start-line (token-line (peek-token)))
  (define right-expr (parse-expr-no-comp))
  (expect 'THEN)
  (expect 'BEGIN)
  (define then-stmts (parse-stmt-list))
  (expect 'END)
  (if (match? 'ELSE)
      (let ([else-stmts (begin
                          (advance) ; consume else
                          (expect 'BEGIN)
                          (parse-stmt-list))])
        (expect 'END)
        (list 'if-stmt left-expr (token-value comp-op-tok) right-expr then-stmts else-stmts))
      (list 'if-stmt left-expr (token-value comp-op-tok) right-expr then-stmts)))

(define (parse-while-stmt)
  (expect 'WHILE)
  (set! expr-start-line (token-line (peek-token)))
  (define left-expr (parse-expr-no-comp))
  (define comp-op-tok (expect 'COMP_OP))
  (set! expr-start-line (token-line (peek-token)))
  (define right-expr (parse-expr-no-comp))
  (expect 'BEGIN)
  (define stmts (parse-stmt-list))
  (expect 'END)
  (list 'while-stmt left-expr (token-value comp-op-tok) right-expr stmts))

(define (parse-assign-stmt)
  (define id-tok (expect 'IDENTIFIER))
  (expect 'ASSIGN)
  (set! expr-start-line (token-line (peek-token)))
  (define expr (parse-expr))
  (list 'assign-stmt (token-value id-tok) expr))

(define (parse-read-stmt)
  (expect 'READ)
  (define id-tok (expect 'IDENTIFIER))
  (list 'read-stmt (token-value id-tok)))

(define (parse-print-stmt)
  (expect 'PRINT)
  (set! expr-start-line (token-line (peek-token)))
  (define expr (parse-expr))
  (list 'print-stmt expr))

(define (parse-expr)
  (set! expr-start-line (token-line (peek-token)))
  (define left (parse-term))
  (cond
    [(match? 'PLUS)
     (check-expr-line-break)
     (advance)
     (list 'plus left (parse-expr))]
    [(match? 'MINUS)
     (check-expr-line-break)
     (advance)
     (list 'minus left (parse-expr))]
    [(match? 'COMP_OP)
     (check-expr-line-break)
     (define op-tok (peek-token))
     (advance)
     (list 'compare left (token-value op-tok) (parse-term))]
    [else
     left]))

(define (parse-term)
  (define left (parse-factor))
  (let loop ([result left])
    (cond
      [(match? 'MULTIPLY)
       (check-expr-line-break)
       (advance)
       (loop (list 'multiply result (parse-factor)))]
      [(match? 'DIVIDE)
       (check-expr-line-break)
       (advance)
       (loop (list 'divide result (parse-factor)))]
      [else result])))

(define (parse-factor)
  (cond
    [(match? 'NUMBER)
     (let ([tok (peek-token)])
       (advance)
       (list 'number (token-value tok)))]
    [(match? 'IDENTIFIER)
     (let ([tok (peek-token)])
       (advance)
       (list 'identifier (token-value tok)))]
    [(match? 'LPAREN)
     (advance)
     (let ([expr (parse-expr)])
       (expect 'RPAREN)
       expr)]
    [else
     (set! error-line (token-line (peek-token)))
     (error (format "Unexpected token in factor: ~a" (token-type (peek-token))))]))

;; Helper macro for while loop
(define-syntax while
  (syntax-rules ()
    [(_ condition body ...)
     (let loop ()
       (when condition
         body ...
         (loop)))]))

;; Helper function to print parse tree
(define (print-parse-tree tree [indent 0])
  (define spaces (make-string indent #\space))
  (cond
    [(list? tree)
     (if (null? tree)
         (printf "~a()\n" spaces)
         (begin
           (printf "~a(" spaces)
           (when (pair? tree)
             (printf "~a" (car tree))
             (when (not (null? (cdr tree)))
               (newline)
               (for-each (λ (item) (print-parse-tree item (+ indent 2))) (cdr tree))))
           (printf "~a)\n" spaces)))]
    [else
     (printf "~a~a\n" spaces tree)]))

;; Main parse function
(define (parse filename)
  (with-handlers ([exn:fail?
                   (λ (exn)
                     (if error-line
                         (begin
                           (printf "Syntax error on line ~a.\n" error-line)
                           (flush-output))
                         (begin
                           (printf "Syntax error: ~a\n" (exn-message exn))
                           (flush-output))))])
    (set! tokens #f)
    (set! current-index 0)
    (set! error-line #f)
    (set! expr-start-line #f)
    
    (call-with-input-file filename
      (λ (ip)
        (set! tokens (tokenize ip))
        (define parse-tree (parse-program))
        (printf "Accept\n")
        (print-parse-tree parse-tree)
        (flush-output)))))

(provide parse)
