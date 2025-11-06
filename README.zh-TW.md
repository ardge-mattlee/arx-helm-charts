# ARX Helm Charts

*[English](README.md) | [繁體中文](README.zh-TW.md)*

為 ARX 基礎架構提供生產就緒的 Helm Charts：Flux GitOps、Kubernetes 操作器及雲原生工具。

## 可用 Charts

| Chart | 版本 | 描述 |
|-------|-----|-----|
| [arx-app-argent](./charts/arx-app-argent/) | 0.1.0 | AI 知識管理代理 - 整合 R2R 與管理介面的完整 RAG 系統 |
| [arx-flux](./charts/arx-flux/) | 1.0.2 | 整合內部 Git 伺服器的 Flux GitOps 控制器 |
| [arx-llm-gateway](./charts/arx-llm-gateway/) | 0.1.0 | 用於管理 ARX 平台大型語言模型請求的 LLM 閘道 |
| [arx-operator-apps](./charts/arx-operator-apps/) | 0.1.0 | 用於管理 ARX 平台應用程式的 Kubernetes 操作器 |
| [arx-operator-models](./charts/arx-operator-models/) | 0.2.0 | 用於管理 ARX 平台 AI 模型的 Kubernetes 操作器 |
| [arx-operator-device](./charts/arx-operator-device/) | 0.1.0 | 用於在 ARX 平台上管理運算裝置 (GPU, NPU, TPU, FPGA) 的 Kubernetes 操作器 |
| [arx-platform-api](./charts/arx-platform-api/) | 0.1.0 | ARX 平台基礎架構的後端 API 服務 |
| [arx-platform-core](./charts/arx-platform-core/) | 0.1.0 | ARX 平台基礎架構的核心應用服務 |
| [arx-platform-web](./charts/arx-platform-web/) | 0.1.0 | ARX 平台使用者界面的靜態網頁前端 |
| [arx-sandbox](./charts/arx-sandbox/) | 0.2.0 | Portainer 沙箱環境，搭載 Docker-in-Docker 用於隔離容器開發 |

### Chart 功能

#### arx-app-argent
- ✅ **完整的 RAG 系統**：功能完整的檢索增強生成平台
- ✅ **R2R 整合**：SciPhi R2R 引擎用於文件處理與檢索
- ✅ **向量資料庫**：搭載 pgvector 擴充套件的 PostgreSQL
- ✅ **管理介面**：用於知識庫管理的後端 API
- ✅ **網頁儀表板**：用於 R2R 和內容管理的使用者友善介面
- ✅ **生產就緒**：健康檢查、持久化儲存及資源管理

#### arx-flux
- ✅ **完整的 GitOps 設定**：整合內部 Git 伺服器的 Flux 控制器
- ✅ **零設定**：SSH 金鑰和密鑰自動產生
- ✅ **生產就緒**：安全上下文、RBAC 和資源限制
- ✅ **網頁介面**：內建 cgit 用於存放庫瀏覽

#### arx-llm-gateway
- ✅ **LLM 請求管理**：統一 AI 模型存取的閘道
- ✅ **生產就緒部署**：資源管理和健康檢查
- ✅ **零設定**：立即部署的合理預設值
- ✅ **可設定資源**：可自訂的 CPU 和記憶體配置

#### arx-operator-apps
- ✅ **Kubernetes 操作器**：完整的 Application 自定義資源管理操作器
- ✅ **自定義資源定義**：`applications.apps.arx.ardge.com/v1alpha1`
- ✅ **全面的 RBAC**：具有多種權限等級的角色式存取控制
- ✅ **Prometheus 指標**：內建監控指標端點
- ✅ **健康監控**：存活和就緒探測

#### arx-operator-models
- ✅ **AI 模型操作器**：用於 AI 模型生命週期管理的 Kubernetes 操作器
- ✅ **資源管理**：模型部署的高效資源配置
- ✅ **全面的 RBAC**：安全的角色式存取控制
- ✅ **Prometheus 指標**：內建指標端點（連接埠 8443）
- ✅ **生產安全性**：非 root 執行，最小權限

#### arx-operator-device
- ✅ **裝置操作器**：用於運算裝置管理 (GPU, NPU, TPU, FPGA) 的 Kubernetes 操作器
- ✅ **資源管理**：運算裝置的高效配置與排程
- ✅ **全面的 RBAC**：安全的角色式存取控制
- ✅ **Prometheus 指標**：內建指標端點（連接埠 8443）
- ✅ **生產安全性**：非 root 執行，最小權限

#### arx-platform-api
- ✅ **後端 API 服務**：用於 ARX 平台資料管理的 REST API
- ✅ **資料庫整合**：PostgreSQL 連線與自動化架構管理
- ✅ **GitOps 整合**：基於 Flux 的應用程式與 AI 模型聲明式部署
- ✅ **持久化儲存**：應用程式資料的檔案儲存
- ✅ **零設定**：立即部署的合理預設值

