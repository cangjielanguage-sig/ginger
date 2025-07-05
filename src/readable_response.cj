package ginger

public import stdx.net.http.HttpResponse
public import stdx.net.http.HttpResponseBuilder
import std.io.*
import std.collection.*
import stdx.encoding.json.*
import stdx.serialization.serialization.*

public interface ReadableResponse {
    func readString(): String
    func readBytes(): Array<Byte>
    func readDataModel(): DataModel
    func readAs<T>(): T where T <: Serializable<T>
}

extend HttpResponse <: ReadableResponse {
    public func readString(): String {
        return StringReader(this.body).readToEnd()
    }

    public func readBytes(): Array<Byte> {
        let byteBuffer = ByteBuffer()
        copy(this.body, to: byteBuffer)
        return byteBuffer.bytes()
    }

    public func readDataModel(): DataModel {
        let rawString = StringReader(this.body).readToEnd()
        return rawString |> JsonValue.fromStr |> DataModel.fromJson
    }

    public func readAs<T>(): T where T <: Serializable<T> {
        let rawString = StringReader(this.body).readToEnd()
        return rawString |> JsonValue.fromStr |> DataModel.fromJson |> T.deserialize
    }
}
