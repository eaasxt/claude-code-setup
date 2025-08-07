---
name: workflow
description: Execute predefined multi-agent workflows for common tasks
prefix: /
---

# Workflow Orchestrator
Executes complex multi-agent workflows with proper sequencing and parallel execution.

## Available Workflows:

### 1. Full Stack Feature Development
```
/workflow feature "Add user authentication system"
```
**Sequence:**
1. product-manager → Define requirements
2. systems-architect → Design architecture
3. Parallel:
   - backend-engineer → API implementation
   - frontend-developer → UI implementation
   - database-architect → Schema design
4. qa-engineer → Testing
5. code-reviewer → Final review

### 2. Market Launch
```
/workflow launch "Launch our new SaaS product"
```
**Sequence:**
1. market-analyst → Market research
2. Parallel:
   - pricing-strategist → Pricing model
   - content-creator → Marketing content
   - growth-hacker → Launch strategy
3. project-manager → Coordination
4. analytics-engineer → Tracking setup

### 3. Security Audit
```
/workflow security-audit
```
**Sequence:**
1. security-auditor → Vulnerability scan
2. code-analyzer → Static analysis
3. compliance-officer → Regulatory check
4. risk-assessor → Risk evaluation
5. report-writer → Audit report

### 4. Performance Optimization
```
/workflow optimize
```
**Sequence:**
1. performance-analyst → Bottleneck identification
2. performance-optimizer → Implementation
3. code-refactoring-expert → Clean up
4. test-engineer → Verification

### 5. API Development
```
/workflow api "Create payment processing API"
```
**Sequence:**
1. api-architect → API design
2. backend-engineer → Implementation
3. api-documenter → Documentation
4. test-engineer → Testing
5. devops-engineer → Deployment

### 6. Data Pipeline
```
/workflow data-pipeline "Build customer analytics pipeline"
```
**Sequence:**
1. data-architect → Pipeline design
2. data-engineer → ETL implementation
3. data-analyst → Validation
4. ml-engineer → ML integration
5. monitoring-engineer → Observability

## Custom Workflows:
You can also specify custom agent sequences:
```
/workflow custom "agent1 -> agent2 -> [agent3, agent4] -> agent5"
```

Parallel execution is denoted with brackets [].