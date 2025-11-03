#lang racket

(require "parser.rkt")

;; Test the parser with example inputs
(module+ main
  (printf "Testing parser...\n\n")
  
  ;; Test with valid input
  (printf "Test 1: Valid program\n")
  (parse "input_valid.txt")
  (newline)
  
  ;; Test with invalid input
  (printf "Test 2: Invalid program\n")
  (parse "input_invalid.txt"))

