-- libca 包定义（本仓只存定义，源码来自 github.com/luiox/libca）
--
-- 机制：add_urls 指向 git 仓库 + add_versions 第二参数锁 commit。
-- xmake 用系统 git 克隆并 checkout 到锁定 commit，随后在本包沙箱内
-- 独立构建安装（不进消费工程的 target 图）。
-- git 认证走系统凭据（SSH agent / Windows 凭据管理器），无额外配置。
--
-- 发版/升级：在 libca 仓库定版后，于此文件 add_versions 追加新版本条目
-- （既有条目只追加不修改，见 README 可复现纪律）；消费项目自行择机升级。
--
-- 链接说明（按需子库）：不再整包 add_links。消费方通过 modules config 选择
-- 需要的模块，on_load 按 MODULE_DEPS 闭包展开并按依赖序传导 links：
--   add_requires("libca 0.0.7", {configs = {modules = "core,str,json"}})
--   modules = "all"（默认）= 除 test 外全部模块。
--   test 模块须显式点名（依赖 gtest，消费方须自带 gtest 包）。
-- 未知名直接 raise，防止拼错静默丢链接。
-- 模块间依赖以 libca/<module>/xmake.lua 的 target add_deps 为准，改 libca
-- 模块依赖时须同步本表。
-- libca 源内系统库依赖走各模块 target 的 add_syslinks（ws2_32/iphlpapi/
-- user32/bcrypt/dbghelp/dl/pthread/rt），不随安装传导，故包定义按平台补齐
-- （按平台全量声明，未用到的系统库由链接器自行裁剪，无副作用）。

