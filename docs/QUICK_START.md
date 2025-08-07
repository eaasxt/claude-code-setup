# Quick Start Guide

## 🚀 5-Minute Setup

### 1. Clone and Install
```bash
git clone https://github.com/YOUR_USERNAME/claude-code-setup.git
cd claude-code-setup
chmod +x install.sh
./install.sh --basic
```

### 2. Initialize Session
```bash
source ~/.bashrc  # Reload shell
claude-init       # Start Claude session
```

### 3. Test Installation
```bash
# Check agents are loaded
ls ~/.claude/agents/ | wc -l
# Should show 199+

# Test a simple command
echo "What is 2+2?" | claude
```

---

## 📚 Essential Commands

### Session Management
```bash
claude-init   # Start your day
claude-close  # End your day
```

### Using Agents
In Claude Code, use the Task tool:
```python
# Frontend development
Task(subagent_type="react-component-architect", prompt="Create dashboard")

# Backend development  
Task(subagent_type="django-backend-expert", prompt="Build REST API")

# DevOps
Task(subagent_type="kubernetes-specialist", prompt="Deploy to K8s")

# Complex projects
Task(subagent_type="master-orchestrator", prompt="Build entire SaaS app")
```

### Daily Workflow Commands
```bash
/journal "Today I'm working on..."  # Daily journal
/todos add "Review pull requests"   # Task management
/deep-research "AI trends 2025"     # Research mode
/workflow feature "user auth"       # Guided workflows
```

---

## 🎯 Common Use Cases

### 1. Starting a New Project
```bash
# Initialize project
claude "Create a new React app with TypeScript and Tailwind"

# Use specialized agent
Task(subagent_type="react-component-architect", 
     prompt="Set up project structure with authentication")
```

### 2. Debugging Code
```bash
# General debugging
claude "Debug this error: [paste error]"

# Specialized debugging
Task(subagent_type="debugger", 
     prompt="Fix TypeError in production logs")
```

### 3. Code Review
```bash
# After making changes
Task(subagent_type="code-reviewer", 
     prompt="Review the authentication implementation")
```

### 4. Documentation
```bash
# Generate docs
Task(subagent_type="documentation-specialist", 
     prompt="Create API documentation for user endpoints")
```

### 5. Performance Optimization
```bash
# Analyze performance
Task(subagent_type="performance-optimizer", 
     prompt="Optimize database queries in user service")
```

---

## 🤖 Using GPT-OSS (If Installed)

### Quick Generation
```bash
# Via command
/gpt-oss "Write a Python function to calculate fibonacci"

# Via client
python3 ~/gpt_client.py
> Generate a README for my project

# Via API
curl -X POST http://localhost:8088/generate \
  -H "Content-Type: application/json" \
  -d '{"prompt": "Explain quantum computing", "max_tokens": 200}'
```

### Batch Processing
```bash
# Process multiple prompts
cat prompts.txt | python3 ~/gpt_client.py --batch
```

---

## 📁 Project Organization

### Create Project
```bash
# Start new project
mkdir ~/projects/my-app
cd ~/projects/my-app
claude "Initialize a Django project with React frontend"
```

### Track Progress
```bash
# Journal entry
/journal "Started working on authentication feature"

# Add todos
/todos add "Implement JWT tokens"
/todos add "Create login UI"

# Check todos
/todos list
```

### Save Important Info
```bash
# Save to memories
echo "API key for service: xxx-yyy-zzz" >> ~/memories/api_keys.md

# Save ideas
echo "App idea: AI-powered recipe generator" >> ~/ideas/app_ideas.md
```

---

## 🔥 Power User Tips

### 1. Parallel Agent Execution
```python
# Run multiple agents simultaneously
Task(subagent_type="frontend-developer", prompt="Build UI")
Task(subagent_type="backend-architect", prompt="Design API")
Task(subagent_type="database-optimizer", prompt="Create schema")
```

### 2. Agent Chaining
```python
# Sequential tasks
Task(subagent_type="project-analyst", prompt="Analyze codebase")
# Then based on analysis...
Task(subagent_type="refactoring-specialist", prompt="Refactor identified issues")
```

### 3. Specialized Workflows
```bash
# Security audit
/workflow security-audit

# Performance optimization
/workflow optimize

# Feature development
/workflow feature "payment integration"
```

### 4. Context Management
```python
# For large projects
Task(subagent_type="context-manager", 
     prompt="Maintain context across user authentication implementation")
```

### 5. Iterative Refinement
```bash
# Use evaluator loop for quality
/evaluator-loop "Optimize this algorithm until O(n log n)"
```

---

## 🆘 Troubleshooting

### Agents Not Found
```bash
# Reinstall agents
cd claude-code-setup
./install.sh --basic
```

### GPT-OSS Not Starting
```bash
# Check service status
sudo systemctl status gpt-oss

# View logs
tail -f ~/gpt-oss.log

# Restart service
sudo systemctl restart gpt-oss
```

### Session Issues
```bash
# Reset session
claude-close
claude-init
```

---

## 📖 Next Steps

1. **Explore Agents**: Check `~/.claude/agents/` for all capabilities
2. **Read Docs**: See `/docs` folder for detailed guides
3. **Customize**: Edit `~/.claude/settings.json` for preferences
4. **Contribute**: Add your own agents and tools!

---

## 🎉 You're Ready!

Start building with 200+ AI agents at your command. Happy coding!