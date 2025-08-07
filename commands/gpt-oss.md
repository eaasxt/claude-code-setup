# /gpt-oss

Generate text using the local GPT-OSS-20B model optimized for direct completions.

## Usage Examples

```
/gpt-oss Company name for AI startup:
/gpt-oss The future of technology is
/gpt-oss Product description for smart watch:
```

## Implementation

```python
import requests
import json

def execute_gpt_oss_command(prompt: str):
    """Execute GPT-OSS generation with optimized settings"""
    
    # Check if server is running
    try:
        health = requests.get("http://127.0.0.1:8088/health", timeout=2)
        if health.status_code != 200:
            print("❌ GPT-OSS server is not running!")
            print("Start it with: sudo systemctl start gpt-oss")
            return
    except:
        print("❌ Cannot connect to GPT-OSS server")
        print("Start it with: sudo systemctl start gpt-oss")
        return
    
    # Use completion-style prompting for best results
    # Add colon if not present for better completions
    if not prompt.endswith(':') and not prompt.endswith('?'):
        prompt = prompt + ':'
    
    print(f"🤖 Generating with GPT-OSS-20B...")
    
    # Determine appropriate token count
    max_tokens = 200
    if any(word in prompt.lower() for word in ['detailed', 'long', 'full']):
        max_tokens = 500
    elif any(word in prompt.lower() for word in ['brief', 'short', 'name']):
        max_tokens = 50
    
    response = requests.post(
        "http://127.0.0.1:8088/generate",
        json={
            "prompt": prompt,
            "max_tokens": max_tokens,
            "temperature": 0.8,
            "top_p": 0.9
        }
    )
    
    result = response.json()
    print(f"\n{result['text']}")
    print(f"\n---")
    print(f"Generated {result['tokens_generated']} tokens in {result['generation_time']:.2f}s")
    print(f"Speed: {result['tokens_generated']/result['generation_time']:.1f} tokens/sec")

# Execute with provided prompt
execute_gpt_oss_command('''$PROMPT''')
```

## Features

- **Fast Generation**: ~26 tokens/second
- **Direct Completions**: Optimized for completion-style prompts
- **Smart Token Limits**: Adjusts based on keywords
- **Local Processing**: No internet required, fully private

## Tips

- End prompts with ':' for better completions
- Use "Company name:", "Product description:", etc.
- Add "detailed" for longer responses (500 tokens)
- Add "brief" for shorter responses (50 tokens)

## Troubleshooting

If the command fails:
1. Check server: `sudo systemctl status gpt-oss`
2. Start server: `sudo systemctl start gpt-oss`
3. View logs: `sudo journalctl -u gpt-oss -n 50`