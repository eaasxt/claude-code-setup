---
name: evaluator-loop
description: Run an evaluator loop with agent, evaluator, and iterative improvement
prefix: /
---

# Evaluator Loop Command
This command creates an evaluation loop between agents for iterative refinement.

## Process:
1. **Generation Agent** creates initial output
2. **Evaluator Agent** scores and provides feedback (0-100)
3. Loop continues with improvements until quality threshold met
4. Maximum 5 iterations to prevent infinite loops

## Usage Examples:
```
/evaluator-loop "Create a React authentication component"
/evaluator-loop "Design a scalable microservices architecture"
/evaluator-loop "Write a comprehensive test suite"
```

## Quality Thresholds:
- Code Quality: Score > 85
- Security: Score > 90
- Performance: Score > 80
- Documentation: Score > 75

## Agents Used:
- Initial creation: Appropriate specialist agent
- Evaluation: code-reviewer, security-auditor, or relevant evaluator
- Refinement: Same specialist with feedback incorporated

The loop terminates when:
- Quality score exceeds threshold
- Maximum iterations reached
- No further improvements possible