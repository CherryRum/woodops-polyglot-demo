# WoodOps 多语言部署样例

一个 Git 仓库，六个独立构建和部署的 HTTP 服务。只用标准库，不依赖外部服务。每个服务只监听 `127.0.0.1`，可以用 `PORT` 覆盖端口。

| 项目 | 构建环境 | 根目录执行 | 上传目录 | 在制品根目录运行 | 默认端口 |
|---|---|---|---|---|---|
| Java | JDK 21 | `sh java/build.sh` | `java/dist` | `java -jar app.jar`，兼容版本 JRE 即可 | 18401 |
| Go | Go 1.25 | `sh go/build.sh` | `go/dist` | `./app` | 18402 |
| Rust | rustc 1.90 | `sh rust/build.sh` | `rust/dist` | `./app` | 18403 |
| Node.js | Node.js 22 | `sh node/build.sh` | `node/dist` | `node server.js` | 18404 |
| Python | CPython 3.12 | `sh python/build.sh` | `python/dist` | `python3 main.py` | 18405 |
| .NET | .NET SDK 8 | `sh dotnet/build.sh` | `dotnet/dist` | `dotnet app.dll`，需要 .NET Runtime 8 | 18406 |

## 验证部署

在完整检出的仓库中选择一个项目，例如 Go。

```sh
sh go/build.sh
cd go/dist
./app
```

在同一主机的另一个终端执行 `curl -fsS http://127.0.0.1:18402/healthz`。`GET /`、`GET /health` 和 `GET /healthz` 都返回 `status`、`language`、`commit` 和 `runtime`。Rust 报告编译器版本。核对 `commit` 与本次检出的完整提交 SHA 一致。

每次只上传对应 `dist` 目录的内容，包括 `COMMIT`。各服务独立设置部署目录。构建脚本按顺序使用第一个参数、`WOODOPS_COMMIT_SHA`、`COMMIT_SHA` 或 `git rev-parse HEAD`。CI 清理 `.git` 时，需传入实际检出提交的完整 SHA。脚本校验格式，提交来源由执行检出的构建系统保证。

构建机和运行机的 CPU 架构、系统库及解释器版本应匹配。使用 .NET SDK 容器时请让构建用户有可解析的系统账号。这里的 HTTP 服务仅供隔离环境测试。
