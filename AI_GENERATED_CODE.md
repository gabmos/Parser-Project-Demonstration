# AI-Assisted Code in Final Project

This document lists code that was developed with AI assistance and incorporated into the final project.

## Development Approach

This project was developed collaboratively with AI assistance. The student implemented the main structure and logic, with AI providing guidance, suggestions, and help with specific implementation details.

## Files with AI Assistance

### 1. `parser.rkt`
**Status**: Developed with AI assistance, student made final implementation decisions

**Description**: Main parser implementation file containing:
- Token structure definition
- Lexer (tokenizer) function  
- Recursive descent parser functions
- Parse tree printing function
- Main `parse` function that meets assignment requirements

**Development Process**:
- Student designed the overall parser architecture
- AI provided suggestions for lexer implementation patterns
- Student implemented parser functions based on grammar specification
- AI assisted with debugging syntax errors and Racket-specific issues
- Student integrated all components and tested the final implementation

**Key Components**:

#### Token Structure (Lines 19-20)
```racket
(struct token (type value line) #:transparent)
```
**Status**: Student implementation with AI suggestions on struct usage

#### Lexer Function (Lines 33-115)
The `tokenize` function that reads characters and converts them to tokens.
**Status**: Student implementation with AI assistance on handling comments and multi-character operators

#### Helper Functions for Lexing (Lines 157-208)
- `read-identifier`: Reads identifier tokens (allows hyphens and underscores)
- `read-number`: Reads numeric tokens with proper validation
**Status**: Student implementation with AI assistance on number validation rules

#### Parser State Variables (Lines 210-214)
```racket
(define tokens #f)
(define current-index 0)
(define error-line #f)
(define expr-start-line #f)
```
**Status**: Student implementation

#### Parser Helper Functions (Lines 216-248)
- `current-token`, `peek-token`, `advance`: Token navigation
- `match?`, `expect`: Token matching and expectation
- `check-expr-line-break`: Ensures expressions don't cross line breaks
**Status**: Student implementation with AI assistance on parameter naming issues

#### Parser Functions (Lines 250-440)
- `parse-program`: Top-level parsing function
- `parse-stmt-list`: Statement list parser
- `parse-stmt`, `parse-stmt-or-compound`: Statement parsers
- `parse-if-stmt`: If statement parser
- `parse-while-stmt`: While statement parser
- `parse-assign-stmt`, `parse-read-stmt`, `parse-print-stmt`: Various statement parsers
- `parse-expr`, `parse-expr-no-comp`: Expression parsers
- `parse-term`, `parse-factor`: Term and factor parsers
**Status**: Student implementation following grammar specification, with AI assistance on:
  - Handling compound statements with semicolons
  - Implementing if/while statement parsing
  - Resolving expression parsing conflicts for if/while contexts
  - Fixing syntax errors related to Racket expression contexts

#### While Loop Macro (Lines 450-457)
```racket
(define-syntax while
  (syntax-rules ()
    [(_ condition body ...)
     (let loop ()
       (when condition
         body ...
         (loop)))]))
```
**Status**: Student implementation with AI suggestion on macro syntax

#### Parse Tree Printer (Lines 459-475)
`print-parse-tree` function for displaying parse trees.
**Status**: Student implementation

#### Main Parse Function (Lines 477-499)
The `parse` function that implements the assignment requirements:
- Takes filename as parameter
- Reads and parses file
- Outputs "Accept" with parse tree on success
- Outputs "Syntax error on line XX" on failure
**Status**: Student implementation with AI assistance on error handling

### 2. `test.rkt`
**Status**: Student created for testing purposes

**Description**: Test file for running parser on example inputs

### 3. `input_valid.txt`
**Status**: Student created

**Description**: Example valid input file for testing

### 4. `input_invalid.txt`
**Status**: Student created

**Description**: Example invalid input file for testing error handling

## Modifications Made During Development

1. **Parameter naming conflict**:
   - Student fixed: Changed `token-type` parameter to `expected-type` to avoid shadowing struct accessor
   - AI assisted in identifying the issue

2. **Expression context issues**:
   - Student fixed: Replaced `define` statements inside `cond` clauses with `let` bindings
   - AI provided guidance on Racket's expression vs. definition context rules

3. **Grammar implementation**:
   - Student implemented all grammar rules based on assignment specification
   - AI provided suggestions on parsing patterns for compound statements
   - Student solved the if/while expression parsing challenge by creating `parse-expr-no-comp`

## Development Statistics

- **Total lines of code**: ~500 lines
- **Student implementation**: Core logic and structure
- **AI assistance**: Debugging help, syntax guidance, and suggestions on implementation patterns

## Notes

- The student was responsible for understanding the grammar specification and implementing the parser logic
- AI provided assistance with Racket-specific syntax issues, debugging, and suggestions on code organization
- All final implementation decisions were made by the student
- The parser correctly implements the assigned grammar with proper error handling
