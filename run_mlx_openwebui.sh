#!/bin/bash

MODEL_NAME=""
LOG_FILE="mlx_server.log"
MLX_PID=0

# Cleanup function to kill the background server
cleanup() {
  echo "Cleaning up..."
  if [ $MLX_PID -ne 0 ] && ps -p $MLX_PID > /dev/null; then
    echo "Stopping MLX server (PID: $MLX_PID)..."
    kill $MLX_PID
    wait $MLX_PID 2>/dev/null # Wait for kill to complete, suppress errors
  fi
  # Optionally remove the log file on cleanup
  # rm -f "$LOG_FILE"
  echo "Cleanup finished."
}

# Set trap to call cleanup function on script exit or interruption
trap cleanup EXIT INT TERM

# Parse command-line arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --model)
            MODEL_NAME="$2"
            shift # past argument
            shift # past value
            ;;
        *)
            echo "Unknown parameter passed: $1"
            exit 1
            ;;
    esac
done

# Check if model name is provided
if [ -z "$MODEL_NAME" ]; then
  echo "Usage: $0 --model <model_name>"
  exit 1
fi

echo "Starting MLX LM Server with model: $MODEL_NAME on host 0.0.0.0:8000..."
echo "Server logs will be written to $LOG_FILE"
# Start MLX server in the background, redirecting stdout and stderr to the log file.
uv run --active mlx_lm.server --model "$MODEL_NAME" --host 0.0.0.0 --port 8000 > "$LOG_FILE" 2>&1 &

# Capture the PID of the background process
MLX_PID=$!

echo "Waiting a few seconds for MLX server to initialize (PID: $MLX_PID)..."
# Give the server a moment to start and potentially write initial logs/errors
sleep 5 # Adjust sleep time if needed

# Check if the MLX server process is still running
if ! ps -p $MLX_PID > /dev/null; then
  echo "MLX server failed to start. Check $LOG_FILE for details."
  exit 1
fi

# Check the log file for early errors (optional but helpful)
if grep -q -i "error" "$LOG_FILE"; then
    echo "Potential error detected in MLX server startup. Check $LOG_FILE."
    # Decide if you want to exit here or continue
fi

echo "MLX server started (PID: $MLX_PID). Logs are in $LOG_FILE."
echo "You can view the logs live in another terminal using: tail -f $LOG_FILE"

echo "Starting Open WebUI in the foreground..."
# Run docker-compose in the foreground. Logs will appear here.
# When this command exits (e.g., Ctrl+C), the trap will trigger cleanup.
docker-compose up open-webui

# The script will exit here after docker-compose finishes or is interrupted.
# The 'trap cleanup EXIT' will handle stopping the MLX server.
echo "Open WebUI process finished."
# No explicit exit needed, trap handles cleanup
