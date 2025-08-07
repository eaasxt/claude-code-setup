#!/bin/bash

# Claude Code Ultimate Setup Installer
# https://github.com/YOUR_USERNAME/claude-code-setup

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
CLAUDE_HOME="$HOME/.claude"
CLAUDE_META="$HOME/claude-meta"
SERVICES_DIR="$HOME/services"
INSTALL_MODE="basic"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ASCII Art Banner
print_banner() {
    echo -e "${CYAN}"
    cat << "EOF"
   ____  _                    _         ____            _      
  / ___|| |  __ _  _   _   __| |  ___  / ___|  ___   __| |  ___ 
 | |    | | / _` || | | | / _` | / _ \| |     / _ \ / _` | / _ \
 | |___ | || (_| || |_| || (_| ||  __/| |___ | (_) | (_| ||  __/
  \____||_| \__,_| \__,_| \__,_| \___| \____| \___/ \__,_| \___|
                                                                 
           🚀 Ultimate AI Development Environment Setup 🚀
EOF
    echo -e "${NC}"
}

# Parse arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --basic)
                INSTALL_MODE="basic"
                shift
                ;;
            --full)
                INSTALL_MODE="full"
                shift
                ;;
            --interactive)
                INSTALL_MODE="interactive"
                shift
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                echo -e "${RED}Unknown option: $1${NC}"
                show_help
                exit 1
                ;;
        esac
    done
}

# Show help
show_help() {
    cat << EOF
Usage: ./install.sh [OPTIONS]

Options:
  --basic        Install Claude Code with agents and MCP (default)
  --full         Install everything including GPT-OSS-20B
  --interactive  Choose what to install interactively
  --help         Show this help message

Examples:
  ./install.sh --basic     # Recommended for most users
  ./install.sh --full      # For users with powerful GPUs
EOF
}

# Check system requirements
check_requirements() {
    echo -e "${BLUE}🔍 Checking system requirements...${NC}"
    
    # Check OS
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo -e "${GREEN}✓ Linux detected${NC}"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo -e "${GREEN}✓ macOS detected${NC}"
    else
        echo -e "${YELLOW}⚠ Unsupported OS: $OSTYPE${NC}"
    fi
    
    # Check Python
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
        echo -e "${GREEN}✓ Python $PYTHON_VERSION found${NC}"
    else
        echo -e "${RED}✗ Python 3 not found. Please install Python 3.10+${NC}"
        exit 1
    fi
    
    # Check Git
    if command -v git &> /dev/null; then
        echo -e "${GREEN}✓ Git found${NC}"
    else
        echo -e "${RED}✗ Git not found. Please install git${NC}"
        exit 1
    fi
    
    # Check Node.js (for MCP)
    if command -v node &> /dev/null; then
        NODE_VERSION=$(node --version)
        echo -e "${GREEN}✓ Node.js $NODE_VERSION found${NC}"
    else
        echo -e "${YELLOW}⚠ Node.js not found. Some features may not work${NC}"
    fi
    
    # Check GPU for full install
    if [ "$INSTALL_MODE" == "full" ]; then
        if command -v nvidia-smi &> /dev/null; then
            echo -e "${GREEN}✓ NVIDIA GPU detected${NC}"
            nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
        else
            echo -e "${RED}✗ No NVIDIA GPU detected. Full install requires GPU${NC}"
            echo -e "${YELLOW}Switching to basic install...${NC}"
            INSTALL_MODE="basic"
        fi
    fi
    
    echo ""
}

# Create directory structure
create_directories() {
    echo -e "${BLUE}📁 Creating directory structure...${NC}"
    
    # Claude directories
    mkdir -p "$CLAUDE_HOME"/{agents,cli-tools,commands,enhanced-agents,projects,todos,downloads}
    mkdir -p "$CLAUDE_META"/{docs,scripts,context,archives,configs}
    mkdir -p "$SERVICES_DIR"/{gpt-oss,mcp/{servers,management}}
    
    # Personal directories
    mkdir -p "$HOME"/{projects,journal,todos,memories,ideas,memes}
    mkdir -p "$HOME/code/claude-scripts"
    
    echo -e "${GREEN}✓ Directories created${NC}"
}

# Copy Claude configuration
install_claude_config() {
    echo -e "${BLUE}⚙️ Installing Claude configuration...${NC}"
    
    # Copy agents
    if [ -d "$SCRIPT_DIR/agents" ]; then
        cp -r "$SCRIPT_DIR/agents/"* "$CLAUDE_HOME/agents/" 2>/dev/null || true
        echo -e "${GREEN}✓ Agents installed ($(ls -1 $CLAUDE_HOME/agents/*.md 2>/dev/null | wc -l) agents)${NC}"
    fi
    
    # Copy commands
    if [ -d "$SCRIPT_DIR/commands" ]; then
        cp -r "$SCRIPT_DIR/commands/"* "$CLAUDE_HOME/commands/" 2>/dev/null || true
        echo -e "${GREEN}✓ Commands installed${NC}"
    fi
    
    # Copy CLI tools
    if [ -d "$SCRIPT_DIR/cli-tools" ]; then
        cp -r "$SCRIPT_DIR/cli-tools/"* "$CLAUDE_HOME/cli-tools/" 2>/dev/null || true
        chmod +x "$CLAUDE_HOME/cli-tools/"*.sh 2>/dev/null || true
        echo -e "${GREEN}✓ CLI tools installed${NC}"
    fi
    
    # Copy scripts
    if [ -d "$SCRIPT_DIR/scripts" ]; then
        cp -r "$SCRIPT_DIR/scripts/"* "$CLAUDE_META/scripts/" 2>/dev/null || true
        chmod +x "$CLAUDE_META/scripts/"*.{sh,py} 2>/dev/null || true
        echo -e "${GREEN}✓ Scripts installed${NC}"
    fi
    
    # Copy documentation
    if [ -d "$SCRIPT_DIR/docs" ]; then
        cp -r "$SCRIPT_DIR/docs/"* "$CLAUDE_META/docs/" 2>/dev/null || true
        echo -e "${GREEN}✓ Documentation installed${NC}"
    fi
    
    # Create CLAUDE.md
    if [ -f "$SCRIPT_DIR/CLAUDE.md" ]; then
        cp "$SCRIPT_DIR/CLAUDE.md" "$HOME/CLAUDE.md"
    else
        create_claude_md
    fi
    echo -e "${GREEN}✓ CLAUDE.md created${NC}"
    
    # Create settings files
    create_settings_files
    echo -e "${GREEN}✓ Settings configured${NC}"
}

# Create CLAUDE.md if not exists
create_claude_md() {
    cat > "$HOME/CLAUDE.md" << 'EOF'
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

## Key Commands
- `claude-init` - Initialize session
- `claude-close` - Close session
- `/journal` - Create daily journal entry
- `/todos` - Manage todo items
- `/evaluator-loop` - Iterative refinement
- `/deep-research` - Parallel research
- `/workflow` - Execute predefined workflows

## Daily Routine
1. Start: `claude-init`
2. Review: `/todos today`
3. Journal: `/journal Starting the day...`
4. Work: Update files in ~/projects/
5. Close: `claude-close`

Remember: Everything is a file, and you have an army of 200+ agents to help with any task!
EOF
}

# Create settings files
create_settings_files() {
    # Main settings.json
    cat > "$CLAUDE_HOME/settings.json" << 'EOF'
{
  "claude_code": {
    "version": "1.0.0",
    "agents_enabled": true,
    "mcp_enabled": true,
    "auto_init": true
  },
  "paths": {
    "agents": "~/.claude/agents",
    "commands": "~/.claude/commands",
    "cli_tools": "~/.claude/cli-tools",
    "projects": "~/projects",
    "memories": "~/memories"
  },
  "features": {
    "journal": true,
    "todos": true,
    "deep_research": true,
    "evaluator_loop": true
  }
}
EOF

    # Local settings (user-specific)
    cat > "$CLAUDE_HOME/settings.local.json" << 'EOF'
{
  "user": {
    "name": "User",
    "preferences": {}
  }
}
EOF
}

# Install MCP servers
install_mcp_servers() {
    echo -e "${BLUE}🔧 Installing MCP servers...${NC}"
    
    # Check if npm is available
    if ! command -v npm &> /dev/null; then
        echo -e "${YELLOW}⚠ npm not found. Skipping MCP installation${NC}"
        return
    fi
    
    # Install MCP packages
    echo "Installing MCP packages..."
    cd "$SERVICES_DIR/mcp"
    
    # Create package.json
    cat > package.json << 'EOF'
{
  "name": "claude-mcp-servers",
  "version": "1.0.0",
  "description": "MCP servers for Claude Code",
  "dependencies": {
    "@modelcontextprotocol/server-postgresql": "latest"
  }
}
EOF
    
    npm install --silent
    echo -e "${GREEN}✓ MCP servers installed${NC}"
}

# Install GPT-OSS (optional)
install_gpt_oss() {
    echo -e "${BLUE}🤖 Installing GPT-OSS-20B...${NC}"
    echo -e "${YELLOW}This will download ~50GB of model files${NC}"
    
    read -p "Continue with GPT-OSS installation? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Skipping GPT-OSS installation${NC}"
        return
    fi
    
    # Copy GPT-OSS scripts from repository
    if [ -d "$SCRIPT_DIR/gpt-oss" ]; then
        cp -r "$SCRIPT_DIR/gpt-oss/"* "$SERVICES_DIR/gpt-oss/"
        echo -e "${GREEN}✓ GPT-OSS scripts copied${NC}"
    fi
    
    # Download model weights (placeholder - actual implementation needed)
    echo -e "${YELLOW}Note: Model download script needed${NC}"
    echo -e "${YELLOW}Please follow docs/GPT_OSS.md for manual setup${NC}"
}

# Create helper scripts
create_helper_scripts() {
    echo -e "${BLUE}📝 Creating helper scripts...${NC}"
    
    # claude-init script
    cat > "$HOME/.local/bin/claude-init" << 'EOF'
#!/bin/bash
echo "🔄 Initializing Claude Code session..."
python3 ~/claude-meta/scripts/session_init.py 2>/dev/null || echo "Session init script not found"
echo "✅ Session initialized!"
EOF
    chmod +x "$HOME/.local/bin/claude-init"
    
    # claude-close script
    cat > "$HOME/.local/bin/claude-close" << 'EOF'
#!/bin/bash
echo "🔄 Closing Claude Code session..."
python3 ~/claude-meta/scripts/session_close.py 2>/dev/null || echo "Session close script not found"
echo "✅ Session closed!"
EOF
    chmod +x "$HOME/.local/bin/claude-close"
    
    # Ensure ~/.local/bin is in PATH
    if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    fi
    
    echo -e "${GREEN}✓ Helper scripts created${NC}"
}

# Interactive mode
interactive_install() {
    echo -e "${PURPLE}🎮 Interactive Installation${NC}"
    echo "Choose what to install:"
    echo ""
    
    # Agents
    read -p "Install 200+ Claude agents? (y/n): " -n 1 -r
    echo
    INSTALL_AGENTS=$REPLY
    
    # MCP
    read -p "Install MCP servers? (y/n): " -n 1 -r
    echo
    INSTALL_MCP=$REPLY
    
    # GPT-OSS
    read -p "Install GPT-OSS-20B? (requires GPU) (y/n): " -n 1 -r
    echo
    INSTALL_GPT=$REPLY
    
    # Perform installation based on choices
    create_directories
    
    if [[ $INSTALL_AGENTS =~ ^[Yy]$ ]]; then
        install_claude_config
    fi
    
    if [[ $INSTALL_MCP =~ ^[Yy]$ ]]; then
        install_mcp_servers
    fi
    
    if [[ $INSTALL_GPT =~ ^[Yy]$ ]]; then
        install_gpt_oss
    fi
    
    create_helper_scripts
}

# Main installation
main() {
    print_banner
    parse_args "$@"
    check_requirements
    
    echo -e "${PURPLE}📦 Installation mode: $INSTALL_MODE${NC}"
    echo ""
    
    if [ "$INSTALL_MODE" == "interactive" ]; then
        interactive_install
    else
        create_directories
        install_claude_config
        install_mcp_servers
        
        if [ "$INSTALL_MODE" == "full" ]; then
            install_gpt_oss
        fi
        
        create_helper_scripts
    fi
    
    # Final summary
    echo ""
    echo -e "${GREEN}✨ Installation Complete!${NC}"
    echo ""
    echo -e "${CYAN}Quick Start:${NC}"
    echo "  1. Reload shell: source ~/.bashrc"
    echo "  2. Initialize: claude-init"
    echo "  3. Test: claude --help"
    echo ""
    echo -e "${CYAN}Documentation:${NC}"
    echo "  • Setup Guide: ~/claude-meta/docs/SETUP.md"
    echo "  • Agents List: ~/.claude/agents/"
    echo "  • Commands: ~/.claude/commands/"
    echo ""
    echo -e "${GREEN}🚀 Your AI development environment is ready!${NC}"
}

# Run main
main "$@"