package ginger.test

import stdx.net.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.sync.*
import std.time.*
import std.io.*
import ginger.*

@Test
class GingerTest {
    private let server: Server = ServerBuilder().addr("127.0.0.1").port(8080).build()
    @BeforeAll
    func setup() {
        server.distributor.register("/cangjieGet", {c: HttpContext => c.responseBuilder.body("Server: GET Hello Cangjie!")})
        server.distributor.register("/cangjieGetHeader", {c: HttpContext => c.responseBuilder.body("Server: GET ${c.request.headers.getFirst("customHeader") ?? "No customHeader"}")})
        server.distributor.register("/cangjiePost", {c: HttpContext => c.responseBuilder.body("Server: POST ${StringReader(c.request.body).readToEnd()}")})
        server.distributor.register("/cangjiePostJson", {c: HttpContext => c.responseBuilder.body("Server: POST User${StringReader(c.request.body).readToEnd()}")})
        server.distributor.register("/cangjiePut", {c: HttpContext => c.responseBuilder.body("Server: PUT ${StringReader(c.request.body).readToEnd()}")})
        server.distributor.register("/cangjieDelete", {c: HttpContext => c.responseBuilder.body("Server: DELETE Hello Cangjie!")})
        server.distributor.register("/cangjieOptions", {c: HttpContext => c.responseBuilder.body("Server: OPTIONS Hello Cangjie!")})
        
        spawn {
            server.serve()
        }

        sleep(Duration.second * 1)
    }

    @TestCase
    func test_request() {
        let ginger = Ginger()
        let body = ginger.request(config: RequestConfig(url: "http://127.0.0.1:8080/cangjieGet", method: "GET")).body |>
            processStream
        @Assert(body,"Server: GET Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_get() {
        let ginger = Ginger()
        let body = ginger.get("http://127.0.0.1:8080/cangjieGet").body |> processStream
        @Assert(body,"Server: GET Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_get_conflict() {
        let ginger = Ginger()
        @AssertThrows[IllegalArgumentException](ginger.get("cangjieGet", config:RequestConfig(url: "http://127.0.0.1:8080/cangjieGet")))
        ginger.close()
    }

    @TestCase
    func test_post() {
        let ginger = Ginger()
        let body = ginger.post("http://127.0.0.1:8080/cangjiePost", body: Str("Hello Cangjie!")).body |> processStream
        @Assert(body,"Server: POST Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_post_json() {
        let ginger = Ginger()
        let body = ginger
            .post("http://127.0.0.1:8080/cangjiePostJson", body: Str("{\"name\":\"zhangsan\",\"id\":1}"))
            .body |> processStream
        @Assert(body,"Server: POST User{\"name\":\"zhangsan\",\"id\":1}")
        ginger.close()
    }

    @TestCase
    func test_post_no_body() {
        let ginger = Ginger()
        let body = ginger.post("http://127.0.0.1:8080/cangjiePost").body |> processStream
        @Assert(body,"Server: POST ")
        ginger.close()
    }

    @TestCase
    func test_post_conflict() {
        let ginger = Ginger()
        @AssertThrows[IllegalArgumentException](ginger.post("cangjiePost", config:RequestConfig(url: "http://127.0.0.1:8080/cangjiePost")))
        ginger.close()
    }

    @TestCase
    func test_put() {
        let ginger = Ginger()
        let body = ginger.put("http://127.0.0.1:8080/cangjiePut", body: Str("Hello Cangjie!")).body |> processStream
        @Assert(body,"Server: PUT Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_put_no_body() {
        let ginger = Ginger()
        let body = ginger.put("http://127.0.0.1:8080/cangjiePut").body |> processStream
        @Assert(body,"Server: PUT ")
        ginger.close()
    }

    @TestCase
    func test_put_conflict() {
        let ginger = Ginger()
        @AssertThrows[IllegalArgumentException](ginger.put("cangjiePut", config:RequestConfig(url: "http://127.0.0.1:8080/cangjiePut")))
        ginger.close()
    }

    @TestCase
    func test_delete() {
        let ginger = Ginger()
        let body = ginger.delete("http://127.0.0.1:8080/cangjieDelete").body |> processStream
        @Assert(body,"Server: DELETE Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_delete_conflict() {
        let ginger = Ginger()
        @AssertThrows[IllegalArgumentException](ginger.delete("cangjieDelete", config:RequestConfig(url: "http://127.0.0.1:8080/cangjieDelete")))
        ginger.close()
    }

    @TestCase
    func test_options() {
        let ginger = Ginger()
        let body = ginger.options("http://127.0.0.1:8080/cangjieOptions").body |> processStream
        @Assert(body,"Server: OPTIONS Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_options_conflict() {
        let ginger = Ginger()
        @AssertThrows[IllegalArgumentException](ginger.options("cangjieOptions", config:RequestConfig(url: "http://127.0.0.1:8080/cangjieOptions")))
        ginger.close()
    }

    @TestCase
    func test_baseUrl_01() {
        let ginger = Ginger(config: RequestConfig(baseUrl: "http://127.0.0.1:8080"))
        let body = ginger.get("/cangjieGet").body |> processStream
        @Assert(body,"Server: GET Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_baseUrl_02() {
        let ginger = Ginger(config: RequestConfig(baseUrl: "http://127.0.0.1:8888"))
        let body = ginger.get("/cangjieGet", config: RequestConfig(baseUrl: "http://127.0.0.1:8080")).body |>
            processStream
        @Assert(body,"Server: GET Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_merge() {
        let ginger = Ginger(
            config: RequestConfig(url: "http://127.0.0.1:8080/cangjieGet", timeout: Duration.second * 50).setHeader("customHeader", ["customValue"]))
        let resp = ginger.get("http://127.0.0.1:8080/cangjieGetHeader",
            config: RequestConfig(timeout: Duration.second * 70).setHeader("customHeader", ["newCustomValue"]))
        let body = resp.body |> processStream
        let timeout = match (resp.request) {
            case Some(t) => t.readTimeout.getOrThrow().toSeconds()
            case None => -1
        }
        @Assert(body,"Server: GET newCustomValue")
        @Assert(timeout,70)
        ginger.close()
    }

    @AfterAll
    func close() {
        server.closeGracefully()
    }
}
