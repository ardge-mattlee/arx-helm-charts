# arx-aimodel-llamacpp

A Helm chart for deploying llama.cpp inference server with support for KAI scheduler.

## Description

llama.cpp is a lightweight, high-performance inference engine for Large Language Models (LLMs), providing efficient CPU and GPU execution with GGUF model format support. This chart deploys llama.cpp as a Kubernetes service for scalable AI inference with optional GPU sharing capabilities.

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- NVIDIA GPU with proper drivers and nvidia-runtime
- (Optional) KAI scheduler for GPU sharing
- (Optional) Prometheus Operator for metrics monitoring

## Installation

### Basic Installation

Install with a specific model from HuggingFace:

```bash
helm install my-llamacpp arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF"
```

## Configuration

### Key Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `llamacpp.model` | HuggingFace model ID (required) | `""` |
| `llamacpp.hfToken` | HuggingFace token for gated models | `""` |
| `llamacpp.gpuLayers` | Number of layers to offload to GPU (-1 for all) | `-1` |
| `llamacpp.contextSize` | Context size in tokens | `8192` |
| `image.tag` | Image tag (empty for auto-selection) | `""` |
| `autoImageSelection.enabled` | Enable automatic image selection | `true` |
| `runtimeClassName` | Runtime class for GPU workloads | `"nvidia"` |
| `persistence` | Persistent storage config (presence enables it) | `{}` |
| `persistence.existingClaim` | Existing PVC name | Required when persistence defined |
| `persistence.mountPath` | Mount path for model storage | `/root/.cache/llama.cpp` |
| `metrics` | Metrics config (presence enables metrics & ServiceMonitor) | `{}` |
| `metrics.interval` | Scrape interval | `30s` |
| `kaischeduler.queue` | KAI scheduler queue name | `""` |
| `kaischeduler.gpuMemoryMiB` | GPU memory allocation in MiB | `""` |

### Automatic Image Selection

The chart supports automatic image selection for heterogeneous clusters:

- **DGX Spark nodes** (NVIDIA Grace-Blackwell): Uses `ghcr.io/ardge-labs/llama-cpp-dgx-spark:server`
- **Standard x86 + NVIDIA GPU nodes**: Uses `ghcr.io/ggml-org/llama.cpp:server-cuda-b7083`

**Note:** The image tag is pinned to `server-cuda-b7083` because later versions output metrics in an incorrect format. This is the latest known working version with proper Prometheus metrics support.

To manually override the image, set `image.tag`:

```bash
helm install my-llamacpp arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF" \
  --set image.tag="server-rocm"  # For AMD GPUs
```

## Examples

### Small Model Deployment

```bash
helm install qwen-small arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF"
```

### With KAI Scheduler for GPU Sharing

```bash
helm install shared-model arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF" \
  --set kaischeduler.queue="default" \
  --set kaischeduler.gpuMemoryMiB=8000
```

### With Persistent Storage

Use an existing PVC to persist downloaded models across pod restarts:

```bash
helm install persistent-model arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF" \
  --set persistence.existingClaim="my-model-storage"
```

### With Prometheus Monitoring

Create a values file `values-with-monitoring.yaml`:

```yaml
llamacpp:
  model: "Qwen/Qwen3-0.6B-GGUF"

# Enable metrics by defining metrics section
# This automatically enables /metrics endpoint and ServiceMonitor
metrics:
  interval: 30s
  # PrometheusRule is enabled by default in shared mode
  # Model name is automatically detected from llamacpp.model
```

Then install:

```bash
helm install monitored-model arx-aimodel-llamacpp -f values-with-monitoring.yaml
```

**Note:** Simply defining the `metrics:` section enables both the /metrics endpoint and ServiceMonitor creation. PrometheusRule is enabled by default in shared mode.

The ServiceMonitor adds ARX platform standard labels to all metrics:
- `platform`: Platform identifier (default: "arx")
- `app_category`: Application category (default: "aimodel")
- `app_type`: Application type (default: "llamacpp")
- `model_name`: Model identifier
- `release`: Helm release name
- `namespace`, `pod`, `service`, `node`: Kubernetes metadata

### Production Setup with Persistence and Monitoring

Create a values file `values-production.yaml` that combines persistent storage and monitoring:

```yaml
llamacpp:
  model: "Qwen/Qwen3-0.6B-GGUF"

# Enable persistence by defining persistence section
persistence:
  existingClaim: "llama-models-pvc"

# Enable metrics by defining metrics section
metrics:
  interval: 30s
```

