#!/bin/bash
set -e

OLLAMA_BASE="${OLLAMA_HOST:-http://ollama:11434}"
OLLAMA_V1="$OLLAMA_BASE/v1"
# gemma4 = recommended local model (~16GB VRAM). Change to e.g. qwen3.6 if you have more VRAM.
MODEL="${MODEL:-gemma4}"

echo "⏳ Waiting for Ollama at $OLLAMA_BASE..."
until curl -sf "$OLLAMA_BASE/api/tags" > /dev/null 2>&1; do
  sleep 3
done
echo "✅ Ollama is ready."

echo "📥 Pulling model: $MODEL (large download on first run)..."
curl -s "$OLLAMA_BASE/api/pull" \
  -H "Content-Type: application/json" \
  -d "{\"model\":\"$MODEL\"}"
echo ""

# Check if Hermes has already been configured
if [ ! -f /root/.hermes/config.json ]; then
  echo "⚙️  First run — configuring Hermes to use Ollama..."
  echo "   Run this to finish setup interactively:"
  echo ""
  echo "     docker exec -it hermes-agent hermes setup"
  echo ""
  echo "   When prompted:"
  echo "     - Choose 'More providers...' → 'Custom endpoint'"
  echo "     - API base URL: $OLLAMA_V1"
  echo "     - API key: (leave blank)"
  echo "     - Model: $MODEL"
  echo ""
  echo "   Waiting for config to appear... (run hermes setup in another terminal)"
  until [ -f /root/.hermes/config.json ]; do
    sleep 5
  done
fi

echo "🚀 Launching Hermes..."
exec hermes chat