package("libca")
    set_homepage("https://github.com/luiox/libca")
    set_description("C++ foundation library: core/str/fs/io/json/net/http/log/zip (git direct package)")
    set_license("Apache-2.0")

    add_urls("https://github.com/luiox/libca.git")

    -- 语义版本名 + 锁定 commit。版本条目只追加、不修改。
    -- 0.0.1 = 首个迁移基线（原 submodule 指针，2026-08-27）。
    add_versions("0.0.1", "1ab29dea31c6649fccc8d83ae3312264a88b5f1f")
    -- 0.0.2~0.0.6 = 存量消费方 submodule 指针快照（迁移期零 API 变化对齐用，
    -- 全部消费方对齐同一版本后可废弃）。
    -- 注意 0.0.2 是嵌入式代 libca（libca.em 形态、交叉编译消费），不适用本包
    -- 的桌面构建路径，仅为版本编号连续性保留，勿消费。
    add_versions("0.0.2", "0c901e411fbcd6acb28bee2aee3634fcb524332c") -- 2026-04-02
    add_versions("0.0.3", "e7d25ac654ad7b7c5b7305388483cde7db94a2ba") -- 2026-07-26
    add_versions("0.0.4", "d6676b8da6b7ae723207e9fe2b34837073b0c2f8") -- 2026-08-23
    add_versions("0.0.5", "0a5f1a21d5772614e3cb30c5be3b7c19aa871008") -- 2026-08-24
    add_versions("0.0.6", "2d005cbbfe2433864177ce29a5e6d5c94b9f61c0") -- 2026-09-03
    -- 0.0.7 = em 拆分发版：libca.em 整体迁出至 luiox/libca-em（PR libca#217 squash），
    -- 本包自此不再含 em；with_em 选项已从 libca 删除（on_install 按版本门控）。
    add_versions("0.0.7", "5d7d0b21dbd6c660be0fc798870cb07df86d706d") -- em 拆分           2026-09-15
    -- 0.0.8 = opt 新增 HelpTable 两列 help 行表（）：渲染期 UTF-8 码点计宽补齐，
    -- 替代手工空格对齐；纯新增 API，无不兼容变更。
    add_versions("0.0.8", "560d263f36b257699681371a8d6192079d16ff02") -- opt HelpTable     2026-09-17
    -- 0.0.9 = 九支批合并发版：str UTF-8 严格校验/时间严格解析、fs *_ex 与原子创建、
    -- http 流式收发与协议健壮性、config 持久化出口、zip 异常→Result 全迁移（含溢出
    -- 守卫 Err(UNSUPPORTED) 化）、udp set_ttl；ui 模块已移除，MODULE_DEPS 同步删除
    -- ui 条目（上游 CHANGELOG [0.0.9] 全局节有消费方迁移说明）。
    add_versions("0.0.9", "f3bae80b5b97a4e545d55c2dcea3c42ab2ee6871") -- 九支批+ui 移除   2026-10-01
    -- random/crypto 原语（SplitMix64/Xorshift32 header-only、DES FIPS 46-3 全套）、
    -- 包定义 Windows syslinks 补 Iphlpapi（on_test net 自检按 >=0.0.8 版本门控）。
    add_versions("0.0.10", "bcbfebb4491238dd163f2a0fe5157b2085416457") -- PRNG+DES+Iphlpapi 2026-10-02
    -- Utf8String::clone 单分配化（私有 uninitialized_t 标记构造，非空 clone
    -- 2→1 alloc）：仅新增私有标记构造，不引入数据成员/虚函数，API/ABI 兼容，
    -- 公开签名不动；上游 CHANGELOG [0.0.11] 节无 [不兼容] 条目。
    add_versions("0.0.11", "6bcaed70daf58ef68b39ed43e1e57a7c81a5d970") -- clone 单分配     2026-10-03
    add_versions("0.0.12", "647bbc91f03380042c9c426a886deb94a7812df2") -- #228 测试覆盖+iphlpapi 文档 2026-10-03
    -- opt HelpTable 排版能力扩展（：多列布局/原样行块/折行/CJK 显示宽，
    -- 纯加法）+ fs 纯测试覆盖 + FileMetadata 注释口径卡；上游 CHANGELOG [0.0.13]
    -- 节无 [不兼容] 条目。
    add_versions("0.0.13", "b1d51dd3e6d1b8e9186e560290fc4a2dbe5be4f9") -- opt HelpTable+fs 测试 2026-10-03
    add_versions("0.0.14", "42412def256acc5476fc446c7a9df84c4671a254") -- fs::Path + 解析器 Path 化（闭包补 fs）；组名/文档纠偏 2026-10-10
    -- zip Windows 非 ASCII 路径经 OsString→_wfopen（zip 新增 libca_str 直接依赖，
    -- MODULE_DEPS 已同步）；json/ini/toml 数字转换 from_chars/to_chars locale 加固；
    -- fs glob 手写匹配器弃 std::regex；str string_util 去 stringstream；测试侧
    -- u8path 清零。上游 CHANGELOG [0.0.15] 无接口不兼容（zip 闭包新增 libca_str）。
    add_versions("0.0.15", "f957c979a618d9e485eb1b343b18ebe292597df3") -- zip UTF-8 路径+locale 加固 2026-10-11
    -- 0.0.16 = fs 读路径 iostream→C stdio（stdio_file.hpp 公开头 StdioFile /
    -- open_stdio / read_file_all，六个解析器 read_file 接入，读失败消息
    -- failed to read）；crypto SHA-3 按 FIPS 202 重写（NIST 官方向量锁定）。
    -- 上游 CHANGELOG [0.0.16] 无接口不兼容。
    add_versions("0.0.16", "38deb16fe1fc97ee00e5bea3d38ee06a1b12874d") -- fs 读 stdio + SHA-3 重写 2026-10-19
    -- 0.0.17 = 自 0.0.16 以来 16 个提交，加上定版提交。thread 新增 ScheduledExecutor：有界的延迟和周期任务调度，返回取消句柄和 future。
    -- time 为 Duration 和 Timestamp 增加带溢出检查的 constexpr 运算，以及负 Unix 时间戳向下取整的接口。
    -- str 增加拥有型 UTF-16 转换和编码名归一，其余提交是文档和单元测试。
    -- 不兼容：移除 core/wrapper.hpp 里已弃用的 ca::Singleton<T>。默认构造的单例改用 ca::MeyersSingleton<T>::get_instance()，带构造参数的实例由调用方自己持有。上游 CHANGELOG 的 0.0.17 小节和 README 的迁移小节有说明。
    -- 模块依赖表与源仓各模块的 add_deps 一致，没有新增第三方依赖。
    add_versions("0.0.17", "60b0614db36539a75871e90e41e621053247b5ad") -- 定版，ScheduledExecutor、时间边界检查、移除 Singleton 2026-12-17

    -- libca_str 的 format.hpp 在公开头里包含 fmt/core.h，str 以 fmt(header-only)
    -- 为公开接口依赖，包必须传递声明，消费方才能拿到 fmt 的包含路径。
    add_deps("fmt", {configs = {header_only = true}})

    add_configs("zip", {description = "Enable libca.zip module (pulls zlib).", default = true, type = "boolean"})
    add_configs("spdlog", {description = "Enable spdlog backend for libca.log.", default = false, type = "boolean"})
    add_configs("openssl", {description = "Enable optional OpenSSL HTTPS client.", default = false, type = "boolean"})
    add_configs("modules", {description = "Comma-separated modules to link, e.g. \"core,str,json\"; \"all\" (default) = everything except test.", default = "all", type = "string"})

    -- 模块直接依赖表（源头：libca/<module>/xmake.lua target add_deps）。
    -- 展开 modules config 为依赖序 links：闭包补全直接依赖，逆后序输出
    -- （被依赖者在前，ld 依赖序）。未知名 raise，防拼错静默丢链接。
    on_load(function (package)
        local MODULE_DEPS =
        {
            core       = {},
            collection = {"core"},
            config     = {"core", "json", "fs"},
            crypto     = {"core"},
            csv        = {"core", "str", "fs"},
            env        = {"core", "str"},
            fs         = {"core", "str"},
            http       = {"net", "thread", "str"},
            i18n       = {"core", "str"},
            ini        = {"core", "str", "fs"},
            io         = {"core", "str"},
            json       = {"core", "str", "fs"},
            log        = {"core", "str"},
            net        = {"io", "str", "collection"},
            opt        = {"core", "str"},
            process    = {"core", "str"},
            random     = {"core", "crypto"},
            resources  = {"core"},
            str        = {"core"},
            test       = {"core"},
            thread     = {"core", "str"},
            time       = {"core"},
            toml       = {"core", "str", "fs"},
            uuid       = {"core", "crypto"},
            xml        = {"core", "str", "fs"},
            yaml       = {"core", "str", "fs"},
            zip        = {"core", "str"}
        }
        local requested = {}
        local value = package:config("modules")
        if value == nil or value == "" or value == "all" then
            for name, _ in pairs(MODULE_DEPS) do
                if name ~= "test" then
                    requested[name] = true
                end
            end
        else
            for name in value:gmatch("[%w_]+") do
                -- 沙盒边界上的字符串可能是包装对象，直接 [] 索引不命中，
                -- 用 pairs 全等匹配解析模块名（27 项线性扫描，配置期一次性成本）。
                local deps
                for k, v in pairs(MODULE_DEPS) do
                    if tostring(k) == tostring(name) then
                        deps = v
                        break
                    end
                end
                if not deps then
                    raise("libca package: unknown module \"%s\" in modules config (known: core, str, json, ...; \"all\" = everything except test)", tostring(name))
                end
                requested[tostring(name)] = deps
            end
        end
        local ordered = {}
        local marks = {}
        local visit
        visit = function (name)
            if marks[name] == 2 then
                return
            end
            assert(marks[name] ~= 1, "libca package: module dependency cycle at " .. name)
            marks[name] = 1
            for _, dep in ipairs(MODULE_DEPS[name]) do
                visit(dep)
            end
            marks[name] = 2
            table.insert(ordered, name)
        end
        for name, _ in pairs(requested) do
            visit(name)
        end
        -- ordered 依赖在前，links 需要 ld 依赖序（依赖者在后），逆序输出。
        for i = #ordered, 1, -1 do
            package:add("links", "libca_" .. ordered[i])
        end
        -- 语言标准传导：libca 公开头部量使用 C++17（本 xmake 包解释器不支持
        -- set_languages，用 on_load 注入编译标志传导给消费方 target）。
        if package:is_plat("windows") then
            package:add("cxxflags", "/std:c++17")
        else
            package:add("cxxflags", "-std=c++17")
        end
    end)

    -- libca 模块 target 的 add_syslinks 不随包安装传导，此处按平台补齐
    -- （macos 的 dl/pthread 在 libSystem 内，无需声明）。
    -- Iphlpapi：net 模块 sock_util.cpp 的 interface_list 调 GetAdaptersAddresses
    -- （libca 50bb642 引入），缺失时包消费方链接报 LNK2019 __imp_GetAdaptersAddresses
    -- （消费方实测）。
    if is_plat("windows", "mingw") then
        add_syslinks("User32", "Gdi32", "Bcrypt", "DbgHelp", "Ws2_32", "Iphlpapi")
    elseif is_plat("linux") then
        add_syslinks("dl", "pthread", "rt")
    end

    on_install("windows", "linux", "macosx", function (package)
        local configs = {}
        -- 包安装只装库本体：em/demo/unittest 均为开发态目标，包构建一律关闭。
        -- with_em 自 0.0.7 起已随 em 拆分从 libca 删除，仅对旧版本传递。
        if package:version():lt("0.0.7") then
            configs.with_em = false
        end
        -- with_demo 自 0.0.14 起从 libca 删除（仓库本无 demo target），仅对旧版本传递。
        if package:version():lt("0.0.14") then
            configs.with_demo = false
        end
        configs.with_tests = false
        -- 开关按版本门槛传递：xmake 对未定义 option 报 Invalid option 硬错。
        -- with_spdlog 自 0.0.4（2026-08-23）引入；with_zip 自 0.0.6（2026-09-03）引入。
        if package:version():ge("0.0.4") then
            configs.with_spdlog = package:config("spdlog")
        end
        if package:version():ge("0.0.6") then
            configs.with_zip = package:config("zip")
        end
        configs.with_openssl = package:config("openssl")
        import("package.tools.xmake").install(package, configs)
    end)

    on_test(function (package)
        assert(package:has_cxxincludes("libca/core/result.hpp", {configs = {languages = "cxx17"}}))
        -- 链接级自检：取 str 模块非内联函数地址，强制符号解析走 libca_str+libca_core。
        -- 仅当 str 在链接闭包内时执行（modules 可能只点名 core）。
        local modules = package:config("modules")
        if modules == nil or modules == "" or modules == "all" or modules:find("str", 1, true) then
            assert(package:check_cxxsnippets({test = [[
                #include "libca/str/charset.hpp"
                int main(int argc, char** argv) {
                    auto f = &ca::str::CharsetConverter::utf8_to_wide;
                    return f != nullptr && argc >= 0 ? 0 : 1;
                }
            ]]}, {configs = {languages = "cxx17"}}))
        end
        -- 链接级自检（net）：取 interface_list 地址，强制解析 libca_net 的
        -- sock_util.obj 符号（引用 Ws2_32/Iphlpapi）。包 syslinks 补齐清单缺失时
        -- 安装期即失败，防再发"库装上了、消费方链接炸"这类回归。
        -- net 模块头 sock_util.hpp 自 0.0.8（libca 560d263）才存在，对更早的
        -- 锁定版本此自检会在 on_test 编译期直接打死，按版本门控（评审 R7）。
        if package:version():ge("0.0.8") then
            if modules == nil or modules == "" or modules == "all" or modules:find("net", 1, true) then
                assert(package:check_cxxsnippets({test = [[
                    #include "libca/net/sock_util.hpp"
                    int main(int argc, char** argv) {
                        auto f = &ca::net::interface_list;
                        return f != nullptr && argc >= 0 ? 0 : 1;
                    }
                ]]}, {configs = {languages = "cxx17"}}))
            end
        end
    end)
