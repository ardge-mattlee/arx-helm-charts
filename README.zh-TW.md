# ARX Helm Charts

*[English](README.md) | [繁體中文](README.zh-TW.md)*

ARX 基礎架構的生產級 Helm charts：Flux GitOps、Kubernetes operators 和雲原生工具。

## 可用 Charts

| Chart | 版本 | 描述 |
|-------|------|------|
| [arx-flux](./charts/arx-flux/) | 1.0.0 | 整合內部 Git 伺服器的 Flux GitOps 控制器 |

### arx-flux 功能

- ✅ **完整的 GitOps 設定**：Flux 控制器與內部 Git 伺服器
- ✅ **零配置**：SSH 金鑰和密鑰自動生成
- ✅ **生產就緒**：安全上下文、RBAC 和資源限制
- ✅ **Web 介面**：內建 cgit 用於存儲庫瀏覽

## 快速開始

```bash
# 從 OCI registry 安裝 chart
helm install my-release oci://ghcr.io/ardge-labs/charts/<chart-name>

# 範例：安裝 arx-flux
helm install my-gitops oci://ghcr.io/ardge-labs/charts/arx-flux \
  --version 1.0.0 \
  --namespace flux-system \
  --create-namespace
```

## 本地開發

```bash
# 複製此儲存庫
git clone https://github.com/ardge-labs/arx-helm-charts.git
cd arx-helm-charts

# 透過 mise 安裝工具
mise install

# Lint charts
helm lint charts/<chart-name>/

# 測試 chart 模板化
helm template test charts/<chart-name>/ --debug

# 從本地安裝
helm install my-release ./charts/<chart-name>/ \
  --namespace <namespace> \
  --create-namespace
```

## CI/CD 管道

此儲存庫使用 GitHub Actions 進行自動化 chart 驗證和發布：

- **Chart 驗證**：在 PR 和 push 時執行，驗證 chart 結構和語法
- **發布 Charts**：當變更合併時自動發布 charts 到 GHCR

### 手動工作流程

```bash
# 手動觸發驗證
# 前往 Actions → Chart Validation → Run workflow

# 手動觸發發布
# 前往 Actions → Release Charts → Run workflow
```

## 貢獻

1. Fork 此儲存庫
2. 建立功能分支 (`git checkout -b feature/amazing-feature`)
3. 如需要，更新 `Chart.yaml` 中的 chart 版本
4. 提交變更 (`git commit -m 'Add amazing feature'`)
5. 推送到分支 (`git push origin feature/amazing-feature`)
6. 開啟 Pull Request（觸發自動驗證）

## 使用 Flux

透過 Flux GitOps 安裝 charts：

```yaml
apiVersion: source.toolkit.fluxcd.io/v1beta2
kind: HelmRepository
metadata:
  name: ardge-charts
  namespace: flux-system
spec:
  type: oci
  url: oci://ghcr.io/ardge-labs/charts
  interval: 5m
---
apiVersion: helm.toolkit.fluxcd.io/v2beta1
kind: HelmRelease
metadata:
  name: arx-flux
  namespace: flux-system
spec:
  interval: 5m
  chart:
    spec:
      chart: arx-flux
      version: 1.0.0
      sourceRef:
        kind: HelmRepository
        name: ardge-charts
```

## 授權條款

本專案採用專有授權條款 - 詳細資訊請參閱 [LICENSE](LICENSE) 檔案。