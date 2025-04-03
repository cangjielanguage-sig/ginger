package ginger.test

import net.http.*
import std.io.*
import std.time.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import serialization.serialization.*
import encoding.json.*
import ginger.*

@Test
public class RequestBodyTest {
    private let server: Server = ServerBuilder().addr("127.0.0.1").port(8080).build()
    @BeforeAll
    func setup() {
        server.distributor.register("/postHeader", {c => c.responseBuilder.body(StringReader(c.request.body).readToEnd())})
        
        spawn {
            server.serve()
        }

        sleep(Duration.second * 1)
    }

    @TestCase
    func test_str() {
        let reqBody = Str("Hello Cangjie!")
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["text/plain"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_str_of() {
        let reqBody = RequestBody.of("Hello Cangjie!")
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["text/plain"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_bytes() {
        let reqBody = Bytes("Hello Cangjie!".toArray())
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/octet-stream"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_bytes_of() {
        let reqBody = RequestBody.of("Hello Cangjie!".toArray())
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/octet-stream"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_dataModel() {
        let user = User("Cangjie", 2024).serialize()
        let reqBody = Model(user)
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/json;charset=utf-8"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body).replace("\n", "").replace(" ", ""),"{\"name\":\"Cangjie\",\"id\":2024}")
        ginger.close()
    }

    @TestCase
    func test_dataModel_of() {
        let user = User("Cangjie", 2024).serialize()
        let reqBody = RequestBody.of(user)
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/json;charset=utf-8"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body).replace("\n", "").replace(" ", ""),"{\"name\":\"Cangjie\",\"id\":2024}")
        ginger.close()
    }

    @TestCase
    func test_serialize_of() {
        let reqBody = RequestBody.of(User("Cangjie", 2024))
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/json;charset=utf-8"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body).replace("\n", "").replace(" ", ""),"{\"name\":\"Cangjie\",\"id\":2024}")
        ginger.close()
    }

    @TestCase
    func test_stream() {
        let reqBody = Stream(ByteArrayStream.fromString("Hello Cangjie!"), 14)
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/octet-stream"])
                @Assert(req.headers.get("Content-Length") |> collectArray,["14"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_stream_of() {
        let reqBody = RequestBody.of(ByteArrayStream.fromString("Hello Cangjie!"), 14)
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/octet-stream"])
                @Assert(req.headers.get("Content-Length") |> collectArray,["14"])
                @Assert(req.headers.get("Transfer-Encoding").isEmpty())
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_chunked() {
        let reqBody = Chunked(ByteArrayStream.fromString("Hello Cangjie!"))
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/octet-stream"])
                @Assert(req.headers.get("Transfer-Encoding")|> collectArray,["chunked"])
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @TestCase
    func test_chunked_of() {
        let reqBody = RequestBody.of(ByteArrayStream.fromString("Hello Cangjie!"))
        let ginger = Ginger()
        let resp = ginger.post("http://127.0.0.1:8080/postHeader", body: reqBody)
        match (resp.request) {
            case Some(req) =>
                @Assert(req.headers.get("Content-Type") |> collectArray,["application/octet-stream"])
                @Assert(req.headers.get("Transfer-Encoding")|> collectArray,["chunked"])
            case None => @Fail("None Request")
        }
        @Assert(processStream(resp.body),"Hello Cangjie!")
        ginger.close()
    }

    @AfterAll
    func close() {
        server.close()
    }
}

internal class User <: Serializable<User> {
    public User(
        public var name: String,
        public var id: Int32
    ) {}

    public func serialize(): DataModel {
        DataModelStruct().add(field<String>("name", name)).add(field<Int32>("id", id))
    }

    public static func deserialize(dm: DataModel): User {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }

        User(
            String.deserialize(dms.get("name")),
            Int32.deserialize(dms.get("id"))
        )
    }
}
