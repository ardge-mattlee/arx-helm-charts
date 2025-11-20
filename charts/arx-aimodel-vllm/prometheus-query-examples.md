# Prometheus Metrics Query Examples for vLLM

This document provides curl examples to query Prometheus metrics for vLLM deployments.

## Basic Setup

First, you need to access your Prometheus server. Assuming it's running in your cluster:

```bash
# Port-forward Prometheus (adjust namespace/pod name as needed)
kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090
```

Or if you have a different Prometheus setup:
```bash
# Find your Prometheus service
kubectl get svc -n monitoring | grep prometheus
```

## Instant Query Examples

### 1. Current Request Rate
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:request_rate'
```

### 2. Current Running Requests
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:num_requests_running'
```

### 3. Cache Utilization Percentage
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:cache_utilization_percent'
```

### 4. E2E Latency P95
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:e2e_latency_p95'
```

### 5. Filter by Release Name
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:request_rate{release="vllm-test"}'
```

### 6. Filter by Model Name
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:token_generation_rate{model_name="Qwen/Qwen3-0.6B-FP8"}'
```

## Range Query Examples (Time Series)

### 7. Request Rate Over Last Hour
```bash
curl -G 'http://localhost:9090/api/v1/query_range' \
  --data-urlencode 'query=vllm:request_rate' \
  --data-urlencode 'start=2025-11-20T18:00:00Z' \
  --data-urlencode 'end=2025-11-20T19:00:00Z' \
  --data-urlencode 'step=15s'
```

### 8. Latency Over Last 30 Minutes (Relative Time)
```bash
curl -G 'http://localhost:9090/api/v1/query_range' \
  --data-urlencode 'query=vllm:e2e_latency_p95' \
  --data-urlencode "start=$(date -u -d '30 minutes ago' +%Y-%m-%dT%H:%M:%SZ)" \
  --data-urlencode "end=$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --data-urlencode 'step=30s'
```

## Raw Metrics Queries

### 9. Total Prompt Tokens
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:prompt_tokens_total'
```

### 10. Total Generation Tokens
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:generation_tokens_total'
```

### 11. Request Success Total
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:request_success_total'
```

### 12. KV Cache Usage (Fraction)
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:kv_cache_usage_perc'
```

## Pretty Output with jq

### 13. Pretty-print JSON Response
```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:request_rate' | jq '.'
```

### 14. Extract Only Value
```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:e2e_latency_p95' | jq '.data.result[0].value[1]'
```

### 15. Extract All Labels and Values
```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:request_rate' | \
  jq '.data.result[] | {metric: .metric, value: .value[1]}'
```

## Advanced Queries

### 16. Aggregation - Total Requests Across All Instances
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=sum(vllm:num_requests_running)'
```

### 17. Calculate Tokens Per Request
```bash
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=rate(vllm:generation_tokens_total[5m]) / rate(vllm:request_success_total[5m])'
```

### 18. Multiple Metrics at Once
```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query={__name__=~"vllm:(request_rate|token_generation_rate|e2e_latency_p95)"}' | \
  jq '.data.result[] | {name: .metric.__name__, value: .value[1]}'
```

## Query All Available vLLM Metrics

### 19. List All vLLM Metrics
```bash
curl -s -G 'http://localhost:9090/api/v1/label/__name__/values' | \
  jq '.data[] | select(startswith("vllm:"))'
```

### 20. Get Metadata for All vLLM Metrics
```bash
curl -s -G 'http://localhost:9090/api/v1/metadata' | \
  jq '.data | to_entries[] | select(.key | startswith("vllm:"))'
```

## Direct Metrics Endpoint (vLLM Service)

### 21. Query vLLM /metrics Endpoint Directly
```bash
# Port-forward vLLM service
kubectl port-forward svc/vllm-test-arx-aimodel-vllm 8000:8000

