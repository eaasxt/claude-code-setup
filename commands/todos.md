---
name: todos
description: Manage todo items across different categories
prefix: /
---

# Todos Command
Manage todo items organized by topic/project with priority levels.

## Usage
```
/todos add [category] [priority] [task]
/todos done [category] [task-number]
/todos list [category]
/todos today
/todos urgent
```

## Categories:
- **work**: Professional tasks
- **personal**: Personal items
- **ideas**: Ideas to explore
- **claude-code**: Claude Code improvements
- **projects**: Project-specific tasks

## Priority Levels:
- 🔴 **urgent**: Must do today
- 🟡 **high**: Should do soon
- 🟢 **normal**: Regular priority
- 🔵 **low**: Nice to have

## File Structure:
```
~/todos/
├── work.md
├── personal.md
├── ideas.md
├── claude-code.md
└── projects/
    ├── project-name.md
    └── ...
```

## File Format:
```markdown
# Todos: [Category]
*Last updated: YYYY-MM-DD HH:MM*

## Urgent 🔴
- [ ] Task 1
- [ ] Task 2

## High 🟡
- [ ] Task 3

## Normal 🟢
- [ ] Task 4

## Done ✅
- [x] Completed task (YYYY-MM-DD)
```

## Examples:
```
/todos add claude-code urgent "Implement meme generator with local files"
/todos add work high "Review Q4 financial report"
/todos done work 3
/todos today  # Shows all urgent + due today
/todos list ideas  # Shows all ideas
```

## Smart Features:
- Auto-categorization using agents
- Link todos to projects
- Generate todos from journal entries
- Daily summary via GPT-OSS
- Integration with bookkeeper for financial todos