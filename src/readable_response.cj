package ginger

import encoding.json.*
import net.http.*
import serialization.serialization.*
import std.io.*
import std.collection.*


public interface ReadableResponse {
    func readString(): String
    func readBytes(): Array<Byte>
    func readDataModel(): DataModel
}

extend HttpResponse <: ReadableResponse {
    public func readString(): String {
        return StringReader(this.body).readToEnd()
    }

    public func readBytes(): Array<Byte> {
        let buffer = Array<Byte>(1024, item: 0)
        var totalLength = 0
        let bytes = ArrayList<Byte>()
        while (true) {
            let length = this.body.read(buffer)
            if (length <= 0) {
                break
            }
            totalLength += length
            bytes.appendAll(buffer[..length])
        }
        return bytes.toArray()
    }

    public func readDataModel(): DataModel {
        let rawString = StringReader(this.body).readToEnd()
        return rawString |> JsonValue.fromStr |>  DataModel.fromJson
    }

    public func readAs<T>(): T where T <: Serializable<T> {
        let rawString = StringReader(this.body).readToEnd()
        return rawString |> JsonValue.fromStr |>  DataModel.fromJson |> T.deserialize
    }
}
