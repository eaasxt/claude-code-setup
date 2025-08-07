# Claude Configuration - Enhanced Personal System

## About This Setup
- Working with 200+ specialized agents
- Complete Claude Code environment  
- Optional GPT-OSS-20B integration
- MCP servers for extended capabilities

## Directory Structure
- **Desktop**: Screenshots and videos for reference
- **~/memes**: Meme collection for brainstorming
- **~/memories**: Important information to remember (markdown)
- **~/journal**: Personal journal entries (markdown)
- **~/ideas**: Creative ideas and thoughts (markdown)
- **~/todos**: Things to do, reminders, etc (markdown)
- **~/projects**: Active projects I'm working on (markdown)
- **~/code/claude-scripts**: Custom scripts and automation

## Working Directories
- **Services**: `~/services/` - GPT-OSS and MCP servers
- **Scripts**: `~/claude-meta/scripts/` - Setup and testing scripts
- **CLI Tools**: `~/.claude/cli-tools/` - Custom CLI tools with --llm support
- **Agents**: `~/.claude/agents/` - 200+ specialized agents
- **Commands**: `~/.claude/commands/` - Custom Claude commands

## Enhanced Multi-Agent System
- **Total Agents**: 200+ specialized agents available
- **Master Orchestrator**: Use for complex multi-agent workflows
- **CLI Tools**: All tools support --llm flag for discovery
- **GPT-OSS-20B**: Local LLM at http://localhost:8088 (if installed)
- **Qdrant**: Vector database at http://localhost:6333 (if configured)
- **MCP Servers**: 12 servers for extended capabilities

## Key Commands
- `claude-init` - Initialize session
- `claude-close` - Close session
- `/journal` - Create daily journal entry
- `/todos` - Manage todo items
- `/evaluator-loop` - Iterative refinement
- `/deep-research` - Parallel research
- `/workflow` - Execute predefined workflows
- `/gpt-oss` - Use GPT-OSS for generation (if installed)

## CLI Tools Usage
All CLI tools support the --llm flag for documentation:
```bash
any-tool --llm   # Get comprehensive info for any tool
```

## Workflow Instructions
1. Always search memories before starting new tasks
2. Start or continue projects by writing to ~/projects/
3. Append important information to project files
4. Use journal for daily thoughts and progress
5. Leverage all 200+ agents for complex tasks
6. Use CLI tools for automation

## Daily Routine
1. Initialize: `claude-init`
2. Review todos: `/todos today`
3. Journal entry: `/journal Starting the day...`
4. Work on projects: Update files in ~/projects/
5. Use agents as needed for any task
6. Close session: `claude-close`

## Using Specialized Agents
```bash
# In Claude Code, use the Task tool:
Task(subagent_type="django-backend-expert", prompt="Build user auth")
Task(subagent_type="master-orchestrator", prompt="Complex project coordination")
```

## Important Reminders
- Do what has been asked; nothing more, nothing less
- NEVER create files unless absolutely necessary
- ALWAYS prefer editing existing files
- NEVER proactively create documentation unless requested

Remember: Everything is a file, and you have an army of 200+ agents plus CLI tools to help with any task!