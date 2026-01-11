package ginger.test

import std.unittest.testmacro.*
import std.unittest.*
import std.collection.*
import ginger.*

@Test
class RequestConfigTest {
    @TestCase
    func test_default() {
        let config = RequestConfig()
        @Assert(config.timeout,Duration.second * 60)
        @Assert(config.method, "GET")
        @Assert(config.url.isEmpty())
        @Assert(config.baseUrl.isEmpty())

        let headers = config.headers |> collectArray
        @Assert(headers.size,1)
        @Assert(headers[0][0],"Accept")
        @Assert(headers[0][1] |> collectArray,["application/json,text/plain,*/*"])
    }

    @TestCase
    func test_getHeaders() {
        let config = RequestConfig()
        let headers = config.getHttpHeaders() |> collectArray
        @Assert(headers.size,1)
        @Assert(headers[0][0],"accept")
        @Assert(headers[0][1] |> collectArray,["application/json,text/plain,*/*"])
    }

    @TestCase
    func test_setMethod() {
        var config = RequestConfig()
        config = config.setMethod("POST")
        @Assert(config.method,"POST")
    }

    @TestCase
    func test_setHeader() {
        var config = RequestConfig()
        config = config.setHeader("name", ["zhangsan"]).setHeader("Accept", ["*/*"])
        let headers = config.getHttpHeaders() |> collectArray
        @Assert(headers.size,2)
        @Assert(headers[0][0],"accept")
        @Assert(headers[0][1] |> collectArray,["*/*"])
        @Assert(headers[1][0],"name")
        @Assert(headers[1][1] |> collectArray,["zhangsan"])
    }

    @TestCase
    func test_removeHeader() {
        var config = RequestConfig()
        config = config.removeHeader("Accept")
        let headers = config.getHttpHeaders() |> collectArray
        @Assert(headers.size,0)
    }
}
