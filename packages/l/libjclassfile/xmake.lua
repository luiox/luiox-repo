-- libjclassfile 包定义（本仓只存定义，源码来自 github.com/luiox/libjclassfile）
--
-- 机制同 libjstr：add_urls 指向 git 仓库 + add_versions 第二参数锁 commit。
-- xmake 用系统 git 克隆并 checkout 到锁定 commit，随后在本包沙箱内独立构建
-- 安装（不进消费工程的 target 图）。
--
-- 发版/升级：在 libjclassfile 仓库定版后，于此文件 add_versions 追加新版本
-- 条目（既有条目只追加不修改）；消费项目自行择机升级。
--
-- 链接说明：整包单库（links = libjclassfile）。libjclassfile 工程自身
-- xmake.lua 已声明 libca/libjstr 依赖，包沙箱内自解析；下方 add_deps 是给
-- 消费方的传递声明（另一回事，不可省）。libca modules 取 luiox 家族统一
-- 超集 core,str,log,crypto,zip（同一消费图内各包的 libca 配置必须一致，
-- 否则 xmake 报 conflict configs dependencies）。

package("libjclassfile")
    set_homepage("https://github.com/luiox/libjclassfile")
    set_description("JVM classfile read/write library aligned with CAFED00D core behavior (git direct package)")
    set_license("MIT")

    add_urls("https://github.com/luiox/libjclassfile.git")

    -- 语义版本名 + 锁定 commit。版本条目只追加、不修改。
    -- 0.0.1 = 首个独立仓基线（命名空间未对齐发布版 libjstr，勿消费）。
    -- 0.0.2 = jstr 命名空间对齐发布版 libjstr + 自研测试门面 + 双平台 CI。
    add_versions("0.0.1", "1130c16f35cbcfeef6770ba1f8fb2362e5fc8ff1") -- 基线（勿消费）  2026-10-12
    add_versions("0.0.2", "aabc22e1858279e2d98ef517d7d5160801b85c95") -- 命名空间对齐    2026-10-12
    -- 0.0.3 = 自 0.0.2 以来 7 个提交，其中 6 个改源码和测试，1 个只改文档。ClassFile 新增 adoptAttribute / adoptField / adoptMethod 所有权采纳入口。
    -- 畸形输入下的修复：模块类降级时指令引用的 CpModule / CpPackage 随指令保留，不再释放后使用；CpRef 指令写路径遇到 null 条目时写前抛 InvalidClassException；ConstPool 迭代器跳过空槽不再卡死，set 拒绝宽槽和窄槽错配；CodeAttribute::cpAccesses 补上指令引用循环。
    add_versions("0.0.3", "9cb16103f5bb397a9cb4a1fe09a53932f11cd7dc") -- adopt 采纳入口 + 畸形输入修复  2026-10-14

    -- libca modules 对齐消费项目（mjbase/mjt）LUIOX_LIBCA_MODULES 家族统一
    -- 超集：包定义 add_deps 不吃消费方 requireconfs（实测），更小模块集会让
    -- 消费图多出一个 libca 实例（链接闭包多条 -libpath）。
    add_deps("libca", {configs = {modules = "core,crypto,str,fs,env,io,json,net,http,process,opt,thread,log,zip,resources,i18n,test"}})
    add_deps("libjstr")

    on_load(function (package)
        package:add("links", "libjclassfile")
        -- 语言标准传导：公开头使用 C++17（同 libjstr 包口径）。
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
        assert(package:has_cxxincludes("jclassfile/io/class_file_reader.hpp", {configs = {languages = "cxx17"}}))
    end)
package_end()
