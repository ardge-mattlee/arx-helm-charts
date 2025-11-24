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
  --set llamacpp.model="Qwen/Qwen2.5-0.5B-Instruct-GGUF"
```

### With GPU Support

```bash
helm install my-llamacpp arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen2.5-0.5B-Instruct-GGUF" \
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
| `runtimeClassName` | Runtime class for GPU workloads | `""` |
| `kaischeduler.queue` | KAI scheduler queue name | `""` |
| `kaischeduler.gpuMemoryMiB` | GPU memory allocation in MiB | `""` |

## Examples

### Small Model with GPU

```bash
helm install qwen-small arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen2.5-0.5B-Instruct-GGUF" \
  --set runtimeClassName="nvidia"
```

### With KAI Scheduler for GPU Sharing

```bash
helm install shared-model arx-aimodel-llamacpp \
  --set llamacpp.model="Qwen/Qwen2.5-3B-Instruct-GGUF" \
  --set kaischeduler.queue="default" \
  --set kaischeduler.gpuMemoryMiB=8000
```

## License

MIT
