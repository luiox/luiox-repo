-- libjhasm 包定义（本仓只存定义，源码来自 github.com/luiox/libjhasm）
--
-- 机制同 libca：add_urls 指向 git 仓库 + add_versions 第二参数锁 commit。
-- xmake 用系统 git 克隆并 checkout 到锁定 commit，随后在本包沙箱内
-- 独立构建安装（不进消费工程的 target 图）。
--
-- 发版/升级：在 libjhasm 仓库定版后，于此文件 add_versions 追加新版本条目
-- （既有条目只追加不修改）；消费项目自行择机升级。
--
-- 链接说明：整包单库（links = libjhasm）。后端依赖按版本分支：0.0.x =
-- libjblw → libjbytecode（链接层传递链）；0.3.0 起 = libjbc（后端整体切
-- 换，libjblw/libjbytecode 退役）。公开头另含 libca 头，传导全靠 deps，
-- 缺任一在消费方编译/链接期炸 C1083/LNK2019。libca modules 取 luiox 家族
-- 统一超集（同一消费图内各包的 libca 配置必须一致，否则报 conflict
-- configs）。

package("libjhasm")
    set_homepage("https://github.com/luiox/libjhasm")
    set_description("JAsm JVM assembly text parse/analyze/compile/print library (git direct package)")
    set_license("MIT")

    add_urls("https://github.com/luiox/libjhasm.git")

    -- 语义版本名 + 锁定 commit。版本条目只追加、不修改。
    -- 0.0.1 = 首个独立仓基线（命名空间 jhasm，MIT）。
    add_versions("0.0.1", "f2ed2f0cdc6701526861f7823f100948294287a9") -- 迁移基线 2026-10-12
    -- 0.3.0 = 后端整体切换 libjbc 0.4.18（退役 libjblw/libjbytecode 依赖，
    -- JvmCompilerOptions 改 majorVersion/minorVersion u16 直载，JvmCompileResult
    -- 只带 bytes 不带旧栈模型视图）。
    add_versions("0.3.0", "d1ae5eaab74d0b68a22970562fa21402624d52a0") -- libjbc 后端合入 main 头  2026-10-26
    -- 0.3.1 = strict 复核三面补全（字段操作描述符直读、虚分发接收者/ARETURN
    -- 名字互赋）+ anewarray 落码改组件口径（JVMS 6.5，javac 同形；打印侧
    -- 按 CP 原样，两种既有形态均可往返）。
    add_versions("0.3.1", "2c07b097b1a098d5036961910db199a1c8535b55") -- strict 复核/anewarray 合入 main 头  2026-10-27
    -- 0.3.2 = ARETURN 数组形态按签名精确匹配（strict 契约语义，协变捷径
    -- 三路诊断齐发；接 0.3.1 的复核三面补全）。
    add_versions("0.3.2", "b417276e783cd7bdb7ce3a142a91bf64c306b84d") -- areturn 收紧合入 main 头  2026-10-27
    -- 0.3.3 = escape 转义孤立代理单元（无高低配对的 D800-DFFF 落 \uXXXX 文本，
    -- 合法代理对呈现不变）：CP Utf8 携带 CESU-8 孤立代理（混淆语料加密常量
    -- 常态）时，文本面不再被 Utf16String::to_utf8_string 重编码一票否决；
    -- 装配侧 unescape + modifiedUtf8 逐位还原，往返字节可逆。
    add_versions("0.3.3", "e4fb91fc16d82ef28998b88951b9beb6378502ee") -- 孤立代理转义合入 main 头  2026-10-29
    -- 0.3.4 = 自 0.3.3 以来 16 个提交。新增 r 和 s 两种 Jasm 方言：jhasm/dialect.hpp 的 JvmDialect，assemble 按首行的方言声明选择，disassemble 和打印接口可以指定方言。
    -- 方法体超过 64KB 时在编译前报带方法名和实际大小的诊断，goto 和 jsr 导出时自动加宽，两项都来自后端 libjbc 的跟进（源仓内联的 libjbc 0.4.22 跟进到 0.4.24）。
    -- 编译和打印的诊断带成员归属，编译错误保留 Jasm 源位置；助记符反查改走 libjbc 码表；jvm_compiler 按常量、注解、方法体拆成多个文件；修 GCC 下的两处编译错误。
    -- 源仓内联的 libjbc 0.4.24 与本仓 0.4.24 不是同一个提交，本仓从 0.4.26 起才带 CodeDom::encodedSize。包面的 libjbc 是裸名依赖，按包仓最新版解析。
    add_versions("0.3.4", "799926d57c4f7f3c7d4c869734353203954e03f3") -- r/s 双方言合入 main 头  2026-11-17

    -- 后端依赖按版本分支（uikit 同款 on_load 动态 deps；包定义静态 add_deps
    -- 不吃消费方 requireconfs（实测），故 libca 静态、后端分支动态）。
    -- libca modules 对齐消费项目（mjbase/mjt）LUIOX_LIBCA_MODULES 家族统一
    -- 超集：更小模块集会让消费图多出一个 libca 实例（链接闭包多条
    -- -libpath）。
    add_deps("libca", {configs = {modules = "core,crypto,str,fs,env,io,json,net,http,process,opt,thread,log,zip,resources,i18n,test"}})

    on_load(function (package)
        if package:version():ge("0.3.0") then
            package:add("deps", "libjbc")
        else
            package:add("deps", "libjblw")
            package:add("deps", "libjbytecode")
        end
        package:add("links", "libjhasm")
        -- 语言标准传导：公开头使用 C++17（同 libca 包口径）。
        if package:is_plat("windows") then
            package:add("cxxflags", "/std:c++17")
        else
            package:add("cxxflags", "-std=c++17")
        end
    end)

    on_install("windows", "linux", "macosx", function (package)
        -- 包安装只装库本体：unittest 为开发态目标。
        import("package.tools.xmake").install(package, {with_tests = false})
    end)

    on_test(function (package)
        assert(package:has_cxxincludes("jhasm/util/range.hpp", {configs = {languages = "cxx17"}}))
        -- 链接级自检：Range::overlap 的 .cpp 侧实现，强制解析 libjhasm 与
        -- 后端传递链符号（缺任一传递依赖即在此暴露）。
        assert(package:check_cxxsnippets({test = [[
            #include "jhasm/util/range.hpp"
            int main() {
                return jhasm::util::Range::overlap(0, 2, 1, 3) ? 0 : 1;
            }
        ]]}, {configs = {languages = "cxx17"}}))
    end)
