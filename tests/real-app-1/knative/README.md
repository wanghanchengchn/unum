# Unum real-app-1 on Knative

这是 real-app-1 的 Knative 部署配置，包含 7 个链式函数：A→B→C→D→E→F→G

## 快速部署（3步）

```bash
# 进入 real-app-1 目录
cd /users/wanghc/unum/tests/real-app-1

# 第1步：构建应用
./knative/build.sh

# 第2步：构建 Docker 镜像
./knative/docker-build.sh

# 第3步：完整部署到 Knative（推荐）
./knative/deploy-complete.sh
```

## 测试运行

部署完成后，测试整个工作流：

```bash
# 获取 Function A 的 URL
A_URL=$(kubectl get ksvc unum-real-app-1-a -n default -o jsonpath='{.status.url}')

# 调用 Function A（会自动链式调用所有函数）
curl -X POST $A_URL \
  -H 'Content-Type: application/json' \
  -d '{"Data":{"Source":"http","Value":"test"}}'
```

**预期输出**：应该包含 `test-A-B-C-D-E-F-G`（7个函数的链式结果）

## 文件说明

```
knative/
├── README.md              # 本文档
├── build.sh               # 构建脚本：编译 Unum IR，复制文件
├── docker-build.sh        # Docker 构建脚本（构建并推送 7 个镜像）
├── deploy.sh              # 基础部署脚本
├── deploy-complete.sh     # 完整部署脚本（推荐使用）
├── flask_wrapper.py       # Flask HTTP 包装器
├── Dockerfile.template    # Docker 镜像模板
├── service-A.yaml         # Function A 的 Knative 服务定义
├── service-B.yaml         # Function B 的 Knative 服务定义
├── service-C.yaml         # Function C 的 Knative 服务定义
├── service-D.yaml         # Function D 的 Knative 服务定义
├── service-E.yaml         # Function E 的 Knative 服务定义
├── service-F.yaml         # Function F 的 Knative 服务定义
└── service-G.yaml         # Function G 的 Knative 服务定义
```

## 调试

查看各个函数的日志：

```bash
# Function A 的日志
kubectl logs -l serving.knative.dev/service=unum-real-app-1-a -n default -f

# Function B 的日志
kubectl logs -l serving.knative.dev/service=unum-real-app-1-b -n default -f

# 以此类推...
```

查看服务状态：

```bash
kubectl get ksvc -n default | grep unum-real-app-1
kubectl get pods -n default | grep unum-real-app-1
```

## 注意事项

1. **DockerHub 用户名**：运行 `docker-build.sh` 时需要输入你的 DockerHub 用户名
2. **镜像地址**：所有 service-*.yaml 文件中的镜像地址默认是 `wanghanchengchn`，请根据需要修改
3. **AWS 凭证**：需要提前创建 Kubernetes Secret `aws-credentials` 用于访问 DynamoDB
4. **DynamoDB 表**：确保 DynamoDB 表 `unum-intermediate-datastore` 已创建

## 工作流程图

```
外部调用
  ↓
Function A → Function B → Function C → Function D → Function E → Function F → Function G
  ↓           ↓           ↓           ↓           ↓           ↓           ↓
"A"         "A-B"       "A-B-C"    "A-B-C-D"   "A-B-C-D-E" "A-B-C-D-E-F" "A-B-C-D-E-F-G"
```

每个函数通过 KnativeBackend 使用 HTTP POST 调用下一个函数。




