package ginger

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.io.*

public enum RequestBody {
    | Str(String)
    | Bytes(Array<Byte>)
    | Model(DataModel)
    | Stream(InputStream, Int)
    | Chunked(InputStream)

    public static func of(str: String): RequestBody {
        return Str(str)
    }

    public static func of(bytes: Array<Byte>): RequestBody {
        return Bytes(bytes)
    }

    public static func of(model: DataModel): RequestBody {
        return Model(model)
    }

    public static func of<T>(obj: Serializable<T>): RequestBody where T <: Serializable<T> {
        return Model(obj.serialize())
    }

    public static func of(stream: InputStream, n: Int): RequestBody {
        return Stream(stream, n)
    }

    public static func of(stream: InputStream): RequestBody {
        return Chunked(stream)
    }
}