# Curl the raw metrics
curl http://localhost:8000/metrics
```

### 22. Filter Raw Metrics
```bash
curl -s http://localhost:8000/metrics | grep "vllm:request"
```

### 23. Get Specific Metric from vLLM
```bash
curl -s http://localhost:8000/metrics | grep "vllm:e2e_request_latency_seconds"
```

## Response Format

A typical response looks like:
```json
{
  "status": "success",
  "data": {
    "resultType": "vector",
    "result": [
      {
        "metric": {
          "__name__": "vllm:request_rate",
          "app_category": "aimodel",
          "app_type": "vllm",
          "model_name": "Qwen/Qwen3-0.6B-FP8",
          "namespace": "default",
          "platform": "arx",
          "release": "vllm-test"
        },
        "value": [1732119600, "1.234"]
      }
    ]
  }
}
```

## Available Recording Rules

The PrometheusRule creates the following pre-computed metrics:

### Throughput Metrics
- `vllm:request_rate` - Requests per second
- `vllm:token_generation_rate` - Tokens generated per second
- `vllm:prompt_token_rate` - Prompt tokens processed per second

### Latency Percentiles
- `vllm:ttft_p50`, `vllm:ttft_p95`, `vllm:ttft_p99` - Time to First Token
- `vllm:itl_p50`, `vllm:itl_p95`, `vllm:itl_p99` - Inter-Token Latency
- `vllm:e2e_latency_p50`, `vllm:e2e_latency_p95`, `vllm:e2e_latency_p99` - End-to-End Latency
- `vllm:queue_time_p50`, `vllm:queue_time_p95`, `vllm:queue_time_p99` - Queue Time

### Resource & Performance
- `vllm:cache_utilization_percent` - KV cache utilization (0-100%)
- `vllm:prefix_cache_hit_rate` - Prefix cache hit rate
- `vllm:preemption_rate` - Request preemption rate
- `vllm:avg_queue_depth` - Average queue depth
- `vllm:avg_concurrent_requests` - Average concurrent requests

## Raw vLLM Metrics

These metrics are exposed directly by vLLM via the `/metrics` endpoint:

### Request Metrics
- `vllm:num_requests_running` - Current running requests (Gauge)
- `vllm:num_requests_waiting` - Current queued requests (Gauge)
- `vllm:request_success_total` - Finished requests by finish reason (Counter)
- `vllm:prompt_tokens_total` - Total prompt tokens processed (Counter)
- `vllm:generation_tokens_total` - Total tokens generated (Counter)

### Cache Metrics
- `vllm:kv_cache_usage_perc` - KV cache utilization fraction (0-1) (Gauge)
- `vllm:prefix_cache_queries` - Prefix cache queries (Counter)
- `vllm:prefix_cache_hits` - Prefix cache hits (Counter)
- `vllm:num_preemptions_total` - Number of preemptions (Counter)

### Latency Histograms
- `vllm:time_to_first_token_seconds` - TTFT histogram
- `vllm:inter_token_latency_seconds` - Inter-token latency histogram
- `vllm:e2e_request_latency_seconds` - End-to-end latency histogram
- `vllm:request_queue_time_seconds` - Queue time histogram
- `vllm:request_inference_time_seconds` - Inference time histogram
- `vllm:request_prefill_time_seconds` - Prefill time histogram
- `vllm:request_decode_time_seconds` - Decode time histogram

## Useful Dashboard Queries

### Request Success Rate
```bash
# Success rate over 5 minutes
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=rate(vllm:request_success_total[5m])'

# Success rate by finish reason
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=sum by (finish_reason) (rate(vllm:request_success_total[5m]))'
```

### Tokens Per Request
```bash
# Average prompt tokens per request
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=rate(vllm:prompt_tokens_total[5m]) / rate(vllm:request_success_total[5m])'

# Average generated tokens per request
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=rate(vllm:generation_tokens_total[5m]) / rate(vllm:request_success_total[5m])'
```

### System Load
```bash
# Current system utilization
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:num_requests_running + vllm:num_requests_waiting'

# Cache pressure
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=vllm:cache_utilization_percent > 90'
```

### Performance Trends
```bash
# TTFT trend over time
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=avg_over_time(vllm:ttft_p95[1h])'

# Request rate trend
curl -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=avg_over_time(vllm:request_rate[1h])'
```

## Alert Examples

```promql
# High latency alert
vllm:e2e_latency_p95 > 5

# High queue depth alert
vllm:avg_queue_depth > 10

# Cache saturation alert
vllm:cache_utilization_percent > 95

# High preemption rate
vllm:preemption_rate > 1
```

These queries can be used in:
- **Prometheus UI**: Direct query execution
- **Grafana**: Dashboard panels and variables
- **Alertmanager**: Alert rules
- **Scripts**: Automated monitoring and alerting

All recording rules update every 30 seconds (as configured), providing near real-time metrics!
