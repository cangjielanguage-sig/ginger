# ginger 库

### 介绍

Ginger是一个轻量级的http客户端，支持多种请求配置，及使用函数方式注册拦截器链。

### 1 主要接口

#### 1.1 Ginger
```cangjie
public class Ginger {

    /*
    * 主构造器
    * 参数(可选)config 基础配置
    */
    public Ginger(public let config!: RequestConfig = RequestConfig()) 

    /*
    * 发起任意类型请求
    * 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
    * 参数(可选)body 请求体
    */
    public func request(config!: RequestConfig = RequestConfig(), body!: ?RequestBody = None): HttpResponse 

    /*
    * 关闭当前客户端
    */
    public func close() 

    /*
    * 发起get请求
    * 参数url 请求地址
    * 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
    */
    public func get(url: String, config!: RequestConfig = RequestConfig()): HttpResponse 

    /*
    * 发起post请求
    * 参数url 请求地址
    * 参数(可选)body 请求体
    * 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
    */
    public func post(url: String, body!: ?RequestBody = None, config!: RequestConfig = RequestConfig()): HttpResponse 

    /*
    * 发起put请求
    * 参数url 请求地址
    * 参数(可选)body 请求体
    * 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
    */
    public func put(url: String, body!: ?RequestBody = None, config!: RequestConfig = RequestConfig()): HttpResponse 

    /*
    * 发起delete请求
    * 参数url 请求地址
    * 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
    */
    public func delete(url: String, config!: RequestConfig = RequestConfig()): HttpResponse 

    /*
    * 发起options请求
    * 参数url 请求地址
    * 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
    */
    public func options(url: String, config!: RequestConfig = RequestConfig()): HttpResponse 

    /*
    * 添加拦截器
    * 参数interceptors 拦截器数组（变长参数）
    */
    public func addInterceptors(interceptors: Array<(GingerContext) -> Unit>): Unit 
}
```

#### 1.2 GingerContext
```cangjie
public class GingerContext {

    /*
    * 响应体
    */
    public var response: HttpResponse

    /*
    * 请求配置
    */
    public var config: RequestConfig

    /*
    * 请求体
    */
    public var body: ?RequestBody

    /*
    * 调用下一个拦截器链的下一个节点
    */
    public func next(): Unit 
}

```

#### 1.3 RequestBody
```cangjie
public enum RequestBody {

    /*
    * 使用字符串构造一个请求体
    * 参数str 用于构造请求体的字符串
    */
    public static func of(str: String): RequestBody 

    /*
    * 使用字节数组构造一个请求体
    * 参数bytes 用于构造请求体的字节数组
    */
    public static func of(bytes: Array<Byte>): RequestBody 

    /*
    * 使用DataModel构造一个请求体
    * 参数model 用于构造请求体的DataModel
    */
    public static func of(model: DataModel): RequestBody 

    /*
    * 使用可序列化的对象构造一个请求体
    * 参数obj 用于构造请求体的对象（需要实现Serializable接口）
    */
    public static func of<T>(obj: Serializable<T>): RequestBody where T <: Serializable<T> 

    /*
    * 使用已知长度的流构造一个请求体
    * 参数stream 用于构造请求体的流
    * 参数n 流的长度
    */
    public static func of(stream: InputStream, n: Int): RequestBody 

    /*
    * 使用未知长度的流构造一个请求体
    * 参数stream 用于构造请求体的流
    */
    public static func of(stream: InputStream): RequestBody 
}
```

#### 1.4 RequestConfig
```cangjie
public class RequestConfig {

    /*
    * 超时时间，默认为60秒
    */
    public let timeout: Duration

    /*
    * 请求头，默认包括 Accept：application/json,text/plain,*/*
    */
    public let headers: Iterable<(String, Iterable<String>)>

    /*
    * 请求方法，默认为GET
    */
    public let method: String 

    /*
    * 请求路径，默认为空字符串
    */
    public let url: String 

    /*
    * 请求基础路径，默认为空字符串
    */
    public let baseUrl: String

    /*
    * 根据当前配置中的headers获取对应的HttpHeaders
    */
    public func getHttpHeaders(): HttpHeaders

    /*
    * 设置url，返回一个新的RequestConfig对象
    * 参数url 设置的url
    */
    public func setUrl(url: String): RequestConfig 

    /*
    * 设置请求方法，返回一个新的RequestConfig对象
    * 参数method 设置的method
    */
    public func setMethod(method: String): RequestConfig 

    /*
    * 设置请求头，如果有重复则覆盖，返回一个新的RequestConfig对象
    * 参数key 设置的请求头的键
    * 参数value 设置的请求的值数组（或其他实现Iterable的集合）
    */
    public func setHeader(key: String, value: Iterable<String>): RequestConfig 

    /*
    * 移除指定请求头，返回一个新的RequestConfig对象
    * 参数key 需要移除的请求头的键
    */
    public func removeHeader(key: String): RequestConfig 
}
```

#### 1.4 HttpResponse扩展
```cangjie
extend HttpResponse <: ReadableResponse {

    /*
    * 将响应体按照字符串读取并返回
    */
    public func readString(): String 

    /*
    * 将响应体按照字节数组读取并返回
    */
    public func readBytes(): Array<Byte> 

    /*
    * 将响应体按照DataModel读取并返回
    */
    public func readDataModel(): DataModel 

    /*
    * 将响应体按照指定类型读取并返回（需要实现Serializable接口）
    */
    public func readAs<T>(): T where T <: Serializable<T> 
}

```

#### 1.5 快捷调用api
```cangjie

/*
* 发起任意类型请求
* 参数url 请求地址
* 参数(可选)body 请求体
* 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
*/
public func request(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig())

/*
* 发起get请求
* 参数url 请求地址
* 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
*/
public func get(url: String, config!: RequestConfig = RequestConfig()): HttpResponse 


/*
* 发起post请求
* 参数url 请求地址
* 参数(可选)body 请求体
* 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
*/
public func post(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig()): HttpResponse

/*
* 发起put请求
* 参数url 请求地址
* 参数(可选)body 请求体
* 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
*/
public func put(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig()): HttpResponse 

/*
* 发起delete请求
* 参数url 请求地址
* 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
*/
public func delete(url: String, config!: RequestConfig = RequestConfig()): HttpResponse 

/*
* 发起options请求
* 参数url 请求地址
* 参数(可选)config 当前次请求配置（重复则覆盖基础配置）
*/
public func options(url: String, config!: RequestConfig = RequestConfig()): HttpResponse 

```