# LLM Local Server with MLX and Open WebUI

This project sets up a local environment to run Large Language Models (LLMs) using the MLX framework and interact with them through the Open WebUI interface.

## Prerequisites

-   [Docker](https://docs.docker.com/get-docker/) and [Docker Compose](https://docs.docker.com/compose/install/)
-   [Flox](https://flox.dev/docs/getting-started/installing-flox/)
-   [uv](https://github.com/astral-sh/uv) (will be installed via Flox)

## Setup

1.  **Install Flox:**
    If you haven't already, install Flox by following the instructions [here](https://flox.dev/docs/getting-started/installing-flox/).

2.  **Activate Flox Environment:**
    Navigate to the project directory (`llm-local-server`) in your terminal and activate the Flox environment. This will install `uv` and other necessary tools defined in the `flox.nix` file (if one exists).
    ```bash
    cd llm-local-server
    flox activate
    ```

3.  **Install Python Dependencies:**
    Use `uv` to sync the Python dependencies listed in `requirements.txt` or `pyproject.toml`.
    ```bash
    uv sync
    ```
    *(Note: Make sure you have a `requirements.txt` or `pyproject.toml` file with `mlx-lm` listed).*

4.  **Make the Script Executable:**
    Grant execution permissions to the run script.
    ```bash
    chmod +x run_mlx_openwebui.sh
    ```

## Running the Server and UI

1.  **Execute the Run Script:**
    Run the script, providing the name of the MLX model you want to load as an argument. Replace `<your_model_name>` with the actual model identifier (e.g., `mlx-community/Mistral-7B-Instruct-v0.2`).
    ```bash
    ./run_mlx_openwebui.sh <your_model_name>
    ```

    This script will:
    *   Start the Open WebUI container in the background using `docker compose`. The `docker-compose.yml` file maps host port 3000 to the container's port 8080 and uses `host.docker.internal` to allow the container to communicate back to the MLX server running on your host machine.
    *   Open a **new terminal window** and start the MLX LM server, loading the specified model and listening on port 8000.

2.  **Access Open WebUI:**
    Open your web browser and navigate to `http://localhost:3000` (as mapped in the `docker-compose.yml`).

3.  **Configure Open WebUI:**
    *   In Open WebUI, go to Settings -> Connections.
    *   Set the API Base URL to `http://host.docker.internal:8000/v1`. (Open WebUI, running inside Docker, will use this URL to connect to the MLX server running on your host machine thanks to the `extra_hosts` setting in `docker-compose.yml`).
    *   You should now be able to select and interact with your locally running model.

## Available Models (Examples < 70B Parameters)

You can use various models compatible with `mlx-lm`. Here are a few examples, many found under the `mlx-community` organization on Hugging Face:

*   `mlx-community/Mistral-7B-Instruct-v0.3-4bit` (Default in `run_mlx_openwebui.sh`)
*   `mlx-community/stablelm-2-zephyr-1_6b-4bit` ([Link](https://huggingface.co/mlx-community/stablelm-2-zephyr-1_6b-4bit))
*   `mlx-community/Phi-3-mini-4k-instruct-4bit`
*   `mlx-community/Meta-Llama-3-8B-Instruct-4bit`
*   `ucheog/h2o-danube2-1.8b-chat-MLX-4bit` ([Link](https://huggingface.co/ucheog/h2o-danube2-1.8b-chat-MLX-4bit))

**Finding More Models:**

*   Search on [Hugging Face Hub](https://huggingface.co/models).
*   Look for models specifically converted for MLX (often indicated by `-MLX` or `-4bit` in the name).
*   Check the model card for compatibility with `mlx-lm` and ensure the parameter count is below your desired threshold (e.g., 70B).
*   The `mlx-community` organization is a good starting point.

## Stopping Services

1.  **Stop MLX Server:**
    Close the terminal window where the `uv run mlx_lm.server...` command is running, or press `Ctrl+C` in that window.

2.  **Stop Open WebUI:**
    Run the following command in the project directory (using the modern `docker compose` syntax):
    ```bash
    docker compose down
    ```
