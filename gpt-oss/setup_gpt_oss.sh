#!/bin/bash

# GPT-OSS-20B Installation Script
# Requires NVIDIA GPU with 48GB+ VRAM

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🤖 GPT-OSS-20B Installation${NC}"
echo "================================"

# Check GPU
check_gpu() {
    echo -e "${BLUE}Checking GPU requirements...${NC}"
    
    if ! command -v nvidia-smi &> /dev/null; then
        echo -e "${RED}❌ NVIDIA GPU not detected${NC}"
        echo "GPT-OSS-20B requires an NVIDIA GPU with 48GB+ VRAM"
        exit 1
    fi
    
    # Get GPU memory
    GPU_MEM=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -1)
    
    if [ "$GPU_MEM" -lt 48000 ]; then
        echo -e "${YELLOW}⚠️  GPU has only ${GPU_MEM}MB VRAM${NC}"
        echo "GPT-OSS-20B requires 48GB+ VRAM for optimal performance"
        read -p "Continue anyway? (y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        echo -e "${GREEN}✅ GPU detected: ${GPU_MEM}MB VRAM${NC}"
    fi
}

# Install dependencies
install_dependencies() {
    echo -e "${BLUE}Installing dependencies...${NC}"
    
    # Python packages
    pip3 install --upgrade pip
    pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
    pip3 install transformers accelerate bitsandbytes
    pip3 install fastapi uvicorn httpx pydantic
    pip3 install numpy scipy scikit-learn
    
    echo -e "${GREEN}✅ Dependencies installed${NC}"
}

# Create service files
create_service() {
    echo -e "${BLUE}Creating systemd service...${NC}"
    
    # Create service file
    sudo tee /etc/systemd/system/gpt-oss.service > /dev/null << 'EOF'
[Unit]
Description=GPT-OSS-20B Language Model Server
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=/home/$USER
Environment="PATH=/usr/local/cuda/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
Environment="CUDA_VISIBLE_DEVICES=0"
Environment="PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True"
ExecStart=/usr/bin/python3 /home/$USER/gpt_oss_production.py
Restart=on-failure
RestartSec=10
StandardOutput=append:/home/$USER/gpt-oss.log
StandardError=append:/home/$USER/gpt-oss.log

[Install]
WantedBy=multi-user.target
EOF
    
    # Replace $USER with actual username
    sudo sed -i "s/\$USER/$USER/g" /etc/systemd/system/gpt-oss.service
    
    sudo systemctl daemon-reload
    echo -e "${GREEN}✅ Service created${NC}"
}

# Create GPT-OSS server script
create_server_script() {
    echo -e "${BLUE}Creating server script...${NC}"
    
    cat > ~/gpt_oss_production.py << 'EOF'
#!/usr/bin/env python3
"""
GPT-OSS-20B Production Server
Optimized for high-throughput inference
"""

import os
import sys
import json
import time
import torch
import uvicorn
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional, List
from transformers import AutoModelForCausalLM, AutoTokenizer
import logging

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('gpt-oss.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# Configuration
MODEL_PATH = os.path.expanduser("~/gpt-oss-20b")
DEVICE = "cuda" if torch.cuda.is_available() else "cpu"
MAX_LENGTH = 8192
DEFAULT_MAX_TOKENS = 500

# FastAPI app
app = FastAPI(title="GPT-OSS-20B", version="1.0.0")

# Request models
class GenerateRequest(BaseModel):
    prompt: str
    max_tokens: Optional[int] = DEFAULT_MAX_TOKENS
    temperature: Optional[float] = 0.7
    top_p: Optional[float] = 0.9
    top_k: Optional[int] = 50
    stream: Optional[bool] = False

class BatchRequest(BaseModel):
    prompts: List[str]
    max_tokens: Optional[int] = DEFAULT_MAX_TOKENS
    temperature: Optional[float] = 0.7

# Global model instance
model = None
tokenizer = None

def load_model():
    """Load GPT-OSS-20B model"""
    global model, tokenizer
    
    logger.info(f"Loading model from {MODEL_PATH}")
    
    try:
        tokenizer = AutoTokenizer.from_pretrained(MODEL_PATH)
        model = AutoModelForCausalLM.from_pretrained(
            MODEL_PATH,
            torch_dtype=torch.bfloat16,
            device_map="auto",
            trust_remote_code=True
        )
        
        # Optimize model
        if hasattr(torch, 'compile'):
            model = torch.compile(model, mode="reduce-overhead")
        
        model.eval()
        logger.info("Model loaded successfully")
        
    except Exception as e:
        logger.error(f"Failed to load model: {e}")
        sys.exit(1)

@app.on_event("startup")
async def startup_event():
    """Initialize model on startup"""
    load_model()

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "model": "GPT-OSS-20B",
        "device": DEVICE,
        "gpu_available": torch.cuda.is_available()
    }

@app.post("/generate")
async def generate(request: GenerateRequest):
    """Generate text completion"""
    try:
        inputs = tokenizer(request.prompt, return_tensors="pt").to(DEVICE)
        
        with torch.no_grad():
            outputs = model.generate(
                **inputs,
                max_new_tokens=request.max_tokens,
                temperature=request.temperature,
                top_p=request.top_p,
                top_k=request.top_k,
                do_sample=True,
                pad_token_id=tokenizer.eos_token_id
            )
        
        generated_text = tokenizer.decode(outputs[0], skip_special_tokens=True)
        response_text = generated_text[len(request.prompt):].strip()
        
        return {
            "text": response_text,
            "tokens_generated": len(outputs[0]) - len(inputs['input_ids'][0]),
            "model": "GPT-OSS-20B"
        }
        
    except Exception as e:
        logger.error(f"Generation error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/batch")
async def batch_generate(request: BatchRequest):
    """Batch text generation"""
    results = []
    
    for prompt in request.prompts:
        try:
            inputs = tokenizer(prompt, return_tensors="pt").to(DEVICE)
            
            with torch.no_grad():
                outputs = model.generate(
                    **inputs,
                    max_new_tokens=request.max_tokens,
                    temperature=request.temperature,
                    do_sample=True
                )
            
            generated_text = tokenizer.decode(outputs[0], skip_special_tokens=True)
            response_text = generated_text[len(prompt):].strip()
            results.append(response_text)
            
        except Exception as e:
            results.append(f"Error: {str(e)}")
    
    return {"results": results}

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8088, log_level="info")
EOF
    
    chmod +x ~/gpt_oss_production.py
    echo -e "${GREEN}✅ Server script created${NC}"
}