**Note:** The chart defaults to `release: kube-prometheus-stack` label for Prometheus Operator discovery. If your Prometheus Operator uses a different release name, override with:

```yaml
metrics:
  interval: 30s
  additionalLabels:
    release: your-prometheus-release-name
  prometheusRule:
    additionalLabels:
      release: your-prometheus-release-name
```

Then install:

```bash
helm install production-model arx-aimodel-llamacpp -f values-production.yaml
```

This setup provides:
- Persistent model caching (faster restarts)
- Full Prometheus metrics with metadata labels
- GPU acceleration (enabled by default)
- Production-ready health probes

## Testing and Verification

After deploying the chart, you can test and verify the deployment using the following commands.

### Port-Forward to Access the Server Locally

Forward the llama.cpp server port to your local machine:

```bash
kubectl port-forward svc/<release-name>-arx-aimodel-llamacpp 8080:8080
```

Example for the production setup:
```bash
kubectl port-forward svc/production-model-arx-aimodel-llamacpp 8080:8080
```

### Test the Inference API

Check server health:

```bash
curl http://localhost:8080/health
```

Test chat completion API (OpenAI-compatible):

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {
        "role": "system",
        "content": "You are a helpful assistant."
      },
      {
        "role": "user",
        "content": "Hello! Can you tell me a short joke?"
      }
    ],
    "temperature": 0.7,
    "max_tokens": 100
  }'
```

**Note:** The `model` field is optional for llama.cpp server as it uses the model specified during deployment.

### Verify Metrics Collection

View raw metrics endpoint:

```bash
curl http://localhost:8080/metrics
```

If you enabled metrics monitoring, verify Prometheus integration (assuming Prometheus is available at localhost:9090):

```bash
# Set Prometheus host (optional, defaults to localhost:9090)
export PROMETHEUS_HOST="${PROMETHEUS_HOST:-localhost:9090}"

# Check if llamacpp targets are being scraped
curl -s -G "http://$PROMETHEUS_HOST/api/v1/targets" | \
  jq '.data.activeTargets[] | select(.labels.job | contains("llamacpp")) | {job: .labels.job, health: .health, instance: .labels.instance}'

# List all deployed models
curl -s -G "http://$PROMETHEUS_HOST/api/v1/query" \
  --data-urlencode 'query=llamacpp:prompt_tokens_total{app_type="llamacpp"}' | \
  jq -r '.data.result[].metric.model_name' | sort -u

# Check metrics for a specific model
curl -s -G "http://$PROMETHEUS_HOST/api/v1/query" \
  --data-urlencode 'query=llamacpp:prompt_tokens_total{model_name="Qwen/Qwen3-0.6B-GGUF"}' | \
  jq '.data.result[0] | {model: .metric.model_name, tokens: .value[1]}'

# Query all ARX AI model metrics
curl -s -G "http://$PROMETHEUS_HOST/api/v1/query" \
  --data-urlencode 'query={platform="arx",app_category="aimodel",app_type="llamacpp"}' | \
  jq -r '.data.result[] | .metric.__name__' | sort -u

# Check active requests across all llamacpp instances
curl -s -G "http://$PROMETHEUS_HOST/api/v1/query" \
  --data-urlencode 'query=llamacpp:requests_processing{app_type="llamacpp"}' | \
  jq -r '.data.result[] | "Model: \(.metric.model_name), Active: \(.value[1])"'

# Calculate token generation rate over 5 minutes
curl -s -G "http://$PROMETHEUS_HOST/api/v1/query" \
  --data-urlencode 'query=sum(rate(llamacpp:tokens_predicted_total{app_category="aimodel"}[5m])) by (model_name)' | \
  jq -r '.data.result[] | "Model: \(.metric.model_name), Rate: \(.value[1]) tokens/s"'
```

**Metric Label Schema:**

All metrics include these standard labels for easy querying:
- `platform`: Platform identifier (default: "arx")
- `app_category`: Application category (default: "aimodel")
- `app_type`: Inference engine type (default: "llamacpp")
- `model_name`: Deployed model identifier (auto-detected from llamacpp.model)
- `release`: Helm release name
- `namespace`, `pod`, `service`, `node`: Kubernetes metadata

You can also verify in the Prometheus web UI at http://localhost:9090:
- **Status → Targets**: Check if the ServiceMonitor target is listed and healthy
- **Graph**: Query `llamacpp:prompt_tokens_total{app_type="llamacpp"}` to see all deployed models

## License

MIT
