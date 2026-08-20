# gpu-cluster-simulation-demo

Wrapper scripts run the bundled [GPU Cluster Simulator](gpu-cluster-simulation) Git submodule locally on port 3038. The app is an interactive tutorial for GPU cluster parallelism, Ray orchestration, and vLLM inference metrics with real-time visualizations.

## Run on port 3038

1. **Initialize the submodule** (first clone):

```bash
git submodule update --init --recursive
```

2. **Port and public config** — create a `.env` file in this directory (optional; defaults to port 3038):

```bash
PORT=3038
APP_URL=http://localhost:3038
```

3. **API keys** — create a `.secrets` file (gitignored) with your Gemini key for LIVE mode and the AI tutor chat:

```bash
GEMINI_API_KEY=your_api_key_here
```

See [gpu-cluster-simulation/docs/how-to-setup-endpoint.md](gpu-cluster-simulation/docs/how-to-setup-endpoint.md) for more on LIVE mode.

4. From this directory:

```bash
./run-3038.sh
```

This frees anything already listening on `PORT`, raises the open-file descriptor limit where allowed, starts Vite in the background, and writes `logs/vite-3038.pid`. Dependencies install via `./install.sh` when `node_modules` is missing, or with `REINSTALL=1 ./run-3038.sh`.

Logs append to `logs/vite-3038.log`. In another terminal:

```bash
./log-monitoring.sh
```

Requires Node.js and npm.

## Submodule only

To run the app directly inside the submodule instead of the wrapper:

```bash
cd gpu-cluster-simulation
npm install
echo 'GEMINI_API_KEY=your_api_key_here' > .env.local
npm run dev
```

## Run with Docker Compose

You can also run the application using **Docker Compose** in either production or development mode.

### Prerequisites

Create a `.env` or `.secrets` file in the root directory (optional, but needed for Gemini API key):

```bash
GEMINI_API_KEY=your_api_key_here
PORT=3038
```

### Production / Preview Mode

Builds and runs the optimized production version of the application:

```bash
docker compose up --build gpu-cluster-simulation
```

### Development Mode

Runs the application with a development server and mounts the local files so changes are hot-reloaded (HMR) in real-time:

```bash
docker compose up --build gpu-cluster-simulation-dev
```

The app will be accessible at `http://localhost:3038` (or the `PORT` specified in your `.env` file).