# Create client script
create_client_script() {
    echo -e "${BLUE}Creating client script...${NC}"
    
    cat > ~/gpt_client.py << 'EOF'
#!/usr/bin/env python3
"""
GPT-OSS Client - Interactive CLI for GPT-OSS-20B
"""

import httpx
import json
import sys
from typing import Optional

API_URL = "http://127.0.0.1:8088"

def generate_text(prompt: str, max_tokens: int = 500) -> str:
    """Generate text using GPT-OSS API"""
    try:
        with httpx.Client(timeout=30.0) as client:
            response = client.post(
                f"{API_URL}/generate",
                json={
                    "prompt": prompt,
                    "max_tokens": max_tokens,
                    "temperature": 0.7
                }
            )
            response.raise_for_status()
            return response.json()["text"]
    except Exception as e:
        return f"Error: {str(e)}"

def interactive_mode():
    """Interactive chat with GPT-OSS"""
    print("GPT-OSS-20B Interactive Client")
    print("Type 'exit' to quit")
    print("-" * 40)
    
    while True:
        try:
            prompt = input("\n> ")
            if prompt.lower() in ['exit', 'quit']:
                break
            
            print("\nGenerating...", end="", flush=True)
            response = generate_text(prompt)
            print(f"\r{response}")
            
        except KeyboardInterrupt:
            break
        except Exception as e:
            print(f"Error: {e}")
    
    print("\nGoodbye!")

if __name__ == "__main__":
    if len(sys.argv) > 1:
        # Command line mode
        prompt = " ".join(sys.argv[1:])
        print(generate_text(prompt))
    else:
        # Interactive mode
        interactive_mode()
EOF
    
    chmod +x ~/gpt_client.py
    echo -e "${GREEN}✅ Client script created${NC}"
}

# Download model (placeholder)
download_model() {
    echo -e "${YELLOW}⚠️  Model download required${NC}"
    echo "Please download GPT-OSS-20B model files to ~/gpt-oss-20b/"
    echo ""
    echo "You can use Hugging Face CLI:"
    echo "  huggingface-cli download <model-name> --local-dir ~/gpt-oss-20b"
    echo ""
    echo "Or follow the manual download instructions in docs/GPT_OSS.md"
}

# Main installation
main() {
    echo -e "${CYAN}Starting GPT-OSS-20B installation...${NC}"
    echo ""
    
    check_gpu
    install_dependencies
    create_server_script
    create_client_script
    create_service
    download_model
    
    echo ""
    echo -e "${GREEN}✅ GPT-OSS installation complete!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Download model files to ~/gpt-oss-20b/"
    echo "2. Start service: sudo systemctl start gpt-oss"
    echo "3. Enable on boot: sudo systemctl enable gpt-oss"
    echo "4. Test: python3 ~/gpt_client.py"
    echo ""
    echo "API endpoint: http://127.0.0.1:8088"
}

# Run installation
main