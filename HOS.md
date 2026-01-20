# 如何在DevEco Studio 6.0.2中使用ginger

ginger使用了stdx，因此如果想在DevEco Studio 6.0.2中使用ginger，需要一些特殊配置。

0. 参考 https://gitcode.com/Cangjie/HarmonyOS-Examples/blob/6.0.2/3-AIChat/entry/build-profile.json5 添加abiFilters。
1. 参考 https://gitcode.com/Cangjie/HarmonyOS-Examples/tree/6.0.2/3-AIChat/entry 将stdx放在项目中。
2. 参考 https://gitcode.com/zhangyin_gitcode/hos_ginger_demo/tree/master/entry/stdx 重命名上述文件夹。
3. 设置操作系统环境变量 CANGJIE_STDX_PATH 指向项目的stdx路径，采用/而非\作为分隔符，即c:/而非c:\，不要以/结尾。
4. 参考 https://gitcode.com/Cangjie/HarmonyOS-Examples/blob/6.0.2/3-AIChat/entry/src/main/module.json5 设置requestPermissions。
5. 参考 https://gitcode.com/zhangyin_gitcode/hos_ginger_demo/blob/master/entry/cjpm.toml 设置target：

```toml
[target.aarch64-linux-ohos]
  compile-option = "-B \"${DEVECO_CANGJIE_HOME}/build-tools/third_party/llvm/bin\" -B \"${DEVECO_OH_NATIVE_HOME}/sysroot/usr/lib/aarch64-linux-ohos\" -L \"${DEVECO_OH_NATIVE_HOME}/sysroot/usr/lib/aarch64-linux-ohos\" -L \"${DEVECO_OH_NATIVE_HOME}/llvm/lib/clang/15.0.4/lib/aarch64-linux-ohos\" -L \"${DEVECO_OH_NATIVE_HOME}/llvm/lib/aarch64-linux-ohos\" --sysroot \"${DEVECO_OH_NATIVE_HOME}/sysroot\""
[target.aarch64-linux-ohos.bin-dependencies]
  path-option = ["${AARCH64_LIBS}", "${AARCH64_MACRO_LIBS}", "${AARCH64_KIT_LIBS}", "./stdx/linux_ohos_aarch64_llvm/dynamic/stdx"]
  package-option = {}

[target.x86_64-linux-ohos]
  compile-option = "-B \"${DEVECO_CANGJIE_HOME}/build-tools/third_party/llvm/bin\" -B \"${DEVECO_OH_NATIVE_HOME}/sysroot/usr/lib/x86_64-linux-ohos\" -L \"${DEVECO_OH_NATIVE_HOME}/sysroot/usr/lib/x86_64-linux-ohos\" -L \"${DEVECO_OH_NATIVE_HOME}/llvm/lib/clang/15.0.4/lib/x86_64-linux-ohos\" -L \"${DEVECO_OH_NATIVE_HOME}/llvm/lib/x86_64-linux-ohos\" --sysroot \"${DEVECO_OH_NATIVE_HOME}/sysroot\""
[target.x86_64-linux-ohos.bin-dependencies]
  path-option = ["${X86_64_OHOS_LIBS}", "${X86_64_OHOS_MACRO_LIBS}", "${X86_64_OHOS_KIT_LIBS}", "./stdx/linux_ohos_x86_64_llvm/dynamic/stdx"]

[target.x86_64-unknown-windows-gnu.bin-dependencies]
  path-option = ["${X86_64_LIBS}", "${X86_64_MACRO_LIBS}"]
  package-option = {}
```

6. cjpm.toml中添加ginger依赖，使用1.1.0_hos分支
7. 测试ginger：

```
import ginger.default.*

let httpString = get("http://json2cangjie.cn").readString()
```

## Demo

参见 https://gitcode.com/zhangyin_gitcode/hos_ginger_demo

## 已知问题

* std或者stdx中cookie处理函数存在bug，会导致cpp异常。因此使用ginger或HttpClient访问多数网站都会遇到问题。但由于Web服务不需要Cookie，因此不造成影响。

## 依赖stdx的HOS三方库开发建议

如果HOS三方库中需要使用stdx，建议参考 https://gitcode.com/Cangjie-SIG/ginger/blob/1.1.0_hos/cjpm.toml 配置cjpm.toml，并采用上述方法配置项目的stdx。