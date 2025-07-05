package ginger.test

import stdx.net.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.time.*
import std.sync.*
import ginger.*

@Test
class InterceptorTest {
    private let server: Server = ServerBuilder().addr("127.0.0.1").port(8080).build()
    @BeforeAll
    func setup() {
        server.distributor.register("/cangjie/get", {c: HttpContext => c.responseBuilder.body("Server: GET Hello Cangjie!")})
        server.distributor.register("/cangjie/getHeader", {c: HttpContext => c.responseBuilder.body("Server: GET ${c.request.headers.getFirst("customHeader") ?? "No customHeader"}")})
        server.distributor.register("/cangjie/postBody", {c: HttpContext => c.responseBuilder.body("Server: POST ${StringReader(c.request.body).readToEnd()}")})
        
        spawn {
            server.serve()
        }

        sleep(Duration.second * 1)
    }

    @TestCase
    func test_interceptor_setHeader_inexist() {
        let ginger = Ginger()
        ginger.addInterceptors {
            context =>
            context.config = context.config.setHeader("customHeader", ["customValue"])
            context.next()
        }
        let body = ginger.get("http://127.0.0.1:8080/cangjie/getHeader").body |> processStream
        @Assert(body,"Server: GET customValue")
        ginger.close()
    }

    @TestCase
    func test_interceptor_setHeader_exist() {
        let ginger = Ginger(
            config: RequestConfig(
                headers: [("Accept", ["application/json,text/plain,*/*"]), ("customHeader", ["customValue"])]))

        ginger.addInterceptors {
            context =>
            context.config = context.config.setHeader("customHeader", ["newCustomValue"])
            context.next()
        }

        let body = ginger.get("http://127.0.0.1:8080/cangjie/getHeader").body |> processStream
        @Assert(body,"Server: GET newCustomValue")
        ginger.close()
    }

    @TestCase
    func test_interceptor_removeHeader() {
        let ginger = Ginger(
            config: RequestConfig(
                headers: [("Accept", ["application/json,text/plain,*/*"]), ("customHeader", ["customValue"])]))

        ginger.addInterceptors {
            c =>
            c.config = c.config.removeHeader("customHeader")
            c.next()
        }

        let body = ginger.get("http://127.0.0.1:8080/cangjie/getHeader").body |> processStream
        @Assert(body,"Server: GET No customHeader")
        ginger.close()
    }

    @TestCase
    func test_interceptor_addBody() {
        let ginger = Ginger(config: RequestConfig(headers: [("Accept", ["application/json,text/plain,*/*"])]))

        ginger.addInterceptors {
            c =>
            c.body = Str("Hello Cangjie! --append")
            c.next()
        }

        let body = ginger.post("http://127.0.0.1:8080/cangjie/postBody", body: Str("Hello Cangjie!")).body |>
            processStream
        @Assert(body,"Server: POST Hello Cangjie! --append")
        ginger.close()
    }

    @TestCase
    func test_interceptor_responce_body() {
        let ginger = Ginger()
        ginger.addInterceptors {
            c =>
            c.next()
            c.response = HttpResponseBuilder().body(c.response.readString() + " --append").build()
        }
        let body = ginger.get("http://127.0.0.1:8080/cangjie/get").body |> processStream
        @Assert(body,"Server: GET Hello Cangjie! --append")
        ginger.close()
    }

    @TestCase
    func test_interceptor_mix() {
        let ginger = Ginger()
        ginger.addInterceptors(
            {
                c =>
                c.config = c.config.setHeader("customHeader", ["customValue"])
                c.next()
            },
            {
                c =>
                c.next()
                c.response = HttpResponseBuilder().body(c.response.readString() + " --append").build()
            }
        )
        let body = ginger.get("http://127.0.0.1:8080/cangjie/getHeader").body |> processStream
        @Assert(body,"Server: GET customValue --append")
        ginger.close()
    }

    @TestCase
    func test_interceptor_mock_response() {
        let ginger = Ginger()
        ginger.addInterceptors {
            c => c.response = HttpResponseBuilder().body("Mock response").build()
        }
        let body = ginger.get("http://127.0.0.1:8080/cangjie/getHeader").body |> processStream
        @Assert(body,"Mock response")
        ginger.close()
    }

    @AfterAll
    func close() {
        server.close()
    }
}