#### arx-platform-core
- ✅ **核心平台服務**：重要的 ARX 基礎架構管理
- ✅ **生產就緒部署**：資源管理和健康檢查
- ✅ **零設定**：立即部署的合理預設值
- ✅ **可設定資源**：可自訂的 CPU 和記憶體配置

#### arx-platform-web
- ✅ **靜態網頁前端**：ARX 平台使用者界面
- ✅ **輕量化部署**：針對靜態內容服務最佳化
- ✅ **最小資源**：網頁伺服器的高效資源使用
- ✅ **生產就緒**：安全上下文和健康監控

#### arx-sandbox
- ✅ **Docker-in-Docker**：特權 DIND (docker:28.5.1-dind) 提供完整容器管理
- ✅ **Portainer 介面**：非特權容器 (portainer-ce:2.33.3-alpine) 以 uid=1000 執行
- ✅ **儲存空間**：Docker 映像/容器 50Gi，Portainer 設定 1Gi
- ✅ **資源配置**：DIND 4Gi 內存 + 2000m CPU，Portainer 512Mi 內存 + 500m CPU
- ⚠️ **僅限信任環境**：單一租戶開發使用，不適用於生產環境或多租戶環境

### 所有 Charts 包含
- ✅ **全面測試**：使用 helm-unittest 框架的單元測試
- ✅ **CI/CD 就緒**：自動驗證和安全掃描
- ✅ **安全最佳實務**：非 root 執行，最小權限
- ✅ **架構驗證**：values 的 JSON 架構驗證

## 快速開始

```bash
# 從 OCI 儲存庫安裝或升級 chart
helm upgrade --install my-release oci://ghcr.io/ardge-labs/charts/<chart-name>

# 範例：安裝/升級 arx-app-argent
helm upgrade --install arx-app-argent oci://ghcr.io/ardge-labs/charts/arx-app-argent \
  --namespace arx-apps \
  --create-namespace \
  --set r2r.env.openaiApiKey="your-openai-api-key"

# 範例：安裝/升級 arx-flux
helm upgrade --install arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --version 1.0.2 \
  --namespace flux-system \
  --create-namespace

# 範例：安裝/升級 arx-llm-gateway
helm upgrade --install arx-llm-gateway oci://ghcr.io/ardge-labs/charts/arx-llm-gateway \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-operator-apps
helm upgrade --install arx-operator-apps oci://ghcr.io/ardge-labs/charts/arx-operator-apps \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-operator-models
helm upgrade --install arx-operator-models oci://ghcr.io/ardge-labs/charts/arx-operator-models \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-operator-device
helm upgrade --install arx-operator-device oci://ghcr.io/ardge-labs/charts/arx-operator-device \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-platform-api
helm upgrade --install arx-platform-api oci://ghcr.io/ardge-labs/charts/arx-platform-api \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-platform-core
helm upgrade --install arx-platform-core oci://ghcr.io/ardge-labs/charts/arx-platform-core \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-platform-web
helm upgrade --install arx-platform-web oci://ghcr.io/ardge-labs/charts/arx-platform-web \
  --namespace arx-system \
  --create-namespace

# 範例：安裝/升級 arx-sandbox (⚠️ 僅限信任環境)
helm upgrade --install arx-sandbox oci://ghcr.io/ardge-labs/charts/arx-sandbox \
  --namespace arx-sandbox \
  --create-namespace
```

## 本地開發

```bash
# 複製此儲存庫
git clone https://github.com/ardge-labs/arx-helm-charts.git
cd arx-helm-charts

# 透過 mise 安裝工具
mise install

# 檢查 charts
helm lint charts/<chart-name>/

# 執行單元測試 (需要時安裝外掛)
helm plugin install https://github.com/helm-unittest/helm-unittest.git
helm unittest charts/<chart-name>/

# 測試 chart 模板
helm template test charts/<chart-name>/ --debug

# 從本地安裝/升級
helm upgrade --install my-release ./charts/<chart-name>/ \
  --namespace <namespace> \
  --create-namespace
```

## CI/CD 流水線

此儲存庫使用 GitHub Actions 進行自動化 chart 驗證和發佈：

- **Chart 驗證**：包括結構、語法、單元測試和安全掃描的全面驗證
- **發佈 Charts**：當變更合併時，自動發佈已驗證的 charts 到 GHCR

### 手動工作流程

```bash
# 手動觸發驗證
# 前往 Actions → Chart Validation → Run workflow

# 手動觸發發佈
# 前往 Actions → Release Charts → Run workflow
```

## 貢獻

1. Fork 儲存庫
2. 建立你的功能分支 (`git checkout -b feature/amazing-feature`)
3. 如需要，更新 `Chart.yaml` 中的 chart 版本
4. 提交你的變更 (`git commit -m 'Add amazing feature'`)
5. 推送到分支 (`git push origin feature/amazing-feature`)
6. 開啟 Pull Request (觸發自動驗證)

## 與 Flux 一起使用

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
      version: 1.0.2
      sourceRef:
        kind: HelmRepository
        name: ardge-charts
```

## 授權條款

此專案採用專有授權條款 - 詳情請參閱 [LICENSE](LICENSE) 檔案。
