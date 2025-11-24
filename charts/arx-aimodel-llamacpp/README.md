# arx-aimodel-llamacpp

A Helm chart for deploying llama.cpp inference server with support for KAI scheduler.

## Description

llama.cpp is a lightweight, high-performance inference engine for Large Language Models (LLMs), providing efficient CPU and GPU execution with GGUF model format support. This chart deploys llama.cpp as a Kubernetes service for scalable AI inference with optional GPU sharing capabilities.

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- (Optional) NVIDIA GPU with proper drivers and nvidia-runtime
- (Optional) KAI scheduler for GPU sharing

## Installation

### Basic Installation

Install with a specific model from HuggingFace:

```bash
helm install my-llamacpp arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF"
```

### With GPU Support

```bash
helm install my-llamacpp arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF" \
  --set runtimeClassName="nvidia" \
  --set resources.limits."nvidia\.com/gpu"=1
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
| `runtimeClassName` | Runtime class for GPU workloads | `""` |
| `persistence.enabled` | Enable persistent storage | `false` |
| `persistence.existingClaim` | Existing PVC name | `""` |
| `persistence.mountPath` | Mount path for model storage | `/root/.cache/llama.cpp` |
| `kaischeduler.queue` | KAI scheduler queue name | `""` |
| `kaischeduler.gpuMemoryMiB` | GPU memory allocation in MiB | `""` |

### Automatic Image Selection

The chart supports automatic image selection for heterogeneous clusters:

- **DGX Spark nodes** (NVIDIA Grace-Blackwell): Uses `ghcr.io/ardge-labs/llama-cpp-dgx-spark:server`
- **Standard x86 + NVIDIA GPU nodes**: Uses `ghcr.io/ggml-org/llama.cpp:server-cuda-b7083`

To manually override the image, set `image.tag`:

```bash
helm install my-llamacpp arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF" \
  --set image.tag="server-rocm"  # For AMD GPUs
```

## Examples

### Small Model with GPU

```bash
helm install qwen-small arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen3-0.6B-GGUF" \
  --set runtimeClassName="nvidia"
```

### With KAI Scheduler for GPU Sharing

```bash
helm install shared-model arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen2.5-3B-Instruct-GGUF" \
  --set kaischeduler.queue="default" \
  --set kaischeduler.gpuMemoryMiB=8000
```

### With Persistent Storage

Use an existing PVC to persist downloaded models across pod restarts:

```bash
helm install persistent-model arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen2.5-7B-Instruct-GGUF" \
  --set persistence.enabled=true \
  --set persistence.existingClaim="my-model-storage"
```

### With Prometheus Monitoring

Create a values file `values-with-monitoring.yaml`:

```yaml
llamacpp:
  model: "Qwen/Qwen2.5-3B-Instruct-GGUF"
  metrics: true  # Enable /metrics endpoint

metrics:
  serviceMonitor:
    enabled: true
    interval: 30s
    # Model name added as label to all metrics
    modelName: "qwen-3b"
  # PrometheusRule is enabled by default with shared mode
```

Then install:

```bash
helm install monitored-model arx-aimodel-llamacpp -f values-with-monitoring.yaml
```

**Note:** PrometheusRule is enabled by default in shared mode. It will only create resources when both `llamacpp.metrics=true` and `metrics.serviceMonitor.enabled=true`.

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
  model: "Qwen/Qwen2.5-7B-Instruct-GGUF"
  metrics: true  # Enable /metrics endpoint
  gpuLayers: -1
  contextSize: 8192

# Persist downloaded models
persistence:
  enabled: true
  existingClaim: "llama-models-pvc"
  mountPath: /root/.cache/llama.cpp

# Enable Prometheus monitoring
metrics:
  serviceMonitor:
    enabled: true
    interval: 30s
    modelName: "qwen-7b"
  # PrometheusRule is enabled by default

# GPU configuration
runtimeClassName: "nvidia"
resources:
  limits:
    nvidia.com/gpu: 1
  requests:
    cpu: 4000m
    memory: 16Gi
```

Then install:

```bash
helm install production-model arx-aimodel-llamacpp -f values-production.yaml
```

This setup provides:
- Persistent model caching (faster restarts)
- Full Prometheus metrics with metadata labels
- GPU acceleration with proper resource limits
- Production-ready health probes

## License

MIT
