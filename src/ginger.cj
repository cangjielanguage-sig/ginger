package ginger

import stdx.net.http.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import std.collection.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*

public class Ginger {
    protected let interceptorChain: ArrayList<(GingerContext) -> Unit>
    private var client: Client

    public Ginger(public let config!: RequestConfig = RequestConfig()) {
        interceptorChain = ArrayList<(GingerContext) -> Unit>()
        client = ClientBuilder().build()
    }

    public func request(config!: RequestConfig = RequestConfig(), body!: ?RequestBody = None): HttpResponse {
        let mergedConfig = config.mergePreserveCurrent(this.config)
        let context = GingerContext(mergedConfig, body, this)
        context.next()
        return context.response
    }

    protected func dispatchRequest(context: GingerContext): Unit {
        let httpHeaders = context.config.getHttpHeaders()
        let requestBuilder = HttpRequestBuilder()
            .readTimeout(context.config.timeout)
            .url(buildFullPath(context.config.baseUrl, context.config.url))
            .method(context.config.method.toAsciiUpper())

        if (let Some(requestBody) <- context.body) {
            processBody(httpHeaders, requestBuilder, requestBody)
        }

        let request = requestBuilder.addHeaders(httpHeaders).build()
        var tlsConfig = TlsClientConfig()
        tlsConfig.verifyMode = TrustAll
        client = ClientBuilder().tlsConfig(tlsConfig).build()
        context.response = client.send(request)
    }

    private func processBody(httpHeaders: HttpHeaders, requestBuilder: HttpRequestBuilder, requestBody: RequestBody): Unit {
        let types = httpHeaders.get("content-type") |> collectArray 
        match (requestBody) {
            case Str(v) =>
                requestBuilder.body(v)
                if (types.isEmpty() && !(httpHeaders.get("content-type") |> collectHashSet).contains("text/plain")) {
                    httpHeaders.add("Content-Type", "text/plain")
                }
            case Bytes(v) =>
                requestBuilder.body(v)
                if (types.isEmpty() && !(httpHeaders.get("content-type") |> collectHashSet).contains("application/octet-stream")) {
                    httpHeaders.add("Content-Type", "application/octet-stream")
                }
            case Model(v) =>
                requestBuilder.body(v.toJson().toJsonString())
                if (types.isEmpty() && !(httpHeaders.get("content-type") |> collectHashSet).contains("application/json;charset=utf-8")) {
                    httpHeaders.add("Content-Type", "application/json;charset=utf-8")
                }
            case Stream(v, l) =>
                requestBuilder.body(v)
                if (types.isEmpty() && !(httpHeaders.get("content-type") |> collectHashSet).contains("application/octet-stream")) {
                    httpHeaders.add("Content-Type", "application/octet-stream")
                }
                if (!(httpHeaders.get("Content-Length") |> collectHashSet).contains(l.toString())) {
                    httpHeaders.add("Content-Length", l.toString())
                }
            case Chunked(v) =>
                requestBuilder.body(v)
                if (types.isEmpty() && !(httpHeaders.get("content-type") |> collectHashSet).contains("application/octet-stream")) {
                    httpHeaders.add("Content-Type", "application/octet-stream")
                }
                if (!(httpHeaders.get("Transfer-Encoding") |> collectHashSet).contains("chunked")) {
                    httpHeaders.add("Transfer-Encoding", "chunked")
                }
        }
    }

    public func close() {
        client.close()
    }

    public func get(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        return request(config: config.setMethod("GET").setUrl(url))
    }

    public func post(url: String, body!: ?RequestBody = None, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        return request(body: body, config: config.setMethod("POST").setUrl(url))
    }

    public func put(url: String, body!: ?RequestBody = None, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        return request(body: body, config: config.setMethod("PUT").setUrl(url))
    }

    public func delete(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        return request(config: config.setMethod("DELETE").setUrl(url))
    }

    public func options(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        request(config: config.setMethod("OPTIONS").setUrl(url))
    }

    public func patch(url: String, body!: ?RequestBody = None, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        return request(body: body, config: config.setMethod("PATCH").setUrl(url))
    }

    public func head(url: String, config!: RequestConfig = RequestConfig()): HttpResponse {
        if (!url.isEmpty() && !config.url.isEmpty()) {
            throw IllegalArgumentException(ParamConflictMessage)
        }

        return request(config: config.setMethod("HEAD").setUrl(url))
    }

    public func addInterceptors(interceptors: Array<(GingerContext) -> Unit>): Unit {
        interceptorChain.add(all: interceptors)
    }
}
