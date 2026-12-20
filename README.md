# k-crypto-pkcs11

K0336 · 硬件密钥接口 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

PKCS#11 硬件密钥令牌状态机，管理会话打开、PIN 登录认证与私钥对象句柄查询，未登录或锁定状态下严格拒绝返回敏感私钥句柄。

## 架构与安装

根门面 [`crypto_pkcs11.k`](crypto_pkcs11.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import crypto_pkcs11;`：

```sh
k add kense-labs/k-crypto-pkcs11 --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](crypto_pkcs11.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖会话打开、PIN 登录、私钥/公钥分类查询、锁定状态与缺失对象共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
