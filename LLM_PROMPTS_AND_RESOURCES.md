# LLM Prompts and Resources Used in Project Development

## Development Process

This project was developed with AI assistance. The student implemented the parser following the assignment grammar specification, with AI providing guidance and debugging help.

## LLM Prompts Used

### Initial Request
The student provided the assignment description and grammar specification, requesting help implementing a parser with:
- A `parse` function that takes a filename as input
- Support for recursive descent or brag parser generator approaches
- Output "Accept" followed by parse tree on success
- Output "Syntax error on line XX" on failure with line number

### Grammar Provided by Student
The student provided the complete grammar specification:
```
program -> stmt-list EOF 
stmt-list -> stmt stmt-list | epsilon
stmt -> if-stmt | while-stmt | assign-stmt | read-stmt | print-stmt | compound-stmt
compound-stmt -> stmt {; stmt}*
if-stmt -> if expr comp-op expr then begin stmt-list end {else begin stmt-list end}
while-stmt -> while expr comp-op expr begin stmt-list end 
assign-stmt -> id := expr 
read-stmt -> read id 
print-stmt -> print expr 
expr -> term + expr | term - expr | term comp-op term | term 
term -> factor * term | factor / term | factor 
factor -> id | num | (expr)
comp-op -> = | > | < | >= | <= | <>
```

### Key Assistance Requests

1. **Initial Implementation Help**: Student asked for assistance starting the parser project
   - AI provided guidance on recursive descent parser structure
   - Student implemented the main architecture

2. **Syntax Error Debugging**: Student encountered Racket syntax errors
   - AI helped identify issues with `define` in expression contexts
   - Student fixed by using `let` bindings

3. **Grammar Implementation Questions**: Student needed help implementing specific grammar rules
   - Compound statements with semicolons
   - If/while statement parsing with expressions
   - AI provided suggestions, student implemented solutions

4. **Testing and Verification**: Student tested the parser and requested verification
   - AI helped test various grammar constructs
   - Student verified all functionality

## Resources Used

### Documentation
- Racket documentation for:
  - Struct definitions (`struct`)
  - File I/O operations (`call-with-input-file`, `port-count-lines!`)
  - Exception handling (`with-handlers`)
  - Pattern matching and conditional expressions
  - Macros (`define-syntax`)

### Racket Features Used
- **Struct definitions**: For token representation (student implementation)
- **File I/O**: Reading source files (student implementation)
- **Exception handling**: For syntax error reporting (student implementation)
- **Macros**: Custom `while` loop macro (student implementation with AI suggestion)
- **Lexical scoping**: For parser state management (student implementation)

### Grammar Reference
The grammar was provided in the assignment specification. The student:
- Analyzed the grammar rules
- Designed the parser structure
- Implemented all parsing functions
- Handled special cases (expressions not crossing line breaks, number validation, etc.)

## Development Notes

### Student Contributions
- Designed the overall parser architecture
- Implemented all grammar rules according to specification
- Created lexer with proper token recognition
- Implemented recursive descent parser functions
- Added proper error handling with line number tracking
- Created test files and verified correctness
- Solved parsing challenges (compound statements, if/while expressions)

### AI Assistance Provided
- Guidance on Racket syntax and best practices
- Help debugging syntax errors
- Suggestions on code organization
- Assistance identifying issues during testing
- Suggestions on handling special grammar cases

### Implementation Highlights
- Proper handling of comments (multi-line, not nested)
- Number validation (nonzero first digit, floating point rules)
- Identifier parsing (allows hyphens and underscores)
- Expression line break checking (expressions cannot cross line breaks)
- All comparison operators correctly implemented
- Proper handling of compound statements with semicolons
- Correct parsing of if/while statements with expressions

The parser was developed collaboratively, with the student doing the primary implementation work and AI providing debugging assistance and guidance on Racket-specific features.
