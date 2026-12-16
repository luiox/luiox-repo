-- libjzip 包定义（本仓只存定义，源码来自 github.com/luiox/libjzip）
--
-- 机制同 libca：add_urls 指向 git 仓库 + add_versions 第二参数锁 commit。
-- xmake 用系统 git 克隆并 checkout 到锁定 commit，随后在本包沙箱内
-- 独立构建安装（不进消费工程的 target 图）。
--
-- 发版/升级：在 libjzip 仓库定版后，于此文件 add_versions 追加新版本条目
-- （既有条目只追加不修改，见 README 可复现纪律）；消费项目自行择机升级。
--
-- 链接说明：整包单库（links = libjzip），无模块拆分。libjzip 工程自身
-- xmake.lua 自声明 libca 依赖（modules=core,zip,test，随库升级换版）与 zlib 依赖，
-- 包沙箱内自解析；下方 add_deps 是给消费方的传递声明（另一回事，不可省）：
--   - libca：公开头包含 libca/core/*.hpp，实现引用 ca::zip::ZipFile/Crc32
--     （libca_zip）。libca modules 取 luiox 家族统一超集 core,str,log,crypto,zip
--     （同一消费图内各包配置必须一致，否则 xmake 报冲突）。
--   - zlib：实现层 8 个文件直接调用 zlib（uncompress/compress 等），静态库
--     留未解析符号，消费方须链 zlib（同 libca 包对 fmt 的传递声明先例）。

package("libjzip")
    set_homepage("https://github.com/luiox/libjzip")
    set_description("JVM-tolerant ZIP/JAR reading & writing library (git direct package)")
    set_license("MIT")

    add_urls("https://github.com/luiox/libjzip.git")

    -- 语义版本名 + 锁定 commit。版本条目只追加、不修改。
    -- 0.0.1 = 首个独立仓基线（自 上游项目 libs/libjzip 快照迁移，MIT）。
    add_versions("0.0.1", "9d7cc2036f274da35f93cd9e9852ea30b7792db4") -- 迁移基线     2026-10-10
    add_versions("0.0.2", "9ce2357361339d66fea4b3fc4d79e5aad29a57b7") -- libca 0.0.14 2026-10-11
    -- 0.0.3 = 质量审查修缮：ZIP64 窗口下限早退（封伪造 locator / 无符号下溢 / 越界
    -- 读）、写侧 zlib uInt 上限防线、测试 skip 审计与 AdaptingZipReaderTests 移植、
    -- 死代码清理；libca 锁 0.0.16。[不兼容] 公共头移除零调用点的 readJvmStrict。
    add_versions("0.0.3", "6173feefd1a73ce1bdd926332a74cb39c64a408e") -- 健壮性修缮 + libca 0.0.16 2026-10-19
    -- 0.0.4 = 边界与写入器修缮合入：读路径边界检查改减法比较（拒绝负 baseOffset
    -- 映射）、DirectZipWriter 拒绝超出 ZIP32 宽度的字段、JVM 读取零长度条目不再
    -- 吞掉后续结构、CopyingZipPartMapper 返回独立深拷贝（深拷贝不保留 LOC/CEN
    -- 互链，应置于映射链末端）、RecompressingZipWriter 不丢条目并按
    -- defaultEntryOutputCap 限制解压输出。接口纯新增（decompressor.hpp 增
    -- defaultEntryOutputCap）。CI pull_request 触发放宽到 fix/**，治理文件对齐。
    add_versions("0.0.4", "cf7d2e2bb8bcd88aec1b8f31aaff0a8272a29cf0") -- ZIP32 边界 + 写入器修缮 2026-10-21
    -- 0.0.5 = 零大小条目修复收尾：JvmLocalFileHeader::adoptLinkedCentralDirectoryValues
    -- 对 CEN 权威大小 0 强制对齐空数据（0.0.4 的 ceiling 修复只覆盖邻接头恰好
    -- 落在数据起点的形态，垃圾间隔与 bit3 零大小数据描述符仍漏，前向扫描塞进
    -- fileData 的邻接结构字节按 CEN 权威清空）；ZipIO::decompressLocalFile 对
    -- 无流字节 DEFLATED 条目回空（与 STORED 直通一致，不再拿空输入喂 zlib 换
    -- Z_BUF_ERROR），非零长敌意流异常通道不变。反证用例 4 案（修复前全红）。
    -- 接口零变化。
    add_versions("0.0.5", "294f886569a9e2081dba061181c65359a841a00e") -- 零大小条目 adopt 空对齐 + 空负载 DEFLATED 回空 2026-11-07
    -- 0.0.6 = 源仓根 xmake.lua 首次声明 set_version，版本号与词条对齐；
    -- libca 升到家族统一的 0.0.17（模块仍是 core、zip、test）。自 0.0.5 以来
    -- 只有注释和文档的变更，没有代码逻辑变更。
    add_versions("0.0.6", "92ba90cb0615547721df57b08cc23e381f8fdd50") -- 声明版本号 + libca 0.0.17 2026-12-17

    -- 公开头/实现的传递依赖（见头部链接说明）：省略任一条，消费方分别在
    -- 编译期（libca 头）或链接期（libca_zip/zlib 符号）炸 LNK2019/C1083。
    -- libca modules 对齐消费项目（mjbase/mjt）LUIOX_LIBCA_MODULES 家族统一
    -- 超集：包定义 add_deps 不吃消费方 requireconfs（实测），更小模块集会让
    -- 消费图多出一个 libca 实例（链接闭包多条 -libpath）。
    add_deps("libca", {configs = {modules = "core,crypto,str,fs,env,io,json,net,http,process,opt,thread,log,zip,resources,i18n,test"}})
    add_deps("zlib")

    on_load(function (package)
        package:add("links", "libjzip")
        -- 语言标准传导：公开头使用 C++17（同 libca 包口径）。
        if package:is_plat("windows") then
            package:add("cxxflags", "/std:c++17")
        else
            package:add("cxxflags", "-std=c++17")
        end
    end)

    on_install("windows", "linux", "macosx", function (package)
        -- 包安装只装库本体：unittest/origintest/crossval 均为开发态目标。
        import("package.tools.xmake").install(package, {with_tests = false})
    end)

    on_test(function (package)
        assert(package:has_cxxincludes("jzip/zip_io.hpp", {configs = {languages = "cxx17"}}))
        -- 链接级自检：真写一个单条目 zip，强制解析 libjzip + libca_zip +
        -- libca_core + zlib 的符号链（缺任一传递依赖即在此暴露）。
        assert(package:check_cxxsnippets({test = [[
            #include "jzip/zip_io.hpp"
            #include <memory>
            #include <vector>
            int main(int argc, char** argv) {
                jzip::ZipArchive archive;
                auto part = std::make_unique<jzip::LocalFileHeader>();
                part->setFileName("t");
                part->setFileData(std::vector<ca::u8>{'x'});
                archive.addPart(std::move(part));
                return jzip::ZipIO::writeDirect(archive).size() > 0 && argc >= 0 ? 0 : 1;
            }
        ]]}, {configs = {languages = "cxx17"}}))
    end)
