# Unum on Knative - 快速入门指南

## 中文说明

这个目录包含了将Unum test1示例部署到Knative所需的所有文件和脚本。

### 主要区别：AWS vs Knative

| 对比项 | AWS Lambda | Knative |
|-------|------------|---------|
| 函数调用方式 | `boto3.client.invoke()` | HTTP POST (`requests.post()`) |
| 函数标识 | ARN (如 `arn:aws:lambda:...`) | HTTP URL (如 `http://service.default.svc.cluster.local`) |
| 映射文件 | `function-arn.yaml` | `function-url.yaml` |
| 需要的基础设施 | AWS Lambda + DynamoDB | Kubernetes + Knative + DynamoDB |

### 核心修改

我们对Unum做了以下最小化修改来支持Knative：

1. **添加了KnativeBackend** (`runtime/faas_invoke_backend.py`):
   - 使用HTTP POST调用下一个函数
   - 读取`function-url.yaml`获取服务URL

2. **添加了Flask包装器** (`knative/flask_wrapper.py`):
   - 将HTTP请求转换为Lambda事件格式
   - 使函数可以接收HTTP调用

3. **更新了main.py**:
   - 支持`FAAS_PLATFORM=knative`环境变量

### 快速部署（3步）

```bash
# 进入test1目录
cd /users/hancheng/unum/tests/test1

# 第1步：构建应用
./knative/build.sh

# 第2步：构建Docker镜像
./knative/docker-build.sh

# 第3步：部署到Knative（自动化）
./knative/deploy-complete.sh
```

### 测试运行

部署完成后，测试workflow：

```bash
# 获取Function A的URL
A_URL=$(kubectl get ksvc unum-test1-a -n default -o jsonpath='{.status.url}')

# 调用Function A（它会自动调用Function B）
curl -X POST $A_URL \
  -H 'Content-Type: application/json' \
  -d '{"Data":{"Source":"http","Value":"test-input"}}'
```

预期结果：Function A返回"A"，然后调用Function B，最终输出包含"A-B"。

### 前提条件

1. **Kubernetes集群** 安装了Knative Serving
2. **kubectl** 已配置好
3. **Docker** 用于构建镜像
4. **DynamoDB表** 已创建（用于checkpoint）:
   ```bash
   aws dynamodb create-table \
     --table-name unum-intermediate-datastore \
     --attribute-definitions AttributeName=Name,AttributeType=S \
     --key-schema AttributeName=Name,KeyType=HASH \
     --billing-mode PAY_PER_REQUEST
   ```

### 文件说明

```
knative/
├── README.md              # 详细文档（英文）
├── QUICKSTART.md         # 本文件（快速入门）
├── build.sh              # 构建脚本：编译Unum IR，复制文件
├── docker-build.sh       # Docker构建脚本
├── deploy.sh             # 基础部署脚本
├── deploy-complete.sh    # 完整部署脚本（推荐使用）
├── test.sh               # 测试脚本
├── flask_wrapper.py      # Flask HTTP包装器
├── Dockerfile.template   # Docker镜像模板
├── service-A.yaml        # Function A的Knative服务定义
└── service-B.yaml        # Function B的Knative服务定义
```

### 工作原理

```
外部调用 
  ↓
Function A (Knative Service)
  ├─ Flask接收HTTP请求
  ├─ lambda_handler处理
  ├─ 用户函数返回"A"
  ├─ Unum runtime调用continuation
  └─ KnativeBackend通过HTTP POST调用Function B
       ↓
Function B (Knative Service)
  ├─ Flask接收HTTP请求
  ├─ lambda_handler处理
  ├─ 用户函数返回"A-B"
  └─ 结束（没有下一个函数）
```

### 调试

查看日志：
```bash
# Function A的日志
kubectl logs -l serving.knative.dev/service=unum-test1-a -n default -f

# Function B的日志  
kubectl logs -l serving.knative.dev/service=unum-test1-b -n default -f
```

查看服务状态：
```bash
kubectl get ksvc -n default
kubectl get pods -n default
```

### 常见问题

**Q: 为什么需要两次部署（deploy-complete.sh中）？**

A: 第一次部署后，Knative会分配实际的URL。我们需要这些URL来更新`function-url.yaml`，这样函数才能互相调用。第二次部署时，容器中包含了正确的URL。

**Q: 可以使用其他数据存储吗？**

A: 可以。修改service YAML中的环境变量，例如改为Firestore：
```yaml
- name: UNUM_INTERMEDIARY_DATASTORE_TYPE
  value: "firestore"
```

**Q: 如何在本地测试？**

A: 使用Minikube或kind创建本地Kubernetes集群，然后安装Knative。或者设置`FAAS_PLATFORM=fake`进行基本测试。

### 下一步

- 阅读完整的README.md了解更多细节
- 尝试添加更多函数到workflow
- 查看Unum源码了解IR编译过程
- 集成到你的CI/CD流程

### 技术支持

如有问题，请参考主README或提交issue。




