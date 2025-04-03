package ginger.test

import std.unittest.*
import std.unittest.testmacro.*
import ginger.*

@Test
func test_buildFullPath() {
    @Assert(buildFullPath("http://localhost:8080","hello"),"http://localhost:8080/hello")
    @Assert(buildFullPath("http://localhost:8080/","/hello"),"http://localhost:8080/hello")
    @Assert(buildFullPath("http://localhost:8080/","hello"),"http://localhost:8080/hello")
    @Assert(buildFullPath("http://localhost:8080","/hello"),"http://localhost:8080/hello")
    @Assert(buildFullPath("","http://localhost:8080/hello"),"http://localhost:8080/hello")
    @Assert(buildFullPath("http://localhost:8080/hello",""),"http://localhost:8080/hello")
    @Assert(buildFullPath("http://localhost:8080/hello","/"),"http://localhost:8080/hello")
}
