package ginger.default

import stdx.net.http.*
public import ginger.*

private let ginger = Ginger()

public func request(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig()) {
    ginger.request(body: body, config: config.setUrl(url))
}

public func get(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.get(url, config: config)
}

public func post(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.post(url, body: body, config: config)
}

public func put(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.put(url, body: body, config: config)
}

public func delete(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.delete(url, config: config)
}

public func options(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.options(url, config: config)
}

public func patch(url: String, body!: ?RequestBody, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.patch(url, body: body, config: config)
}

public func head(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
    ginger.head(url, config: config)
}