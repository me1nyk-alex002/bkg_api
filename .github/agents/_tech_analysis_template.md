## Review Template

### Grades description
- **CRITICAL**: Immediate improvements required! Further use of application is risky for customers or business owner.
- **POOR**: Major issues present. Application is not safe for continued development.
- **DECENT**: No direct risks, but improvements needed to continue development.
- **GOOD**: No critical issues, but refactoring and improvements recommended.
- **GREAT**: Application is running without issues and has safety, performance, and maintainability margin.
If most of the code follows the rules, but there are some deviations, consider them as technical debt, but do not reduce the grade significantly.
Consider small amount if deviations as mistakes only if they are critical, like security issues.

### 1. Documentation
- Readme, development setup, deployment instructions
  - Validate if README includes project overview, structure, setup, and deployment instructions.
  - Check for clarity, completeness, and up-to-date information.

### 2. Linters
- Configuration & results
  - Validate if linters are present and properly configured.
  - Check if project code style follows described linter rules and project standards.

### 3. Tests
- Coverage percentage, quality of tests
  - Validate presence of automated tests.
  - Assess quality, reliability, and relevance of tests.
  - Ensure tests cover critical paths and edge cases.

### 4. Libraries & 3rd-party Software
- Versions up to date, recommended libs, unused libs
  - Check if dependencies are up to date and maintained.
  - Identify unused or deprecated libraries.
  - Recommend best-in-class libraries where applicable.

### 5. Configuration & Security
- Default configurations, ENV variables, secrets, tokens, credentials
  - Validate configuration files for security best practices.
  - Ensure secrets, tokens, and sensitive data are not exposed or committed.
  - Check for proper use of environment variables and secure defaults.

### 6. Code & Structure Review
- Design patterns, code smells, structure, maintainability, internal standards
  - Assess adherence to ABDI architecture and project-specific patterns.
  - Identify code smells, anti-patterns, and maintainability issues.
  - Validate use of design patterns and internal standards.

### 7. External Integrations & Webhooks
- Quality, reliability, data integrity, logging, retries
  - Validate integration points for reliability and data integrity.
  - Check for proper logging, error handling, and retry mechanisms.
  - Ensure raw data from webhooks is stored as per instructions.

### 8. Database Design
- 4 normal forms, column names, table names, data separation, data integrity, data duplication, indexes
  - Validate schema against 4 normal forms and naming conventions.
  - Check for data separation, integrity, and avoidance of duplication.
  - Review indexes and performance considerations.

### 9. Validation Checklist: summarized checklist of rules compliance
_Example_
- [x] **Architecture**
  - [ ] ❌ Rule AX
  - [x] ✅ Rule AY
  - [x] ✅ Rule AR

- [x] **Database Design per Instructions**
  - [ ] ⚠️ Rule DA - **MAJOR** (missing indexes)
  - [x] ✅ Rule DB
  - [x] ✅ Rule DC

- [x] **Test Instructions**
  - [x] ✅ Rule TA
  - [x] ✅ Rule TB
  - [ ] ❌ Rule TC
  - [x] ✅ Rule TD
ETC.

### 10. Executive summary
- Overall grade: CRITICAL / POOR / DECENT / GOOD / GREAT
- Human-readable summary of key findings and recommendations
