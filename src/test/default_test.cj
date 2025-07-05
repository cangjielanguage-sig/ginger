package ginger.test

import stdx.net.http.*
import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import std.time.*
import std.sync.*
import ginger.default.*
import ginger.*

@Test
class DefaultTest{
    private let server: Server = ServerBuilder().addr("127.0.0.1").port(8080).build()
    @BeforeAll
    func setup() {
        server.distributor.register("/cangjieGet", {c: HttpContext => c.responseBuilder.body("Server: GET Hello Cangjie!")})
        server.distributor.register("/cangjiePost", {c: HttpContext => c.responseBuilder.body("Server: POST ${StringReader(c.request.body).readToEnd()}")})
        server.distributor.register("/cangjiePut", {c: HttpContext => c.responseBuilder.body("Server: PUT ${StringReader(c.request.body).readToEnd()}")})
        server.distributor.register("/cangjieDelete", {c: HttpContext => c.responseBuilder.body("Server: DELETE Hello Cangjie!")})
        server.distributor.register("/cangjieOptions", {c: HttpContext => c.responseBuilder.body("Server: OPTIONS Hello Cangjie!")})
        
        spawn {
            server.serve()
        }

        sleep(Duration.second * 1)
    }

    @TestCase
    func test_request(){
        let body = request("http://localhost:8080/cangjiePost", body: Str("Hello Cangjie!"), config: RequestConfig(method: "post")).body |> processStream
        @Assert(body, "Server: POST Hello Cangjie!")
    }

    @TestCase
    func test_get(){
        let body = get("http://localhost:8080/cangjieGet").body |> processStream
        @Assert(body,"Server: GET Hello Cangjie!")
    }

    @TestCase
    func test_post(){
        let body = post("http://localhost:8080/cangjiePost", body: Str("Hello Cangjie!")).body |> processStream
        @Assert(body,"Server: POST Hello Cangjie!")
    }

    @TestCase
    func test_put(){
        let body = put("http://localhost:8080/cangjiePut", body: Str("Hello Cangjie!")).body |> processStream
        @Assert(body,"Server: PUT Hello Cangjie!")
    }

    @TestCase
    func test_delete(){
        let body = delete("http://localhost:8080/cangjieDelete").body |> processStream
        @Assert(body,"Server: DELETE Hello Cangjie!")
    }

    @TestCase
    func test_options(){
        let body = options("http://localhost:8080/cangjieOptions").body |> processStream
        @Assert(body,"Server: OPTIONS Hello Cangjie!")
    }

    @AfterAll
    func close(){
        server.close()
    }
}