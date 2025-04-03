package ginger.test

import std.io.*

protected func processStream(input: InputStream): String {
    let stringReader = StringReader(input)
    return stringReader.readToEnd()
}