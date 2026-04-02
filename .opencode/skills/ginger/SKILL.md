---
name: ginger
description: 轻量级HTTP客户端库，支持多种请求配置和拦截器链。用于在仓颉语言中发起HTTP请求、添加请求头、配置拦截器等网络通信任务。
---

# Ginger HTTP客户端

Ginger是仓颉语言的轻量级HTTP客户端，支持多种HTTP请求方法和拦截器链。

## 安装

在 `cjpm.toml` 中添加依赖：

```toml
[dependencies]
  "ginger" = "[latest_version]"
```

使用 `list_cjpkg_version` 技能获取最新版本。

运行更新命令：

```bash
cjpm update
```

## 基本使用

### 导入

```cangjie
import ginger.*
```

### GET请求

```cangjie
let ginger = Ginger()
let response = ginger.get("http://localhost:8080/api/data")
let body = response.readString()
ginger.close()
```

### POST请求

```cangjie
let ginger = Ginger()
let user = User("张三", 18) // 实现Serializable接口
let response = ginger.post("http://localhost:8080/api/user", body: RequestBody.of(user))
let result = response.readAs<User>()
ginger.close()
```

### 配置baseUrl

```cangjie
let ginger = Ginger(config: RequestConfig(baseUrl: "http://localhost:8080"))
let response = ginger.get("/api/data")
```

## 支持的HTTP方法

- `get(url, config)`
- `post(url, body, config)`
- `put(url, body, config)`
- `delete(url, config)`
- `options(url, config)`
- `patch(url, body, config)`
- `head(url, config)`

## 请求体类型

```cangjie
// 字符串
RequestBody.of("hello")

// 字节数组
RequestBody.of([0x01, 0x02, 0x03])

// 可序列化对象
RequestBody.of(user)

// 流（已知长度）
RequestBody.of(stream, length)

// 流（分块传输）
RequestBody.of(stream)
```

## 拦截器

添加请求拦截器：

```cangjie
ginger.addInterceptors {
    c =>
    c.config = c.config.setHeader("Authorization", ["Bearer token"])
    c.next()
}
```

添加响应拦截器：

```cangjie
ginger.addInterceptors {
    c =>
    c.next()
    if (c.response.status == 404) {
        // 处理404错误
    }
}
```

中断请求并返回自定义响应：

```cangjie
ginger.addInterceptors {
    c => c.response = HttpResponseBuilder().status(200).body("custom").build()
}
```

## 快捷API

使用 `ginger.default.*` 的快捷函数（自动管理连接）：

```cangjie
import ginger.*
import ginger.default.*

let response = get("http://localhost:8080/api/data")
```

## 响应处理

```cangjie
// 读取为字符串
let str = response.readString()

// 读取为字节数组
let bytes = response.readBytes()

// 读取为 DataModel（中间表示）
let dm = response.readDataModel()

// 读取为指定类型（需实现 Serializable）
let user = response.readAs<User>()
```
