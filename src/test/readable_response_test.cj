package ginger.test

import stdx.net.http.*
import std.unittest.*
import std.unittest.testmacro.*
import ginger.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*

@Test
class ReadableResponseTest {
    @TestCase
    func test_readString() {
        let response = HttpResponseBuilder().body("Hello Cangjie!").build()
        @Assert(response.readString(),"Hello Cangjie!")
    }

    @TestCase
    func test_readBytes() {
        let response = HttpResponseBuilder().body("Hello Cangjie!".toArray()).build()
        @Assert(response.readBytes(),"Hello Cangjie!".toArray())
    }

    @TestCase
    func test_dataModel() {
        let person = Person("zhangsan", 24)
        let response = HttpResponseBuilder().body(person.serialize().toJson().toJsonString()).build()
        let newPerson = response.readDataModel() |> Person.deserialize
        @Assert(newPerson.id == person.id)
        @Assert(newPerson.name == person.name)
    }

    @TestCase
    func test_as(){
        let person = Person("zhangsan", 24)
        let response = HttpResponseBuilder().body(person.serialize().toJson().toJsonString()).build()
        let newPerson = response.readAs<Person>()
        @Assert(newPerson.id == person.id)
        @Assert(newPerson.name == person.name)
    }
}

internal class Person <: Serializable<Person> {
    public Person(
        public var name: String,
        public var id: Int32
    ) {}

    public func serialize(): DataModel {
        DataModelStruct().add(field<String>("name", name)).add(field<Int32>("id", id))
    }

    public static func deserialize(dm: DataModel): Person {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }

        Person(
            String.deserialize(dms.get("name")),
            Int32.deserialize(dms.get("id"))
        )
    }
}
