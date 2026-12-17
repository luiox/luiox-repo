# luiox-repo

luiox 自研库的 xmake **包定义仓**（package definitions only）。库源码不在本仓，
各库来自它自己的 git 仓库；本仓只回答有哪些版本、怎么构建安装。

## 消费方接入

项目级（写进消费项目的 `xmake.lua`，xmake 首次配置时自动克隆本仓）：

```lua
add_repositories("luiox-repo https://github.com/luiox/luiox-repo.git")
add_requires("libca 0.0.17")
```

开发机全局（对本机所有项目生效，`xrepo` 命令行场景适用）：

```sh
xrepo add-repo luiox-repo https://github.com/luiox/luiox-repo.git
```

非公开源码仓认证：xmake 对 git URL 直接调用系统 git，SSH key / Windows 凭据管理
器 / credential helper 自动生效，CI 用 deploy key，与 submodule 时代同源，无额外配置。
若全局 `.gitconfig` 配置了失效代理：公共库可 `GIT_CONFIG_GLOBAL=/dev/null xmake ...`
绕过；**非公开库会连凭据一起丢**，改用注入方式只覆盖代理、保留凭据 helper：

```sh
GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=http.proxy GIT_CONFIG_VALUE_0= \
GIT_CONFIG_KEY_1=https.proxy GIT_CONFIG_VALUE_1= xmake ...
```

## 可复现纪律

- 消费项目建议启用 `set_policy("package.requires_lock", true)`（xmake >= 2.5.7），
  生成 `xmake-requires.lock` 随项目入库，锁定 `add_requires` 的解析结果。
- **既有版本条目只追加、不修改**：改默认 config、换 commit 一律以新版本号追加，
  已发布版本不可变。
- git URL 的 `add_versions("x.y.z", "<40位commit>")` 第二参数是 commit，不是 sha256；
  写 tag 名亦可但 tag 可移动，默认锁 commit。

## 包清单

| 包 | 版本 | 源码 |
|---|---|---|
| [libca](packages/l/libca/xmake.lua) | 0.0.1 – 0.0.17 | [luiox/libca](https://github.com/luiox/libca) |
| [libdex](packages/l/libdex/xmake.lua) | 0.0.1 – 0.0.2 | [luiox/libdex](https://github.com/luiox/libdex) |
| [libjbc](packages/l/libjbc/xmake.lua) | 0.1.0 – 0.4.30 | [luiox/libjbc](https://github.com/luiox/libjbc) |
| [libjblw](packages/l/libjblw/xmake.lua) | 0.0.1 | [luiox/libjblw](https://github.com/luiox/libjblw) |
| [libjclassfile](packages/l/libjclassfile/xmake.lua) | 0.0.1 – 0.0.3 | [luiox/libjclassfile](https://github.com/luiox/libjclassfile) |
| [libgarena](packages/l/libgarena/xmake.lua) | 0.0.1 – 0.0.6 | [luiox/libgarena](https://github.com/luiox/libgarena) |
| [libjhasm](packages/l/libjhasm/xmake.lua) | 0.0.1 – 0.3.4 | [luiox/libjhasm](https://github.com/luiox/libjhasm) |
| [libjdk_finder](packages/l/libjdk_finder/xmake.lua) | 0.0.1 – 0.1.2 | [luiox/libjdk_finder](https://github.com/luiox/libjdk_finder) |
| [libjninfra](packages/l/libjninfra/xmake.lua) | 0.0.1 – 0.0.2 | [luiox/libjninfra](https://github.com/luiox/libjninfra) |
| [libjsim](packages/l/libjsim/xmake.lua) | 0.0.1 – 0.0.2 | [luiox/libjsim](https://github.com/luiox/libjsim) |
| [libjstd](packages/l/libjstd/xmake.lua) | 0.0.1 – 0.0.2 | [luiox/libjstd](https://github.com/luiox/libjstd) |
| [libjstr](packages/l/libjstr/xmake.lua) | 0.0.1 – 0.0.5 | [luiox/libjstr](https://github.com/luiox/libjstr) |
| [libjzip](packages/l/libjzip/xmake.lua) | 0.0.1 – 0.0.6 | [luiox/libjzip](https://github.com/luiox/libjzip) |
| [libjbytecode](packages/l/libjbytecode/xmake.lua) | 0.0.1 – 0.0.3 | [luiox/libjbytecode](https://github.com/luiox/libjbytecode) |
| [libmcp](packages/l/libmcp/xmake.lua) | 0.0.1 – 0.1.1 | [luiox/libmcp](https://github.com/luiox/libmcp) |
| [mjbase](packages/m/mjbase/xmake.lua) | 0.0.1 – 0.0.2 | [luiox/mjbase](https://github.com/luiox/mjbase) |
| [micon](packages/m/micon/xmake.lua) | 0.2.0 | [luiox/micon](https://github.com/luiox/micon) |
| [duilib](packages/d/duilib/xmake.lua) | 0.1.0 | [luiox/DuiLib_DuiEditor](https://github.com/luiox/DuiLib_DuiEditor) |
| [uikit](packages/u/uikit/xmake.lua) | 0.1.0 | [luiox/uikit](https://github.com/luiox/uikit) |

> libca 0.0.7 起包内不再含 em（已拆分至独立仓库）。0.0.2 为嵌入式代快照，勿在桌面消费。
> libmcp 的词条给 libca 声明了公开传递依赖，下界 0.0.7；0.1.1 起按 libca 0.0.17 构建。libmcp 0.0.1 头文件安装布局有缺陷，勿消费。
> libca 按需子库：`add_requires("libca 0.0.17", {configs = {modules = "core,str,json"}})`，
> links 按 MODULE_DEPS 依赖闭包裁剪；`all`（默认）= 除 test 外全部模块；
> test 须显式点名（消费方自带 gtest）；未知名直接报错。
> uikit 整包（默认）依赖 duilib（windows）；linux/macos 消费主题引擎须
> `add_requires("uikit 0.1.0", {configs = {core_only = true}})`。
> libjbytecode 和 libjblw 已退役，词条只留作历史记录，新项目不要再用。

新增包：`packages/<包名首字母>/<包名>/xmake.lua`，参考 libca 现有定义。
