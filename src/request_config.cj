package ginger

import stdx.encoding.url.*
import stdx.net.http.*
import std.collection.*
import std.time.*

public class RequestConfig {
    public static const DEFAULT_TIMEOUT: Int64 = 60
    public static const DEFAULT_METHOD: String = "GET"

    public RequestConfig(
        public let timeout!: Duration = Duration.second * DEFAULT_TIMEOUT,
        public let headers!: Iterable<(String, Iterable<String>)> = [("Accept", ["application/json,text/plain,*/*"])],
        public let method!: String = DEFAULT_METHOD,
        public let url!: String = String.empty,
        public let baseUrl!: String = String.empty
    ) {}

    public func getHttpHeaders(): HttpHeaders {
        let httpHeaders = HttpHeaders()
        headers |> forEach {header => header[1] |> forEach {value => httpHeaders.add(header[0], value)}}
        return httpHeaders
    }

    public func setUrl(url: String): RequestConfig {
        return RequestConfig(timeout: this.timeout, headers: this.headers, method: this.method, url: url,
            baseUrl: this.baseUrl)
    }

    public func setMethod(method: String): RequestConfig {
        return RequestConfig(timeout: this.timeout, headers: this.headers, method: method, url: this.url,
            baseUrl: this.baseUrl)
    }

    public func setHeader(key: String, value: Iterable<String>): RequestConfig {
        let newHeaders = ArrayList([(key, value)])
        let keySet = newHeaders |> map {p => p[0]} |> collectHashSet
        headers |> forEach {
            p => if (!keySet.contains(p[0])) {
                newHeaders.add(p)
            }
        }
        return RequestConfig(timeout: this.timeout, headers: newHeaders, method: this.method, url: this.url,
            baseUrl: this.baseUrl)
    }

    public func removeHeader(key: String): RequestConfig {
        let newHeaders = headers |> filter {p => p[0] != key} |> collectArray
        return RequestConfig(timeout: this.timeout, headers: newHeaders, method: this.method, url: this.url,
            baseUrl: this.baseUrl)
    }

    protected func mergePreserveCurrent(newConfig: RequestConfig): RequestConfig {
        return RequestConfig(
            timeout: mergeTimeOut(this, newConfig),
            headers: mergeHeaders(this, newConfig),
            method: mergeMethod(this, newConfig),
            url: url,
            baseUrl: mergeBaseUrl(this, newConfig)
        )
    }

    private static func mergeTimeOut(currentConfig: RequestConfig, newConfig: RequestConfig): Duration {
        return if (currentConfig.timeout != Duration.second * DEFAULT_TIMEOUT) {
            currentConfig.timeout
        } else {
            newConfig.timeout
        }
    }

    private static func mergeMethod(currentConfig: RequestConfig, newConfig: RequestConfig): String {
        return if (currentConfig.method != DEFAULT_METHOD) {
            currentConfig.method
        } else {
            newConfig.method
        }
    }

    private static func mergeBaseUrl(currentConfig: RequestConfig, newConfig: RequestConfig): String {
        return if (!currentConfig.baseUrl.isEmpty()) {
            currentConfig.baseUrl
        } else {
            newConfig.baseUrl
        }
    }

    private static func mergeHeaders(currentConfig: RequestConfig, newConfig: RequestConfig): Iterable<(String, Iterable<String>)> {
        let newHeaders = currentConfig.headers |> collectArrayList
        let keySet = newHeaders |> map {p => p[0]} |> collectHashSet
        newConfig.headers |> forEach {
            p => if (!keySet.contains(p[0])) {
                newHeaders.add(p)
            }
        }
        return newHeaders
    }
}
