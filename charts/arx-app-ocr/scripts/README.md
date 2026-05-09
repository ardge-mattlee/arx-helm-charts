# Arcor Helm 部署腳本

Arcor Helm chart 的部署輔助腳本，目標環境：245 ARX OS（k3s，`arx-isv` namespace）。

## 腳本清單

| 腳本 | 用途 |
|------|------|
| `install-arx-os.sh` | 安裝或升級 Arcor（helm upgrade --install） |
| `reinstall-arx-os.sh` | 移除後重裝，保留 model PVC（不重新下載模型） |
| `uninstall-arx-os.sh` | 移除 Arcor，可選擇是否一併刪除 model PVC |
| `activate-license.sh` | 啟用 Arcor license |

---

## install-arx-os.sh

### 用途

冪等式安裝或升級 Arcor。第一次執行為 `helm install`，之後執行為 `helm upgrade`，結果相同。

### 前置條件

- `helm` 已安裝
- `kubectl` 已安裝
- kubeconfig 已存至 `/app/tmp/0.kube-env/k3s-245.yaml`（未存時執行 `/fetching-k3s-kubeconfig` skill）
- secrets 已設定（見下方）

### Secrets 來源

腳本依序從以下位置讀取 secrets，環境變數優先於檔案：

1. 環境變數（手動 `export`）
2. `deployments/.env.sandbox`（自動載入，若檔案存在）

所需的環境變數：

```
ARCOR_ENCRYPTION_KEY
ARCOR_JWT_SECRETKEY
ARCOR_DATABASE_PASSWORD
ARCOR_MCP_API_KEYS
ARCOR_LICENSE_KEYGEN_ACCOUNT_ID
ARCOR_LICENSE_KEYGEN_PRODUCT_ID
ARCOR_LICENSE_KEYGEN_PUBLIC_KEY
```

### 使用方式

```bash
# 標準安裝（NodePort 31000，讀 .env.sandbox）
./install-arx-os.sh

# dry-run 預覽 helm template
./install-arx-os.sh --dry-run

# 不開 NodePort，使用 ClusterIP（需 port-forward 才能連線）
./install-arx-os.sh --no-nodeport

# 指定 kubeconfig 路徑
./install-arx-os.sh --kubeconfig /path/to/k3s.yaml
```

### 部署完成後

```
# 直接存取（預設 NodePort）
http://192.168.5.245:31000

# health check
curl http://192.168.5.245:31000/api/v1/health
```

### 注意事項

- **首次安裝**：AI 模型（qwen35 ~27 GB、paddleocr-vl）需從 HuggingFace 下載，initContainer 約需 10–30 分鐘。`arcor-arcor` pod 會先 Ready，AI pod 在背景繼續下載。
- **升級**：直接再次執行 `./install-arx-os.sh`，helm upgrade 會就地更新，model PVC 不受影響。

---

## reinstall-arx-os.sh

### 用途

先移除現有 Arcor，再重新安裝，全程保留 model PVC。適用於需要乾淨重裝但不想等待模型重新下載（~35 GB）的情境。

接受與 `install-arx-os.sh` 相同的旗標，並透傳給安裝步驟。

### 使用方式

```bash
# 標準重裝（保留 model PVC，NodePort 31000）
./reinstall-arx-os.sh

# dry-run 預覽（不實際執行）
./reinstall-arx-os.sh --dry-run

# 不開 NodePort
./reinstall-arx-os.sh --no-nodeport

# 指定 kubeconfig
./reinstall-arx-os.sh --kubeconfig /path/to/k3s.yaml
```

---

## uninstall-arx-os.sh

### 用途

移除 Arcor helm release。預設保留 model PVC（`arcor-qwen35-model`、`arcor-paddleocr-vl-model`），帶 `--with-models` 旗標可一併刪除。

### 使用方式

```bash
# 僅移除 helm release，保留 model PVC
./uninstall-arx-os.sh

# 一併刪除 model PVC（下次安裝需重新下載 ~35 GB）
./uninstall-arx-os.sh --with-models

# 指定 kubeconfig
./uninstall-arx-os.sh --kubeconfig /path/to/k3s.yaml
```

### 預期輸出

```
=== Arcor ARX OS Uninstall ===
Namespace:   arx-isv
Release:     arcor
Model PVCs:  preserved (use --with-models to delete)

=== Running helm uninstall ===
Helm release "arcor" uninstalled.

=== Uninstall complete ===
Remaining PVCs in namespace arx-isv:
NAME                      STATUS   ...
arcor-qwen35-model        Bound    ...
arcor-paddleocr-vl-model  Bound    ...
```

---

## activate-license.sh

### 用途

啟用 Arcor license，並驗證啟用狀態。不需要 kubeconfig，直接透過 NodePort 存取。

### 前置條件

- `arcor`（arcor-cli）已安裝
- Arcor service 可連線（預設 `http://192.168.5.245:31000`）

### 使用方式

```bash
# 標準啟用
./activate-license.sh 542BB6-CE4A59-E6100E-43A426-A53C89-V3

# 指定不同的 server URL
./activate-license.sh --server http://192.168.5.245:31000 542BB6-CE4A59-E6100E-43A426-A53C89-V3

# 透過環境變數指定 server
SERVER=http://192.168.5.245:31000 ./activate-license.sh 542BB6-CE4A59-E6100E-43A426-A53C89-V3
```

### 預期輸出

```
Server: http://192.168.5.245:31000
Activating license...
STATE  FINGERPRINT
VALID  81712bcc

Verifying license status...
{
  "state": "VALID"
}
```

---

## 完整部署流程

```bash
# 1. 取得 kubeconfig（若尚未取得）
#    → 執行 /fetching-k3s-kubeconfig skill

# 2. 安裝 Arcor
./install-arx-os.sh

# 3. 啟用 license
./activate-license.sh 542BB6-CE4A59-E6100E-43A426-A53C89-V3

# 4. 確認所有 pod 狀態
kubectl get pods -n arx-isv --kubeconfig /app/tmp/0.kube-env/k3s-245.yaml
```
