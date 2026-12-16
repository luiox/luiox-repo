package("libdex")
    set_homepage("https://github.com/luiox/libdex")
    set_description("DEX read/write library with a lazy DexFile DOM and Smali assembly/disassembly")
    set_license("MIT")

    add_urls("https://github.com/luiox/libdex.git")
    -- Preserve the source revision already consumed by mjt's APK/DEX analysis.
    add_versions("0.0.1", "a5fae5a3c788d8d85bf32bd21633a84a9525927a")
    -- 0.0.2 = 源仓声明版本号 0.0.2，依赖升到 libca 0.0.17 和 libjstr 0.0.5。
    -- 自 0.0.1 以来其余提交只改文档。
    add_versions("0.0.2", "9213128750650bab33fa3148b009a36bbac6ad4d")

    -- 和家族里其它包一样只写裸名，版本由消费方的钉版决定。写死版本的话，钉了
    -- 别的 libca 或 libjstr 版本的消费方会在依赖图里多出一个实例。
    add_deps("libca", {configs = {modules = "core,crypto,str,fs,env,io,json,net,http,process,opt,thread,log,zip,resources,i18n,test"}})
    add_deps("libjstr")
    add_deps("zlib")

    on_load(function (package)
        -- GNU ld must see the dependent Smali archive before the DEX archive.
        package:add("links", "libsmali", "libdex")
        if package:is_plat("windows") then
            package:add("cxxflags", "/std:c++17", "/utf-8")
        else
            package:add("cxxflags", "-std=c++17")
        end
    end)

    on_install("windows", "linux", "macosx", function (package)
        import("package.tools.xmake").install(package, {with_tests = false})
    end)

    on_test(function (package)
        assert(package:check_cxxsnippets({test = [[
            #include "dex/dex.hpp"
            #include "smali/assemble.hpp"
            int main(int argc, char** argv) {
                auto file = dex::core::DexFile::createEmpty(35);
                if (!file || dex::get_lib_version() == nullptr) return 1;
                dex::smali::SmaliAssembler assembler(*file);
                auto assembled = assembler.assembleClass(
                    ".class public Lpackage/Test;\n"
                    ".super Ljava/lang/Object;\n");
                return assembled.is_ok() && argc >= 0 ? 0 : 1;
            }
        ]]}, {configs = {languages = "cxx17"}}))
    end)
