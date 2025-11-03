# Parser Project Demonstration
**Student:** Gabriel Morais  
**Project:** Recursive Descent Parser Implementation

---

Hello, my name is Gabriel Morais, and I'm a senior computer science student. Today I'll be presenting my parser assignment, where I implemented a recursive descent parser in Racket for a custom grammar specification.

This project demonstrates my understanding of compiler design principles, specifically lexical analysis and syntax parsing techniques. Let me walk you through the implementation, the challenges I faced, and how the parser works.

---

## Project Overview

This assignment required implementing a parser that takes a source file as input and either accepts the program with a parse tree or reports syntax errors with line numbers.

The parser had to support a grammar that includes:
- Assignment statements using the `:=` operator
- Conditional statements with `if-then-else` constructs
- Iterative statements with `while` loops
- Input and output statements using `read` and `print`
- Arithmetic expressions with proper operator precedence
- Comparison operators for conditional logic

I chose to implement a recursive descent parser because it provides good control over the parsing process and makes it easier to handle error reporting with accurate line numbers.

---

## Grammar Specification

Let me explain the grammar I implemented. The grammar follows this structure:

- A program consists of a statement list followed by end-of-file
- Statements can be assignments, conditionals, loops, read, print, or compound statements
- Compound statements allow multiple statements on the same physical line, separated by semicolons
- If statements have the form: `if expression comparison-operator expression then begin statement-list end`, with an optional else clause
- While statements follow: `while expression comparison-operator expression begin statement-list end`
- Expressions support addition, subtraction, multiplication, division, and comparison operations
- The grammar enforces that expressions cannot cross line breaks, which was an interesting challenge

The lexer recognizes keywords, identifiers, numbers, operators, and handles comments. Numbers must follow specific rules: if an integer has more than one digit, the first digit must be nonzero. Floating point numbers must have at least one digit after the decimal point.

---

## Architecture & Implementation

My parser implementation consists of three main components:

**First, the Lexer**: The tokenizer reads the source file character by character and converts it into tokens. It handles:
- Keyword recognition (if, while, then, begin, end, etc.)
- Multi-character operators like `:=`, `>=`, `<=`, and `<>`
- Number parsing with validation rules
- Identifier parsing that allows hyphens and underscores
- Multi-line comments with proper nesting handling
- Line number tracking for error reporting

**Second, the Parser**: I implemented a recursive descent parser with separate functions for each grammar rule:
- `parse-program` handles the top-level structure
- `parse-stmt-list` handles statement sequences
- Individual parsers for each statement type
- Expression parsing with proper precedence handling
- Special handling for expressions in if/while contexts to avoid conflicts

**Third, Error Handling**: The parser maintains line number information throughout the parsing process, allowing it to report syntax errors with the exact physical line number where the error occurred.

---

## Key Challenges

I encountered several interesting challenges during implementation:

**Challenge 1: Expression Parsing Conflicts**
The grammar allows expressions to contain comparison operators, but if and while statements also have the pattern `expr comp-op expr`. Initially, when parsing an if statement like `if x > 5`, the expression parser would consume both `x` and `>`, leaving nothing for the if-statement parser to recognize. 

**Solution**: I created a separate `parse-expr-no-comp` function that parses expressions without consuming comparison operators. This allows the if and while parsers to explicitly handle the comparison operators themselves.

**Challenge 2: Compound Statements**
The grammar specifies that multiple statements on the same line are separated by semicolons, but semicolons aren't required between statements on different lines. This required careful handling to distinguish between a regular statement and a compound statement.

**Solution**: I implemented `parse-stmt-or-compound` that checks if a semicolon follows a statement. If it does, it continues parsing as a compound statement; otherwise, it returns a single statement.

**Challenge 3: Number Validation**
The grammar requires that multi-digit integers not start with zero, and floating-point numbers must have at least one digit after the decimal point. This validation needed to happen during lexing.

**Solution**: I implemented validation logic in the `read-number` function that checks these rules and reports errors at the correct line number.

**Challenge 4: Racket Syntax Contexts**
Racket has strict rules about where `define` can be used versus `let` bindings. Some of my initial implementations failed because I tried to use `define` in expression contexts.

**Solution**: I learned to distinguish between definition contexts and expression contexts, replacing `define` with `let` where necessary.

---

## Usage

### Basic Usage
```bash
racket -e "(require \"parser.rkt\") (parse \"input.txt\")"
```

### Example: Valid Input
```bash
racket -e "(require \"parser.rkt\") (parse \"input_valid.txt\")"
```

**Output:**
```
Accept
(program
  ((compound-stmt ((assign-stmt x (number 10)) ...)))
)
```

### Example: Invalid Input
```bash
racket -e "(require \"parser.rkt\") (parse \"input_invalid.txt\")"
```

**Output:**
```
Syntax error on line 2.
```

---

## Files

- `parser.rkt`: Main parser implementation
- `input_valid.txt`: Example valid program
- `input_invalid.txt`: Example program with syntax errors
- `AI_GENERATED_CODE.md`: Documentation of AI-assisted code
- `LLM_PROMPTS_AND_RESOURCES.md`: Documentation of development process

---

## Testing & Verification

I created several test cases to verify my implementation:
- Simple assignment statements
- Arithmetic expressions with proper precedence
- If statements with and without else clauses
- While loops
- Compound statements on single lines
- Programs with syntax errors to verify error reporting

All tests confirmed that the parser correctly:
- Accepts valid programs and generates parse trees
- Rejects invalid programs with accurate line number reporting
- Handles all grammar constructs as specified
- Properly tracks line numbers across statements and expressions

---

## Lessons Learned

This project reinforced several important concepts:

**Compiler Design**: I gained hands-on experience with lexical analysis and syntax parsing, two fundamental phases of compiler construction.

**Recursive Descent Parsing**: I learned the strengths and limitations of top-down parsing, and how to structure code to handle complex grammars.

**Error Handling**: Implementing accurate error reporting with line numbers taught me the importance of maintaining context throughout parsing.

**Language-Specific Details**: Working with Racket's syntax rules helped me understand the importance of understanding language-specific constraints when implementing algorithms.

**Problem-Solving**: Debugging parsing conflicts and understanding grammar ambiguities improved my problem-solving skills.

---

## Conclusion

In conclusion, I successfully implemented a recursive descent parser in Racket that:
- Handles the complete grammar specification
- Provides accurate error reporting with line numbers
- Generates parse trees for valid programs
- Handles all edge cases including comments, number validation, and expression line breaks

This project demonstrates my understanding of compiler design principles and my ability to implement complex parsing algorithms.

---

## Author

**Gabriel Morais**  
Senior Computer Science Student
