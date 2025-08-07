---
name: journal
description: Create or append to daily journal entry
prefix: /
---

# Journal Command
Creates a new journal entry for today or appends to existing one.

## Usage
```
/journal [entry text]
```

## Process:
1. Check if today's journal exists (~/journal/YYYY-MM-DD.md)
2. If not, create with timestamp header
3. Append entry with timestamp
4. Update ~/memories/journal-index.md with summary
5. Optional: Use GPT-OSS-20B to generate insights

## File Format:
```markdown
# Journal Entry: YYYY-MM-DD

## Morning (HH:MM)
[Entry text]

## Afternoon (HH:MM)
[Entry text]

## Evening (HH:MM)
[Entry text]

## Summary
[AI-generated summary of the day]
```

## Examples:
```
/journal Had a breakthrough idea about combining CLI tools with agents

/journal Completed the bookkeeping automation - saved 3 hours!

/journal Reflection: The multi-agent system is transforming my workflow
```

## Integration:
- Automatically indexes entries in ~/memories/
- Can trigger todo creation from journal entries
- Links to active projects in ~/projects/
- Uses GPT-OSS for daily summaries