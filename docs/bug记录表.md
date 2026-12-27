# SunFocus S1/S2/S3 Bug 记录表

> 本批 spike 全量 bug / 编译阻塞修复记录。分支：`spike/s1-s2-s3`（本地，未提交）。
> 状态：✅ 已修复 / ⏳ 待真机 / ⚠️ 待裁定
>
> ## 🔴 时效声明（2026-10-28 加注）
>
> 本表共 **19 处「⏳ 待真机」标记**，均为 2026-09～10 中旬的历史批次状态，**不代表当前未闭环**。
>
> 依据：2026-10-17 至 10-27 期间，玄参已在**小米 14 Pro + 荣耀平板**上完成多轮真机验收，覆盖 F143–F157 全部批次（详见 `docs/项目进度跟踪表.md` 状态权威头）。其间反馈的缺陷均已单独登记新条目并闭环。
>
> **判读规则**：旧条目若在后续真机验收中**未再复现**，即视为验证通过；若复现，按新缺陷重新登记，不要在旧行上覆写。
>
> 🔴 **2026-11-11 补注（最新）**：本节新增「**2026-11-11 花园守卫 B13~B13.9 批次**」（F191~F198）—— 守卫线（B1~B13.9）此前在本表 **0 命中**，属**台账缺口**；B1~B12 不虚构历史 F 号，查证落点见该节「B1~B12 缺失说明」表。
> 该节 8 条状态一律为「已修复 · **`2287b9a`**」（2026-11-11 提交），**未上真机**。
>
> 🔴 **2026-11-04 补注**：全表状态已按「代码/资源实体实测」复核一轮，6 条过期标记已更正（见文末「2026-11-04 历史条目状态复核」）。**当前唯一「待排查」条目 = F176**（玄参裁决暂时搁置）。另有 **4 项代码已修、真机复测顺延**（F82补 / F83 / F119 / F120）与 **6 项近三天新修待回归**（F174 / F175 / F177 / F178 / F179 / F181）—— 玄参出差期间**不得**把任何一项读成「已验证」。
> 表内「本批未提交」等措辞同样已过期，提交状态一律以 `git log` 为准。
>
> 🔴 **编号约定（2026-11-11 起，玄参同意）**：本表存在**两套「B」编号撞名** —— 早期 spike 期 bug 号 `B01~B12`（本表首节，**历史不改写**）与花园守卫**批次号** `B1~B13.9`（例「B13.5 券当日不限次」）。
> **此后守卫批次一律写作 `Guard-B13.x`**（新批次从 `Guard-B13.10` 起），避免与 bug 号混读；已有的 `B1~B13.9` 存量文字**不批量重写**（会牵动上百处文档/code 注释，收益低于风险），看到不带 `Guard-` 前缀的 `B13.x` 一律按批次号理解。

---

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B01 | domain/entities | `reward_template.dart`：`Type 'RewardCategory' not found` | 漏 `import 'enums.dart'` | 补 import | ✅ |
| B02 | domain/entities | `redemption_request.dart`：`RequestStatus undefined` | 漏 `import 'enums.dart'` | 补 import | ✅ |
| B03 | 测试 | `flutter test`：`WebSocketException: Invalid WebSocket upgrade request` | 沙箱 `flutter_tester` 无法连接 | 改用 `dart test`（加 dev dep `test ^1.24.0`，import 改 `package:test/test.dart`） | ✅ 已绕开 |
| B04 | S2 逻辑/单测 | 单测预期错：原以为单笔 130/50 直接自动放行 | 误把"候选阈值"当放行边界；且漏整体池余量校验 | 修正 `decide()` 补 `withinPool`；单测改为以 `min(100/40, 池×25%)` 为实际边界（130/50→pending、100/40→verified） | ✅ |
| B05 | S3 | `onOrientationChanged`：`undefined_method` | 本机 `native_device_orientation 2.1.3` 中它是**方法** | 改为 `.onOrientationChanged().listen(...)`（加 `()`） | ✅ |
| B06 | S3 | `portraitUpDown`：`undefined_enum_constant` | 2.1.3 枚举无此值 | 删除该判断分支，仅判 portraitUp/Down | ✅ |
| B07 | S1 | `Path.addEllipse`：`undefined_method` | 本 Flutter 版本 Path 无该方法 | 改用 `addOval(Rect.fromLTWH(...))` | ✅ |
| B08 | S1/S3 | `withOpacity`：deprecation 警告 | 新版 Flutter 弃用 | 改用 `withValues(alpha: 0.x)` | ✅ |
| B09 | core/constants | `prd_params.dart`：`dangling_library_doc_comments` | 文件级注释缺 `library` 指令 | 首行补 `library prd_params;` | ✅ |
| B10 | S2 口径 | C5 低年段池=200：正文"20" vs 公式"40" 冲突 | 正文疑似笔误 | 实现按**公式 40**。2026-09-15 玄参大人已裁定＝40，无需改码 | ✅ 已裁定 |
| B11 | S1/S3 | 真机渲染 / 常亮 / 帧率 无法本地验证 | ~~本机无 JDK~~（误判：JDK=Android Studio 自带 JBR，可正常打包） | `flutter build apk --debug` → `adb install` 推小米 14 Pro 真机验收 | ✅ 已真机 |
| B12 | S3 | **竖屏保护失灵**：物理转竖屏不弹"确定结束吗？"确认框（真机实测，手机未锁方向） | `onOrientationChanged()` 默认 `useSensor:false`，插件走 OrientationListener：读 `getDisplay().getRotation()` + `configuration.orientation`（均为被 `SystemChrome.setPreferredOrientations` 锁死的 **UI 方向**），且监听的 `ACTION_CONFIGURATION_CHANGED` 广播在 UI 锁定后永不触发 → 流只发 1 次初始横屏值即静默 | `.onOrientationChanged(useSensor: true)`：改用 OrientationEventListener（纯物理传感器，与 UI 锁无关），正确上报 PortraitUp/Down；并删除 `flutter create` 残留的 `test/widget_test.dart` 脚手架计数器测试（`MyApp` 不存在，污染 analyze） | 🔧 已修复待复测 |

---

## 真机验收结果（2026-09-15，小米 14 Pro，debug 包）
| 项 | 结果 |
|---|---|
| S1 四档切换/向日葵渲染/气泡 | ✅ 通过（lvl1 常态 / lvl2 气泡"我去把它放好。" / lvl3 光晕 / lvl4 睁眼+气泡 均正常） |
| S3 常亮稳定性 | ✅ 通过（横屏放置连跑 20 分钟未被省电策略杀） |
| S3 计时 | ✅ 灭屏期间仍在后台计时（墙钟差设计使然：打盹语义=睡着也计入专注）；无漂移 |
| S3 结束回退 | ✅ 20 分钟到点自动返回演示页 |
| S3 竖屏保护 | ❌ 失灵 → B12（根因已定位，修复方案待批准） |

## 汇总
- 已修复：B01–B09（9 项，均编译/单测通过）
- 已裁定/已真机：B10、B11
- 待复测：B12（S3 竖屏保护，已改 `useSensor:true`，等真机复测）
- `flutter analyze`：无 error/warning（仅 12 info）；`dart test`：13/13 通过。

---

# M0 骨架阶段（分支 `m0/skeleton`，2026-09-15）

> M0 = T01–T05（工程脚手架 / 导航 / 加密本地库 / PIN 锁 / 首启同意流）。
> 本批**全部为构建与环境阻塞类问题**，且大多由本机网络隔离引发。

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B13 | 依赖安装 | `flutter pub get` 跑 20 分钟无任何输出，最终 SIGTERM(137) | 本机 **pub 归档下载被限速**（pub.dev API 正常返回 200，但 tar.gz 下载 20s 未完成）；缓存中仅缺 `drift` 本体 | curl 拉 `drift-2.34.0.tar.gz`(16.9MB/3m14s) → 解包进 `~/.pub-cache/hosted/pub.dev/drift-2.34.0/` → `flutter pub get --offline` → Changed 132 dependencies | ✅ |
| B14 | 安卓构建 | `:sqlcipher_flutter_libs:compileDebugJavaWithJavac` → `In order to compile Java 9+ source, please set compileSdkVersion to 30 or above` | 插件自身 `android/build.gradle` **硬编码 `compileSdkVersion 28`**（<30），AGP 拒绝编译 | 根 `android/build.gradle.kts` 对全部 Android 模块统一覆盖为 35。**注意：必须用 `afterEvaluate` 且放在 `evaluationDependsOn(":app")` 之前**——放后面报 `Cannot run Project.afterEvaluate(Action) when the project is already evaluated`；改用 `plugins.withId("com.android.library")` 则因扩展尚未创建而静默失效 | ✅ |
| B15 | 安卓构建 | `Target dart_build failed: Building native assets failed`；hook 尝试下载 `libsqlite3.arm.android.so` 失败：`Proxy failed to establish tunnel (502)` | `sqlite3` 3.x 的原生资产 hook **默认从 GitHub Releases 下载预编译库**，而本机代理封 github.com | `pubspec.yaml` 增加 `hooks.user_defines.sqlite3: { source: system, name_android: sqlcipher }`：不下载不编译，Android 直接加载 `sqlcipher_flutter_libs` 经 Maven 提供的 `libsqlcipher.so`。**副产品：`dart test` 也一并恢复**（macOS 走系统 libsqlite3） | ✅ |
| B16 | 安卓构建 | `Namespace 'eu.simonbinder.sqlite3_flutter_libs' is used in multiple modules and/or libraries: :sqlcipher_flutter_libs, :sqlite3_flutter_libs` → Manifest merger failed | `sqlcipher_flutter_libs` 的 build.gradle **复制粘贴了 `sqlite3_flutter_libs` 的 namespace**，两者同时引入即冲突 | 移除 `sqlite3_flutter_libs` 依赖（本工程走 SQLCipher，普通版冗余） | ✅ |
| B17 | 安卓构建 | `GeneratedPluginRegistrant.java:39: 找不到符号 类 PackageInfoPlugin` | 多次失败构建（编译中途改 compileSdk/hook 配置）留下的**脏产物**，插件类未进入classpath | `flutter clean` + 重新 `pub get --offline` + 重建 | ✅ |

## M0 构建结果
- `flutter analyze`：**无 error / 无 warning**（12 info）。
- `dart test`：**13/13 通过**（S2 用例未受影响）。
- `flutter build apk --debug`：**成功**，产物 167MB。
- APK 内含 `lib/arm64-v8a/libsqlcipher.so`（3.6MB）→ 加密库确实打包进包。
- 小米 14 Pro 安装 **Success**，启动后**进程存活、无 FATAL 异常**。

## M0 已知取舍（非缺陷，需知悉）
1. **实体用 plain class 而非 freezed**：规避 codegen 风险，M1 可切 freezed（架构 §1.1 目标）。
2. **7 个 Repository 中 5 个为 stub**（Focus/Task/Plant/Reward/Tracking 返回空值），真实实现随 M1/M2 落地。
3. **加密库尚未被任何 UI 路径触发**：当前页面只用到 shared_preferences（同意流）与 secure_storage（PIN），
   Drift/SQLCipher 目前仅完成装配与打包，端到端读写待在 M1 首个数据页接入时验证。

---

# M0 真机验收 · 第 1 轮（2026-09-15 晚，小米 14 Pro）

> 玄参大人真机实测反馈（附截图）：整体测试正常，发现 2 处缺陷。

| 项 | 结果 |
|---|---|
| 首启同意流 → 同意 → 孩子端首页 | ✅ 通过 |
| PIN 首次设置 → 进入家长端 | ✅ 通过（首进为「设置并进入」，非校验） |
| 家长端返回孩子端 / 二次进入校验 PIN | ❌ 无返回入口，退不回 → **B19** |
| 打盹屏（S3）进入 | ✅ 可正常进入 |
| 打盹屏进入瞬间行为 | ❌ 竖握手机点入即弹「确定结束吗？再坐一会」卡片 → **B18** |

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B18 | M0/S3 | 竖握手机点进打盹屏，**首帧即弹**「确定结束吗？再坐一会」卡片，不符合「竖屏=中途退出意图」的语义 | B12 改用 `useSensor: true`（物理传感器）后，`OrientationEventListener` 在**订阅瞬间会立刻回调一次当前物理方向**；孩子竖握进入时首帧即 `portraitUp`，而原判定仅有 `isPortrait && !_paused` 一道门控，无任何「进入时机」保护 → 必然误弹 | ① 加「宽限期」3 秒（新常量 `kOrientationGraceSeconds`）抑制订阅首帧与进入瞬间抖动；② 加「武装(arm)」条件：**必须先观察到一次横屏**（`landscapeLeft/Right`）才把竖屏视为退出意图。口径经玄参大人裁定：**采用「见过横屏才触发」，不加长竖屏兜底** | ✅ 已修复待复测 |
| B19 | M0/家长端 | PIN 登录后进入家长端，**无返回按钮、系统返回键也退不回**，导致「退回再进应要求校验 PIN」这条路径无法验证 | `parent_login_page.dart` 登录成功用 `context.go('/parent/home')`。go_router 的 `go` 是**替换路由栈**而非入栈：`/parent` 被替换掉、`/` 也不在栈中 → 家长端首页成为栈底 → AppBar 不渲染返回箭头，系统返回键在此直接退出 App | ① 家长端首页 AppBar 增加显式 `leading` 返回箭头 → `context.go('/')`（回孩子端并清栈，避免回退看到 PIN 页）；② 外层包 `PopScope(canPop: false)` 拦截 Android 返回键 → 同样 `go('/')`，与箭头行为一致 | ✅ 已修复待复测 |

## M0 修复后校验（本轮）
- `flutter analyze`：**无 error / 无 warning**（12 info，回到基线）。
- `dart test`：**13/13 通过**。
- `flutter build apk --debug`：**成功**，已 `adb install -r` 推小米 14 Pro。

---

# M0 真机验收 · 第 2 轮（2026-09-15 深夜，小米 14 Pro）

> 复测反馈：打盹屏竖屏确认框已正常弹出（**B18 修复生效**）；但点「结束」后**黑屏，回不到首页**。

| 项 | 结果 |
|---|---|
| B18 打盹屏不再误弹（竖握进入） | ✅ 通过 |
| 竖屏 → 弹「确定结束吗？」 | ✅ 通过 |
| 选「结束」→ 回首页 | ❌ **黑屏** → **B20** |
| B19 家长端返回 + PIN 二次校验 | ✅ 通过 |

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B20 | M0/导航 | 打盹屏选「结束」后**黑屏**，停在空白页而非回孩子端首页 | 与 **B19 同源**：打盹屏经 `context.go('/focus')` 进入，`go` 是替换路由栈 → `/` 不在栈中，`_finish()` 里的 `Navigator.of(context).pop()` 把**最后一个页面**弹掉 → 黑屏 | ① `_finish()` 改用 `context.go('/')` 回孩子端首页（M1 在此接结算动画）；② 打盹屏外层包 `PopScope(canPop:false)`：栈底按 Android 返回键会直接退出 App，按架构 §1.3「手动退出」与物理竖屏**同路处理** → 抽出 `_requestExit()`（暂停+确认框）供两者共用 | ✅ 已修复待复测 |
| B21 | M0/导航 | S1 预览页 `go('/s1-demo')` 进入同样是栈底，AppBar 无返回入口（**B19 同类，本轮一并预防**） | 同 B19 | AppBar 加显式 `leading` 返回箭头 → `context.go('/')` | ✅ 已修复待复测 |

---

# M0 真机验收 · 第 3 轮（收尾）

> 复测反馈：**全部测试通过**（玄参大人确认），M0 验收关闭。

| 项 | 结果 |
|---|---|
| 打盹屏「结束」→ 回孩子端首页（B20） | ✅ 通过 |
| 打盹屏「再坐一会」→ 续时 | ✅ 通过 |
| 家长端返回箭头 / 系统返回键 / PIN 二次校验（B19） | ✅ 通过 |
| 打盹屏竖握进入不误弹、竖屏才弹确认（B18） | ✅ 通过 |
| S1 预览页返回（B21） | ✅ 通过 |

**状态收口**：B18 / B19 / B20 / B21 全部置为 **✅ 已修复并真机复测通过**。

---

## M0 阶段汇总

- **构建与环境阻塞**：B13–B17（5 项，全部✅）
- **真机验收缺陷**：B18–B21（4 项，全部✅，经两轮真机暴露 → 修复 → 复测通过）
- **总计**：9 项全部关闭，无遗留缺陷
- 收尾校验：`flutter analyze` **无 error / 无 warning**（12 info）；`dart test` **13/13 通过**；`flutter build apk --debug` 成功；小米 14 Pro 全路径验收通过
- 复用沉淀：技能 `flutter-gorouter-orientation-pitfalls`、`flutter-android-apk-build`、`flutter-offline-pub-cache`；经验表 E2 已纠正（本机**可以**打 APK）

---

# M1 批次一（专注闭环 T06–T10）· 缺陷记录

> 本批首次启用「工程师实现 → QA 独立验证」两段流程，下述 3 条**全部由 QA 在编码期发现并定级**，均未流入真机验收。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B22 | M1/专注引擎 | **离席时段被吞入专注时长**（P1）：真机灭屏（OS 挂起 ticker）期间即便一次 tick 都没有，亮屏后首帧仍把整段离席当 running 计入 | `onAbsent()` / `onPresent()` 未推进 `_lastTick`（而 `resume()` 有）→ 两者不对称；后续 `now - _lastTick` 把离席窗口整段按 running 结算。三重后果：① `actualFocusMin` 注水，可误越 5 分钟门槛；② 结算按注水时长发阳光 → **给离席时间发阳光**（违背用户拍板的灭屏口径）；③ 离席满 300s 的**打断被整段跳过** | 抽出**共享推进内核 `_advance(now)`**：tick 与两个事件入口共用同一套"按当前状态切分时段归属"逻辑（`onPresent` 入口先 `_advance`，把整段离席窗口按 absent 归属并触发唤醒/打断，打断则早退）。**未采用**"仅在事件入口补 `_lastTick`"的朴素方案——那会让打断整段丢失 | ✅ 已修复（QA Round 2 复验通过） |
| B23 | M1/阳光记账 | **产出双源**（P2）：引擎 `rawSunlight` 走精确斜坡积分，结算层却用 `actualFocusMin` 重算 S | `SunlightService.computeRawS` 收 `focusMin` 反推，忽略 10s 回满斜坡 → **每次离席恢复系统性多算 5/60 阳光**，引擎的精确积分被白做 | `computeRawS` 参数改为 `focusSunlight`；`settle()` 改为传 `outcome.rawSunlight`（对外签名不变，调用点无需改） | ✅ 已修复（QA 用例 N1） |
| B24 | M1/口径单点 | 本批新代码 2 处裸字面量，且顺带发现既有常量"定义了却没用" | ① `presence_detector.dart:54` 默认 `Duration(seconds: 3)` 与 `kOrientationGraceSeconds` 孪生；② `focus_engine.dart:308,317` 用 `/60.0` 编码速率；③ **既有**：`math_ext.dart` 分段软顶用 60/90/110/0.5/0.2/79 裸值，而同名常量 `kSoftCapSeg1/Seg2/Seg3`、`kSoftCapDailyMax` 早已存在未被引用；`datetime_ext.dart:29` 的 21 同理 | ①③ 全部改为引用常量（**数值不变**，S=162→79、91.8→75.4、47.6→47.6 三锚点保持）；`autoApproveMonthlyCap` 默认参数改 `double?` 可空 + 内部回落常量；新增 `kSoftCapSeg2Rate` / `kSoftCapSeg3Rate` 到 `prd_params.dart` | ✅ 已修复（QA 复核无数值漂移） |

**证据锚点**

| 缺陷 | 修复前 | 修复后 |
|---|---|---|
| B22 | 在场 10s + 离席 60s（0 tick）+ 恢复 → `actualFocusMin = 71/60` | **11/60** |
| B22 | 离席 300s（0 tick）→ 未打断 | 恢复调用内即 `isFinished / interrupted` |
| B23 | `settle` 用 actualFocusMin 反推 S（多算 5/60） | 账本 `gross` == 引擎 `rawSunlight`；且 `rawS < actualFocusMin × rate` |

**QA 独立验证的其它产出**

- **45 条**新用例（edge 29 + P1 缺陷证据 2 + `_advance` 内核 9 + 结算端到端 5）；其中 2 条曾作为"故意保留的红测"作为缺陷证据，修复后转绿。
- **口径巡检**：本批裸字面量清零；`0.5` / `0.2` / `0.90` 全仓仅剩常量定义处与注释。
- **接线审查**（本机跑不了 UI，以代码审查替代）：`focus_page` 真接引擎与检测器（非"只建不用"）；**B18 / B20 两处旧修复未回退**；路由参数与页面构造参数一致；`focusRepositoryProvider` 已由桩换真实实现。

---

# M1 批次一 · 汇总

- **编码期缺陷**：B22–B24（3 项，全部 ✅ 已修复）
- **真机验收缺陷**：⏳ 待玄参大人执行（验收路径见 `docs/产品开发文档_M1.md` §5 的 11 步）
- **收尾校验**：`flutter analyze` **0 error / 0 warning**（11 info）；`dart test` **67/67 通过**；`flutter build apk --debug` 成功；`adb install -r` 成功；启动进程存活、无 FATAL
- **明确未验证**（不含糊通过）：UI 实际渲染 / 动画帧率 / 常亮是否被国内 ROM 杀 / ticker 是否真被 OS 挂起（此四条须真机）
- **M0 遗留台账**（本批未动，待 M2 清）：见 `docs/软件设计文档_M1.md` §11

---

# M1 批次二（T06–T10 真机验收修复）· 分支 `m1/focus-loop`

> 玄参大人真机实测 M1 批次一 APK，分两轮反馈：首轮 **7 条** → B25–B29 + F01（新功能）；
> 次轮 **3 通过 / 3 失败** → 失败项 B30/B31/B32，第三轮复测全部通过。

## 首轮（7 条反馈）

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B25 | M1/结算 | 横屏1min+竖屏退出后结算「本次专注 1 秒」 | `settle_page.dart` 旧 `_fmtMinutes` 把 `actualFocusMin`（单位=分钟）当**秒**拆 → 1.0 分钟显示"1 秒"。引擎其实正常累计了 60s | 新增顶层纯函数 `formatFocusMinutes(minutes)`：先 `×60` 转总秒再拆「分+秒」；调用点换用，删旧私有方法。**结论：纯显示 bug，引擎无需重构** | ✅ 已修复（次轮复测：6分56秒 显示正确） |
| B26 | M1/在场检测 | 竖屏检测太灵敏，稍晃即弹「再坐一会」 | 原判定 `isPortrait && !_paused` 无「持续时长」门槛 | `presence_detector.dart` 新增 `_portraitSince` + 常量 `kPortraitExitDebounceSeconds=1.5`：竖屏需**连续保持 ≥1.5s** 才触发；横屏清计时、非横非竖忽略 | ✅ 已修复（次轮复测：轻晃不误弹） |
| B27 | M1/亮屏补判 | 灭屏30–60s 亮屏未见欢迎光晕；灭屏2min+ 无唤醒文案 | 灭屏=离席语义（OS 挂起 ticker，无法实时提醒，合理取舍）；亮屏补判偏弱 | `focus_page.dart` lvl3 欢迎时长 2s→3s + 新增「欢迎回来」文字；`sunflower_canvas.dart` 光晕 alpha 0.35→0.5、半径 135→145 | ✅ 已修复（次轮复测：灭屏30s亮屏有「欢迎回来」约3s） |
| B28 | M1/结算 | 结算「从下往上增长进度条」语义不清 | 罐动画语义未对齐「光回罐」叙事 | 仅 `net>0` 显示「光回罐」上涨动画 + "向日葵把光收进罐子里 ☀️" 小字；`net==0/null` 只留「这次太短啦」文案、不显示上涨罐 | ✅ 已修复（次轮复测：手动返回结算+7阳光+阳光特效） |
| B29 | M1/入口 | 入口开音效/BGM 开关但无声 | 音频功能属 M2（T18），本批未接 | 开关 `onChanged:null` 禁用 + 副标题「音频功能即将上线（M2）」，不接 just_audio | ✅ 诚实化（不实现） |
| F01 | M1/新功能 | 入口新增「屏蔽通知（勿扰）」开关（默认开） | 专注期需屏蔽微信等打扰 | 新增 `dnd_controller.dart`(`MethodChannel('sunfocus/dnd')`，`Platform.isAndroid` 守卫) + `MainActivity.kt`(`isDndPolicyGranted/openDndSettings/setDnd` NONE/ALL, try/catch) + `AndroidManifest.xml`(`ACCESS_NOTIFICATION_POLICY`)；入口开关 → `/focus?dnd=1`；进专注启用、结束/dispose 恢复 | ✅ 已实现（B30 初版失效，见下） |

## 次轮（3 失败 → B30/B31/B32，第三轮复测全部通过）

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B30 | M1/DND | 开启勿扰仍收微信弹窗+声音（语音也一样） | 进专注时若未授权，`requestAccess()` 跳设置后即 `setEnabled(true)` 抛 `SecurityException` 被 Kotlin 静默吞 → DND 从未真开；用户从设置返回也**不重查授权** | 三处联动：①`focus_page.dart` 加 `WidgetsBindingObserver`，`resumed` 重查 `isGranted()` 自动 `setEnabled(true)`、未授权显顶部常驻条幅+「去开启」；②`MainActivity.kt` `setDnd` 执行后读 `currentInterruptionFilter` 返回 Dart 自证（`-1`=未生效）+ `Log.d`；③`dnd_controller.dart` `setEnabled` 返回 `int` 并 `debugPrint`，try/catch 不再抛异常只回 -1 | ✅ 第三轮复测通过（微信消息/语音均被屏蔽） |
| B31 | M1/在场检测 | 横→竖静止放 >5s 不弹结束卡片（测3次失败） | 真机证实 `native_device_orientation` **手机静止后不再回调** orientation 事件 → 旧 `_portraitSince` 时长判定依赖连续事件，永远达不成 | `presence_detector.dart` 改 **Timer 到期判定**：arm 后首见竖屏起 `Timer(1.5s)`，到点必触发 `onPortraitIntent`；重复竖屏不重置；landscape/非横非竖取消 timer；加 `_portraitFired` 防一次持有重复弹；`stop()` 取消防泄漏 | ✅ 第三轮复测通过（静止竖放>1.5s 弹框） |
| B32 | M1/结算 | <5 分钟结算向日葵消失（截图中央全黑） | `net==0` 分支把含 `SunflowerCanvas` 的整块换成 `SizedBox.shrink()`，花罐一起藏 | `settle_page.dart` 中央**始终**渲染 `SunflowerCanvas`；`net>0`→celebrating:true+光点+罐涨+小字；`net==0/null`→celebrating:false 静态呼吸花（罐/光点不显示，仅保留「这次太短啦」文案） | ✅ 第三轮复测通过（结算有向日葵） |

## M1 批次二 · 汇总与校验

- **首轮**：B25–B29（5 缺陷）+ F01（1 新功能）全部 ✅
- **次轮**：B30/B31/B32（P1/P1/P2）第三轮复测全部 ✅
- **收尾校验**（次轮修复后）：`flutter analyze` **0 error / 0 warning**（11 info 为 M0 既有 lint）；`flutter test` **73/73 全绿**；`flutter build apk --debug` 成功；`adb install -r` 推小米 14 Pro 第三轮验收全通过
- **5 项口径已裁定**（均保持现状，详见口径裁定表 v1 · C9）：送光基准 / 离席不冻结 / 时长档位 15·20·25·30·45 / 无触摸关闭 / 唤醒恢复瞬间补判。仅文档钉死，M1 无代码改动。
- **仍后置**：T11 防沉迷骨架（分两批）、M2 音频（点3）

---

# M2 真机验收·第 1 轮（2026-09-21，小米 14 Pro，分支 `m2/economy`）

> 玄参大人真机实测 M2 APK，分两批反馈：首批 **5 条**（B33–B37）+ 导航同步（B38）；
> 次批 **1 条新功能**（F02）。本轮同时锁定两项口径决策：① **定价取消分龄系数 K**；
> ② **孩子端金色阳光 = 余额 −（待核销+排队中）**。均详见口径裁定表 v1 变更记录与 C10。

## 首批（5 条缺陷 + 导航同步）

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B33 | M2/家长端奖励页 | 家长端「奖励」Tab 键盘弹出后 `BOTTOM OVERFLOWED 47px` | `parent_reward_page` 根布局用 `Column`+`Expanded`，键盘弹出后可用高度被压缩、子内容溢出 | 根 `Column`→`ListView`；内层模板列表 `shrinkWrap:true` + `NeverScrollableScrollPhysics()` | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| B34 | M2/家长端 | 「每周阳光池预算」设定卡 与「周阳光池」展示卡 分立两张 | 设计把"预算设定"与"池展示"拆成两张独立卡 | 删独立预算卡，重写 `pool_indicator.dart` → `WeeklyPoolCard` 合并卡（预算输入+保存按钮+进度条+「已用 X / 池 Y」+「当前档免确认上限 N」）；`parent_reward_page` 改为 `const WeeklyPoolCard()` | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| B35 | M2/周阳光池 | 预算设 600 保存成功，但展示卡仍显示 400 不刷新 | ①`WeeklyPoolService.pool()` 对已存在行直接返回旧快照 budget；②`FutureBuilder` 的 `initState` future 永不重载 | ①新增 `updateBudget(now, budget)`：仅替换当周池 budget，保留 `used/autoReleased/resetAt`；不存在则新建；②保存后 `setState(() => _future = _load())` + 自增 `economyRevisionProvider` | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| B36 | M2/定价 | 家长设价 20，孩子端显示/扣 30 | 消耗侧价 = `baseCost × 分龄系数 K`（高年级 K=1.5）→ 20×1.5=30 | **2026-09-21 玄参大人拍板取消分龄系数 K**：`_priceFor` 与 `store_page` 均直接用 `baseCost`；删 `math_ext.applyAgeTierK`；`k`/`ageTierK()` 保留但生产定价链路不得调用（见 C10） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| B37 | M2/展示口径 | 孩子端兑换后右上角金色阳光不变（应 = 余额 − 兑换值，如 600−50=550） | `store_page` 读账本余额，pending/queued 按 §7.4 不变式**不扣账本** → 仅展示口径未做减法 | 金色改为 `balance - pendingTotal`（pending+queued 均计入，≥0 截断）；并补「待核销 N」灰色小字 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| B38 | M2/导航 | 孩子端经 `go` 进入的栈底页无系统返回键 | 同 M0 B19/B20：`go` 替换路由栈 → 栈底页 `PopScope` 未拦截 Android 返回键 | 孩子端相关栈底页补 `PopScope(canPop:false)` + 显式返回入口 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

## 次批（F02 新功能）

| ID | 模块 | 现象 / 需求 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F02 | M2/新功能 | 多次兑换的奖励卡片显示「本周可兑换次数」：N=3→「可兑换次数为3」、N=1→「仅兑换一次」；且按钮应**真正按次数放行**（而非兑1次就灰） | 原冷却用全局阈值 `kCooldownWeeklyDefault=1`，**不认每个模板的 `frequencyLimitPerWeek`** → 设"每周3次"实际只能兑1次就灰 | ①`RedemptionOrchestrationService._onCooldown` 改用 `t.frequencyLimitPerWeek`（≤0 视为不限次数，永不冷却）；②`store_page` 冷却循环按各模板 `frequencyLimitPerWeek` 放行；③`reward_card` 新增 `weeklyLimit` 字段 + 卡片文案（N≥2「可兑换次数为 N」/ N==1「仅兑换一次」/ N≤0「不限次数」） | ✅ 已实现（待真机） |

## M2 第 1 轮 · 汇总与校验

- **首批**：B33–B37（5 缺陷）+ B38（导航同步）全部 ✅
- **次批**：F02（1 新功能）✅
- **收尾校验**：`flutter analyze` **0 error / 0 warning**（31 info 为既有 lint）；`flutter test` **163/163 全绿**；`flutter build apk --debug` 成功；`adb install -r` 推小米 14 Pro（验收路径由玄参大人真机执行）
- **两项口径决策（已落地代码）**：
  1. 定价不再叠加分龄系数 K（显示价 = 扣费价 = 家长设定价 `baseCost`）；
  2. 金色阳光 = 账本余额 −（待核销 + 排队中），pending/queued 不真扣账本/池（守 §7.4 不变式）。
- **明确未验证**（不含糊通过）：UI 实际渲染 / 卡片次数文案真机观感 / 键盘溢出复测 / 周池预算刷新复测（此四条须真机，由玄参大人执行）

---

# M2 真机验收·第 2 轮（2026-09-21，小米 14 Pro，分支 `m2/economy`）

> 玄参大人真机复测第 1 轮 APK 后新增两条反馈：孩子端卡片次数未随消耗递减；家长端模板卡不显示可兑换次数。

| ID | 模块 | 现象 / 需求 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F03 | M2/孩子端商店 | 设「吃冰棍」限领 3 次，兑换 1 次并核销后，卡片仍显示「可兑换次数为 3」（应递减为 2） | 卡片用**静态** `frequencyLimitPerWeek` 展示，未扣本周已领次数 | `reward_card` 新增 `weeklyUsed` 字段；展示文案改用共享函数 `weeklyRedeemLabel(limit, used)`（`lib/domain/entities/reward_template.dart`）：按「剩余 = limit − cooldownCount」渲染（N≥2「可兑换次数为 N」/ N==1「仅可兑换 1 次」/ N≤0 隐藏）；`store_page` 把 `cooldownCount` 作为 `weeklyUsed` 传入 | ✅ 已实现（待真机） |
| F04 | M2/家长端奖励页 | 家长端模板卡片不显示可兑换次数，时间长忘了设了几条 | 家长 `ListTile` 副标题只显示分类，未含 `frequencyLimitPerWeek` | `parent_reward_page` 模板 `ListTile` 副标题追加 `weeklyRedeemLabel(limit, 0)`（用配置值，即 used=0），与 child 端共用同一函数，口径一致 | ✅ 已实现（待真机） |

## M2 第 2 轮 · 校验

- **新增单测**：`test/domain/reward_template_test.dart`（纯函数 `weeklyRedeemLabel` 9 断言，覆盖不限/限1/限≥2/领完隐藏/边界）。
- **收尾校验**：`flutter analyze` **0 error / 0 warning**（31 info）；`flutter test` **168/168 全绿**（163 基线 + 5 新）；`flutter build apk --debug` 成功；`adb install -r` 推小米 14 Pro（待真机复测）。
- **已提交**：commit `645c89b` 已推 `origin/m2/economy`（不合 main）。

---

# M2 真机验收·第 3 轮（2026-09-21，小米 14 Pro，分支 `m2/economy`）

> 玄参大人真机复测第 2 轮 APK：孩子端卡片仍显示「可兑换次数为 3」（核销 1 次后未变 2）；家长端已能显示限领值，但核销后也未递减。
> **根因**：第 2 轮只接好了「展示口径」，却漏了最底层——**冷却计数从未被写入**。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F03（根因） | M2/冷却计数 | 兑换落单后 `cooldownCount` 恒为 0，导致卡片剩余次数永远 = 限领值、且 `_onCooldown` 闸门失效 | `RewardLocalRepository.createRequest` 只 `insert` 兑换申请，**从不调用** `CooldownCounterDao.bump()`（全仓无任何调用点）；而测试 mock 的 `createRequest` 会自行 +1，掩盖了生产缺失 | `RewardLocalRepository.createRequest` 落单后调用 `cooldownCounterDao.bump(templateId, CooldownPeriod.weekly)`（与 `redemption_orchestration_test` 的 Fake 行为对齐）；`createRequest` 仅被 `submit()` 调用，无其它路径污染 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F04（动态） | M2/家长端奖励页 | 家长端核销 1 次后，模板卡应显示「可兑换次数为 2」而非静态 3 | 第 2 轮家长端用 `weeklyRedeemLabel(limit, 0)`（静态）；未取本周已领次数，也未随核销刷新 | `parent_reward_page._load` 逐模板取 `cooldownCount(weekly)` 存 `_weeklyUsed`；展示改 `weeklyRedeemLabel(limit, _weeklyUsed[t.id] ?? 0)`；`initState` 监听 `economyRevisionProvider` → 孩子兑换 / 家长核销后自动重算 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

## M2 第 3 轮 · 校验

- **新增回归测试**：`test/m2/reward_dao_test.dart`「落单即 bump 本周冷却计数」组（真实内存 Drift 库，验证同模板落单 N 次→cooldownCount=N、不同模板独立）。锁死本根因，避免再次回潮。
- **收尾校验**：`flutter analyze` **0 error / 0 warning**（32 info）；`flutter test` 全绿（168 + 2 新 = 170，含新回归测试）；`flutter build apk --debug` 成功；`adb install -r` 推小米 14 Pro（待真机复测）。
- **已提交**：commit `645c89b` 已推 `origin/m2/economy`（不合 main）。

---

# M2 真机验收·第 4 轮（2026-09-21，小米 14 Pro，分支 `m2/economy`）

> 玄参大人真机复测第 3 轮 APK，三点反馈：①家长端奖励页面报错（崩溃）；②家长端确认核销 → 孩子端核减为 1（逻辑正确，无需改）；③家长端点「拒绝」后孩子端阳光虽返回，但可兑换次数仍减了 1（错误）。

| ID | 模块 | 现象 / 需求 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F05 | M2/家长端奖励页 | 家长端奖励页面打开即报错（崩溃，附截图） | 第 3 轮在 `parent_reward_page` 的 `initState` 中调用 `ref.listen(...)`，违反 riverpod 2.6.1 铁律（`ref.listen` 仅允许在 `build()` 内调用，否则运行时断言崩溃） | 改用 `ref.listenManual(economyRevisionProvider, (_, __) { if (mounted) _load(); })`（返回 `ProviderSubscription`，专用于 `State.initState` 场景） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| — | M2/核销同步 | 家长端确认核销 → 孩子端商城核减为 1（吃冰棍限领 3、核销 1） | 无（第 3 轮已修，本次真机确认正确） | 不改 | ✅ 已确认正确 |
| F06 | M2/拒绝回流 | 家长端点「拒绝」后，孩子端阳光原路返回（正确），但可兑换次数仍减了 1（错误） | 落单时 `createRequest` 已 `bump` 本周冷却计数（D4）；但 `reject()` 只把状态置 `rejected`，**未回退该计数** → 剩余次数被无端占掉一次，孩子后续可兑换次数凭空少 1 | `RewardRepository` 新增 `decrementCooldown(templateId, window)`；`CooldownCounterDao.decrement` 用 `UPDATE ... SET used_count = MAX(0, used_count-1)`（下限 0）；`RewardLocalRepository` 实现；`RedemptionOrchestrationService.reject()` 在定位请求后调用 `decrementCooldown(req.templateId, CooldownPeriod.weekly)`，使「被拒不占次数」 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

## M2 第 4 轮 · 校验

- **新增回归测试**：`test/m2/redemption_orchestration_test.dart` reject 组新增 `(g4) 拒绝回流 → 本周冷却计数回退 1`（限领 3 落单 2 次→cooldown=2，拒绝 1→cooldown 回退为 1 且待处理列表仅剩 1 笔）。锁死 F06 不变式。
- **测试 Fake 同步**：`redemption_orchestration_test` Fake 与 `store_page_test` 两个 Fake 均补齐 `decrementCooldown` 实现（map 计数 `clamp(0,...)`），否则编译不过。
- **收尾校验**：`flutter analyze` **0 error / 0 warning**（33 info，均为既有 lint hint）；`flutter test` **171/171 全绿**（170 基线 + 1 新 g4）；`flutter build apk --debug` 成功；`adb install -r` 推小米 14 Pro（`f05bbc46`）成功（待真机复测）。
- **已提交**：commit `645c89b` 已推 `origin/m2/economy`（不合 main）。

---

# M3 孩子端 / 家长端导航改版（2026-09-22，小米 14 Pro，分支 `m2/economy`）

> 玄参大人真机反馈原文：
> 「关于家长页面的 tab 栏，我得说它在顶部，并不是在底部。确实变成了 5 个。任务栏挪在了外面，正确」
> 「家长页改为了 tab 栏了，孩子页是不是也得改为 tab 栏了，而且首页的四档反馈预览也该删除了」
> 「孩子端的导航应该是**今日、任务、花园、商店、我的**」
>
> 本轮为**需求类**（非缺陷）。孩子端 tab 栏不是新增需求、是**补做**：`docs/架构设计_SunFocus_MVP.md:305` 原设计即 `home_page.dart # 今日状态卡+底部导航`。

| ID | 模块 | 现象 / 需求 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F07 | M3/家长端导航 | 家长端 5 个 tab 在 **AppBar 顶部** `TabBar`，玄参预期在**屏幕底部** | 原实现用 `AppBar.bottom: TabBar` + `TabBarView` | 改屏幕底部 `NavigationBar`（5 tab：**今日 / 奖励 / 成长 / 夸夸台 / 设置**）+ `IndexedStack`（切 tab 保活，替代 `TabBarView`）。死守 B19/B20 三项不得回退：`PopScope(canPop:false)` 拦返回键 + AppBar 返回箭头 + `parentThemeFor` 深色皮肤 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F08 | M3/孩子端导航 | 孩子端仍是 M0 占位首页（竖排按钮：开始专注 / 家长天地 / 阳光商店 / 我的花园 / DEBUG 加阳光），商店与花园靠 `push` 进入，**无 tab 栏** | 孩子端底部导航在设计里有、工程里没做 | 新建 `child_shell_page.dart`（底部 `NavigationBar` + `IndexedStack`，5 tab：**今日 / 成长 / 花园 / 商店 / 我的**，AppBar 标题随 tab 变、actions 保留「家长天地」）+ `child_today_page.dart` / `child_task_page.dart` / `child_profile_page.dart`；`garden_page` 与 `store_page` 加 `embedded` 复用（商店余额从 `AppBar.actions` 抽为内联 `_BalanceChip`，避免「看不到余额」复现）；`app_router.dart` 的 `/` 改指 `ChildShellPage`；旧 `child_home_page.dart`（含首页「四档反馈预览 / S1」入口）**整文件删除**，`/s1-demo` 路由与 `S1DemoPage` 保留；B4/B5 通知逻辑（`_checkVerifiedNotices` / `_checkRejectedNotices` / `_checkAllNotices` + `economyRevisionProvider` 监听）整段迁入壳页 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F09 | M3/术语统一 | 「任务」听起来像要干活（玄参） | 用户可见文案与产品术语不一致 | 用户可见「任务」→「成长」，两端一致：底部 tab、家长端配置页（成长配置 / 新增·编辑成长项 / 成长项名称）、孩子端进度（今日成长 x/y）、分区（每日成长 / 每周成长，`weeklyCount==0` 时整段不渲染）、打卡按钮（我做到了 / 已做到）、空态（今天没有成长项，去玩吧 🌻）、成功提示（太棒了！+X 阳光）、领域层异常文案。**刻意不改**：`Task` 实体 / `TaskCheckInService` / `checkIn()` / 文件名 / 路由 `/parent/tasks`（大范围重命名风险高收益低，已在领域层文件头加「术语约定」注释说明）；**刻意不改**：账本字段 `refType='task_checkin'`（是**数据标识不是文案**，改了会对不上历史账本） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

## M3 导航改版轮 · 校验

- **新增回归测试**：`test/nav/nav_structure_test.dart` **6 条 widget 测试**（断言两端底部导航项数与文案顺序、初始选中项、`IndexedStack` 存在、`TabBar` 不存在、「四档反馈预览」文字不出现、家长端 `PopScope.canPop==false` + 返回箭头 + `parentThemeFor` 主题；并用注入数据证明「家长核销 / 拒绝」弹窗真的弹出）。
- **收尾校验（本阶段）**：`flutter analyze` **0 error / 0 warning**（55 条 info 级既有 lint）；`flutter test --no-pub` **207 passed 全绿**（M2 第 4 轮 171 之后、M3 导航改版阶段的数字）。
- **口径裁定（本轮新增，玄参拍板）**：完美日只统计 `isDaily`（`repeatRule` 为 null/'daily'）的成长项。「每周」项仍每天列出、仍可打卡，但**不计入完美日**——`repeatRule` 只有 null/'daily'/'weekly' 三值且**无星期信息**（实体注释自写「（占位）」），玄参裁定不改数据模型，避免一个没做的周任务把完美日永远卡死。`TodayTaskBoard.total/doneCount/allDone` 语义 = **「今日必做成长项的进度」，不是列表可见行数**（已写入类注释）；新增 `weeklyCount` 供 UI 分区。
- **已提交**：随 commit **`34e1541`**（`m2/economy`）；同日 `--no-ff` 合回 `main` → 合并提交 **`421df23`**。装包设备小米 14 Pro **`f05bbc46`**。

---

# M3 真机验收·4 类孩子端反馈修复轮（2026-09-22，小米 14 Pro，分支 `m2/economy`）

> 玄参大人真机实测导航改版 APK 后的 4 类反馈（完美日加成去留 / 两端口径不一致 / 联动项奖励家长还能改 / 植物培养没有过程感），经 AskUserQuestion 由玄参逐条拍板。

| ID | 模块 | 现象 / 需求 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F10 | M3/奖励口径 | 完美日 ×1.5 让同一个成长项的奖励是**不确定值**，家长算不清 | 原设计把「完美日系数」叠加在成长项奖励上 | **玄参拍板移除**：完美日仅留徽章语义，不再叠加系数；`task_checkin_service._rewardFor` 移除系数并删 `app_constants` 残留导入 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F11 | M3/两端口径 | 「阅读 20 分钟」在**孩子端预览显示 12**、结算页 / 家长卡显示的是别的数字 | `_rewardFor` 在**孩子端预览取基础值**、**结算页与家长卡取含 ×1.5 的 `sunlightGross`**，两条口径并存 | ×1.5 移除后三端统一取 `Task.effectiveSunlightReward`（单点收口，禁止各处复写） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F12 | M3/联动项定价 | 家长可任意调高联动成长项的奖励 → 存在刷分空间 | 联动项奖励读家长设值 `sunlightReward` | **玄参拍板**：联动项（`requiresFocus == true`）奖励**固定 = 最少专注分钟 × 40%**（`kTaskRewardRatio = 0.4`），**家长不再可调**；公式单点收口在 `Task.rewardCapFor(int)` / `Task.rewardCap` / `Task.effectiveSunlightReward`（编辑器与领域结算共用同一口径）。非联动项保持家长原值（`kTaskRewardDefault=8` / `Min=5` / `Max=15`）。影响面：种子联动项「完成学校作业」「练习数学口算」（均 15 分钟 / 设 12）生效值 **12 → 6**（15×0.4）；「阅读 20 分钟」非联动 → 仍 12。编辑器联动项锁死文案「奖励固定=专注N分钟×40%=X☀」，奖励滑杆 min/max 随分钟动态变化、下调时自动夹回（`min == max` 时 `divisions` 必须传 `null`，否则断言崩）。历史超标数据：编辑器打开即显示夹回后的合法值，但**数据库原值不动** | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F13 | M3/植物培养 | 植物培养没有过程感（玄参当日进一步升级为 V2，见 F23–F25） | 原成长参数下浇水 / 施肥增量过大、自动成长偏快 | 本轮先改为**固定增量**：浇水 **+12%**（`kPlantWaterProgressGain=0.12`）、施肥 **+25%**（`kPlantFertilizeProgressGain=0.25`），按钮明示；自动成长乘 `kPlantAutoGrowthScale=0.2` 缓速；卡面显示「距下一阶段还需约 N 次」。**同日被植物成长 V2（F23–F25）覆盖**：+12% / +25% → **+1% / +5%**，`kPlantAutoGrowthScale` 0.2 → **1.0** | ✅ 已修复（待真机，同日已被 V2 覆盖） |

## M3 4 类反馈轮 · 校验

- **测试同步（本轮必然连带）**：`adversarial_v1_v10_test.dart` V7c/V7d 的 ×1.5 断言改固定值（9 → 6）；`task_checkin_test.dart` / `adversarial_task_checkin_test.dart` 旧的 `min(设值, 封顶)` 口径改「固定 = 分钟 × 40%」（如 reward12 @45min → **18**），软顶 / 余额数字同步改；抽象 `SunlightRepository.all()` 拖出 8 个测试 fake 缺实现 → 全部补齐；`daos.dart` 的 `allDesc()` 原用未引入的 `Ordering` 类 → 改 `select().get()` 后 Dart 端 `sort` 降序（ts 为 unix 秒 INTEGER，比较无碍）。
- **收尾校验（本阶段）**：`flutter analyze` **0 error**（58 条 info/warning 为既有 lint，含 2 处 `app_constants` unused_import，未删以免误伤其他常量）；`flutter test` **279 passed 全绿**（含 m4 服务 84 条 + 全仓）；`flutter build apk --debug` **✓ Built**（compileSdk 强制 35）。
- **装包**：本轮 `adb -s f05bbc46 install -r` **失败**（`adb devices` 为空，手机未连；重启 daemon 仍无设备）。APK 就绪于 `build/app/outputs/flutter-apk/app-debug.apk`，后续补装（见「花园扩容『暗扣 400』修复轮」的装包记录）。
- **已提交**：随 commit **`34e1541`**。

---

# M4 经济漏洞修复轮（2026-09-22，玄参报漏洞 + 代码审计，分支 `m2/economy`）

> 玄参大人原话：「成长这个地方的任务，比如数学专注 10 分钟，是不是需要和专注联动？……如果不联动，孩子完成任务，点击我做到了，阳光直接核销，**没有家长监管，是不是孩子容易不做这个事情，也会刷分**？」
>
> 核实属实：玄参报的 4 处 + 代码审计挖出的 4 处 = **7 + 1 个漏洞**（第 7 条为主理人复核时的补发现）。全部修在 `lib/domain` + `lib/data` 内。
>
> 前置事实：本轮之前 `SunlightService.computeRawS/settle` 的 `taskCount` / `perfectDayCoefficient` 参数，**唯一调用点 `focus_page.dart` 从未传值** → 原设计意图（PRD §4.5 `S = 专注分钟×1 + 任务数×12×完美日系数`）自 M2 起一直断着。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F14 | M4/家长核销 | **[P0]** 家长连点两次「确认发放」→ 阳光**双倍入账** | `verifyCheckIn` 是「读记录 → 改状态 → 写账本」的**读-改-写非原子**序列，第二次读到的是尚未更新的旧状态 | DAO 层 **CAS**：新增 `TaskDao.resolveCheckInIfStatus`（`update ... where id=? and status=?`，**以受影响行数判成败**；状态用 `int` 传，避免数据层 import 领域枚举）；抢占失败即抛异常、放弃入账。`_appendLedger` 再加一层 `countByRefTypeAndRefIdOnDay('task_checkin', checkInId, day)` 兜底去重 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F15 | M4/联动校验 | **[P1]** 一次专注会话解锁**多个**联动成长项（一鱼三吃） | 校验只看「当日**存在**一次 `actualFocusMin >= minFocusMin` 的专注」，**不区分归属**、也不检查该专注是否已被别的成长项用掉 | 会话复用守卫：当日已存在 `sessionId == session.id && status == verified` 的打卡 → 抛「这次专注已经结算过成长项啦」 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F16 | M4/跨天 | **[P1]** 用**昨天的**专注结算今天的成长项 | `settleFocusLinked` 未校验专注会话的日期归属 | 跨天守卫：`dayKey(session.start) != dayKey(now)` → 抛异常 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F17 | M4/完成度口径 | **[P2]** `rejected` 被当成「已做到」，还能凑完美日 | 取当日打卡时未剔除 `rejected` 行 | 统一优先级函数 `_activeCheckIn`（同一 task 当日多行取「最新一条非 rejected」）+ `_allDailySubmitted` 剔除 rejected | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F18 | M4/重做 | **[P2]** 被驳回后当日卡死，无法重做 | `checkIn` 对当日已有任意打卡行一律拦截 | `checkIn` 只拦 `pending` / `verified`，`rejected` 放行（**新增一行**，保留审计痕迹） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F19 | M4/统计口径 | **[P2]** `totalCheckInCount` 把 pending / rejected 也算进去 → 孩子端「我的」页累计打卡**虚高** | 计数未按状态过滤 | 改 `countCheckInsByStatus(CheckInStatus.verified.index)` | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F20 | M4/并发 | **[P0·补发现]** 两条不同 pending 记录并发核销 / 孩子连点两次「我做到了」→ 顶穿当日软顶、出双份阳光（家长看到两条同名待确认，核销出双份） | F14 的 CAS 只保证**同一条记录**不被重复核销，管不住**两条不同记录互相插队**：`_softCapGrant` 是「读当日累计 → 算差额 → 写账本」的非原子序列，两条各自读到同一份 `grantedSoFar`、各自补满差额；孩子连点两次则各插一行 pending | 服务层**串行闸门** `_serialized`（`Completer` 链），包住 `checkIn` / `settleFocusLinked` / `verifyCheckIn` / `rejectCheckIn` **四个写入口**；只读的 `board()` / `pendingCheckIns()` **不加闸门**（否则写操作会拖住界面）；被串行化的方法内部**不得**再调用另一个公共写入口，只能调私有实现或仓储（防死锁）。**两道锁分工**：闸门管「并发插队」，CAS 管「状态已被别处改过」，两层都要有、不能互相替代 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

## M4 经济漏洞轮 · 规则变更（玄参拍板，已落地）

- **联动项**（`requiresFocus == true`，UI 改述为「专注联动（自动结算）」）：孩子从该成长项点「开始专注」→ 专注达标 → **自动结算**（`verified` + 直接入账）。孩子**没有**可点的打卡按钮。
- **非联动项**：孩子点「我做到了」→ **当期不发阳光**，落 `CheckInStatus.pending` → **家长核销后才入账**，可驳回并写理由。
- **归属机制**：从成长项进入专注（`/focus?...&task=<id>`），因此**不需要给 `FocusSession` 加科目列**（绕开了「无科目字段」的数据模型限制）。
- **`pending` 不占当日软顶额度**：只有真正入账才计入当日 `earn` 合计。
- **完美日按「已提交」判定**（联动 = 自动结算；非联动 = 已打卡，**不等家长核销**），保持即时情绪反馈；完美日本身不发钱。
- `settleFocusLinked()` 专注**未达标** → 返回 `status == rejected` 且 `checkInId == ''`，**不抛异常、不写记录、不写账本**（让表现层能区分「正常没达标」与「真出错」）。
- **家长核销 / 驳回入口放在家长端「今日」tab**（核销有时效性）；待确认列表为空时整卡不渲染。
- 新增独立能力接口 `CheckInAdminRepository`（`checkInById` / `checkInsByStatus` / `updateCheckIn`），**没有往 `TaskRepository` 加方法** → `TaskRepository` 方法集未变，`test/nav` 里手写 Fake 不受影响，省掉一轮连锁返工。

## M4 经济漏洞轮 · 数据变更（schemaVersion 5 → 6）

- `check_ins` 表补 **5 列**：`status` / `sunlightGross` / `sunlightGranted` / `resolvedAt` / `parentNote`，走既有 `_ensureColumn` 幂等补列；`CheckIn` 实体同步加这 5 个字段。
- **枚举顺序刻意把 `verified` 放在 index 0**（`lib/domain/entities/enums.dart:48`）：老库补列默认值 0 → 历史打卡仍视为「已核销」（v5 及以前本就是「打卡即入账」，历史行为必须保持）。若把 `pending` 放 0，升级后会突然冒出一堆历史遗留待办，把家长淹掉。
- **本轮未加数据库列以外的结构变更**；`schemaVersion` 由 5 升到 **6**（后续植物成长 V2 再升到 7）。
- **连带**：`test/m3/migration_v4_to_v5_test.dart` 硬编码 `schemaVersion == 5` 的护栏断言被合法的 5→6 升级打破，已一并改为 6（升级的必然连带）。

## M4 经济漏洞轮 · 校验

- **新增回归测试**：`test/m4/task_checkin_test.dart` **42/42 通过**（含新增的「两条不同记录并发核销」「连点两次打卡」「闸门不吞异常」）；QA 独立对抗 `test/m4/adversarial_task_checkin_test.dart` **25 用例**；`test/m4/migration_v5_to_v6_test.dart`（v5→v6 迁移护栏）。
- **收尾校验（本阶段）**：`flutter analyze` **0 error / 0 warning**（全仓仅 55 条既有 info）；`flutter test --no-pub` **279 passed 全绿**。
- **主理人复核**：已亲自核对 4 个写入口的**公共签名一字未变**（表现层不受影响）、闸门实现无死锁风险。
- **QA 诚实自我更正**：早前报的「settle 路径并发竞态」是打在**修复前**的旧服务上，40 次并发 **0/40** 未复现 → 降级为契约回归，**当前无残留经济竞态**。
- **[P3-C] 口径裁定**：成长项被删除后，其孤儿 pending **仍可核销** → **保持现状**，非缺陷。家长端 `parent_today_page.dart` 已有 `p.task?.name ?? '（已删除的成长项）'` 兜底文案、按钮照常可点，让家长能把历史遗留清掉。
- **已提交**：随 commit **`34e1541`**。

---

# 花园扩容「暗扣 400」修复轮（2026-09-22，小米 14 Pro，分支 `m2/economy`）

> 玄参大人原话：「点击扩容的时候，它会扣400阳光，但是并没有显示……需要有弹出一个卡片，告诉我需要扣除多少阳光，确定之后才扣除，取消就不扣除」
> 「在我的里面是1000多阳光，在我的花园里面的阳光却是900多阳光，这两个数量就对不上」

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F21 | 花园/扩容 | 点「扩容 +1」**直接扣 400 阳光**（低年级档 160），无确认、按钮上没价格 | `garden_page.dart` 点「扩容 +1」直接 `_run(() => expandPot(...))`，按钮文案写死「扩容 +1」（无价格），中间**零确认** → 点了才扣 | 新增 `_expandCost` getter（`_tier == AgeTier.low ? kPlantPotExpandCostLow(160) : kPlantPotExpandCostHigh(400)`，无裸字面量）+ `_confirmAndExpand()`：`AlertDialog`「要给花园腾一个花盆吗？」正文三行 = 当前阳光 X ☀ / 本次扩容将扣除 Y ☀ / 花园容量 N → N+1 盆；「取消」`pop(false)` → `if (ok != true) return;` **一分不扣**，「确定，扣除」`pop(true)` → 才 `expandPot`；余额不足先 SnackBar「阳光不足，还差 Z ☀」并 return。`_CapacityBanner` 重写为**三态互斥**：已达上限 →「已达上限」；阳光不足 → 灰字「阳光不足（还差 Z ☀）」且**不给可点按钮**；可扩容 →「扩容 +1 · Y☀」（原 `onExpand==null` 一律显示「已达上限」会误导，已消除）；`busy` 时禁用 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F22 | 孩子端/我的页 | 「我的」页 1000 多、花园页 900 多，**两端对不上** | `child_profile_page.dart` 的 `_balance` **只在 `initState` 的 `_reload()` 读一次**，而它是底部导航 `IndexedStack` 的**保活页**，切 tab 不重建 → 花园消费后切回仍显示旧值。**账本本身是准的**：`PlantGrowthService.expandPot` 确实走 `_appendSpend(..., refType:'plant_expand')` 写 `net = -cost` —— **不是少扣了款，只是页面没重读，禁止去领域层「补扣」** | `build()` 内加 `ref.listen(economyRevisionProvider, (_, __) { if (mounted) _reload(silent: true); })`；`_reload` 加 `{bool silent = false}`（沿用花园同款静默刷新，避免切回时闪全屏 loading） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

⚠️ **与 F05 同一类坑（交叉引用）**：主理人最初建议把 `ref.listen` 写在 `initState`，**Riverpod 不允许**——有 `debugDoingBuild` 断言（`ref.listen can only be used within the build method`）。实测写在 `initState` 会让 `test/nav/nav_structure_test.dart` **4 条全红**（`ChildProfilePage` 是 `ChildShellPage` 的 `IndexedStack` 子页，`initState` 立即执行即触发）。改放 `build()` 内、`_loading` 早退之前（与 `child_shell_page` / `child_today_page` 现有一致）→ nav 恢复 6/6、全量 279 绿。
**纪律**：`ref.listen` 只能写在 `build()` 内；`initState` 场景必须用 `ref.listenManual`（见 F05）。

## 花园扩容轮 · 校验

- **收尾校验（本阶段）**：`flutter analyze` **0 error**（3 条 warning 在 QA 早前新增的 test 文件 unused_import / unused_element_parameter，非本轮改动文件，未动 `test/**`）；`flutter test` **279 passed 全绿**；`test/nav/nav_structure_test.dart` 单独 **6/6**。
- **装包（20:49，玄参重连手机）**：小米 14 Pro `f05bbc46` / shennong / 23116PN5BC 重新连上；`adb -s f05bbc46 install -r build/app/outputs/flutter-apk/app-debug.apk` → **Success**（覆盖装，保留数据）；`am start -n com.example.sunflower_time/.MainActivity` → 进程 **PID 6709 存活**，无崩溃。
- **已提交**：随 commit **`34e1541`**。

---

# 植物成长 V2 重规划轮（2026-09-22，玄参真机反馈 + 拍板，分支 `m2/economy`）

> 玄参大人原话：「点击浇水，本阶段成长直接到了21%，并不是浇水的12%。点击施肥，成长阶段直接从21%涨到了70%，并不是施肥的25%」
> 「现在植物的培养还是太简单了……一个植物需要1个月的成长期，精品植物需要2个月的成长期……浇水成长1%，施肥成长5%。植物的成长还需要重新规划」
> 「结算页面，我看到了现在今日累计，显示的是-173，消耗的阳光就不用在这里显示了吧，只需要显示获得的阳光」
>
> 玄参 AskUserQuestion 三选拍板：① 成长期口径 =「**不养护 30 天，养护可加速**」；② 养护强度 =「**浇水 1%×3 次/天 + 施肥 5%×1 次/天**」（每天最多 +8%）；③ 老植物 =「**全部重置清零**」。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F23 | 植物/成长 | 浇水标 +12%，实际本阶段成长**跳到 21%**（真机） | **根因① `_advanceGrowth` 非幂等**：`stageStartedAt` 只在**跨阶段**时更新 → 每次 `tickAll`（每次页面刷新）都把「stageStartedAt → now」整段**重新累加**到已有进度 | 改为按段推进 + 推进 cursor，重复 tick 不再重算已走过的段 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F24 | 植物/成长 | 「培养太简单，没有陪伴成长的乐趣」——几小时就开花 | ⭐**根因②（真凶）微秒除数少除 1000 倍**：`inMicroseconds / 3600000.0`，而 1 小时 = 3.6e9 微秒，正确除数应为 **`3600000000.0`** → 成长速度整体**快 1000 倍**。表面只表现为「长得快」，极难定位 | `plant_growth_service.dart:295` 改 `/ 3600000000.0`；`kPlantGrowthHoursPerStageDefault` 24 → **240**（普通，每阶段 10 天）；新增 `kPlantGrowthHoursPerStagePremium` = **480**（精品，每阶段 20 天）；`kPlantAutoGrowthScale` 0.2 → **1.0** | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F25 | 植物/成长 | 施肥从 21% 涨到 70%；且「正好 30 天」实际要 **31 天** | **根因③ 浮点卡阶段**：24/240 累加 10 次 = `0.9999999999999999 < 1.0`，严格 `>= 1.0` 判定把「正好 30 天」推成 31 天 | 新增 `kGrowthEpsilon = 1e-9`，阶段判定改 `progress >= 1.0 - kGrowthEpsilon`；浇水 +12% → **+1%**（`kPlantWaterProgressGain = 0.01`）、施肥 +25% → **+5%**（`kPlantFertilizeProgressGain = 0.05`） | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F26 | 结算页 | 「今日累计」显示 **-173** | `settle_page` 用 `dayNet()`（**含支出**）→ 把浇水 / 施肥 / 种植的支出也算进了「今日累计」 | 改用 `SunlightRepository.earnNetOnDay()`（**只统计 `type == earn` 的 net**）并钳 **≥ 0** | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |

## 植物成长 V2 轮 · 数值变更表（`lib/core/constants/prd_params.dart`）

| 参数 | 改前 | 改后 |
|---|---|---|
| `kPlantGrowthHoursPerStageDefault` | 24 | **240**（普通，每阶段 10 天） |
| `kPlantGrowthHoursPerStagePremium` | —（本轮新增） | **480**（精品，每阶段 20 天） |
| `kPlantWaterProgressGain` | 0.12 | **0.01** |
| `kPlantFertilizeProgressGain` | 0.25 | **0.05** |
| `kPlantAutoGrowthScale` | 0.2 | **1.0** |
| `kGrowthEpsilon` | —（本轮新增） | **1e-9** |

## 植物成长 V2 轮 · 数据迁移（schemaVersion 6 → 7）

```sql
UPDATE plants SET stage = 0, growth_progress = 0.0, stage_started_at = <unix秒> WHERE status = 0;
```

- **只清 `growing`（status = 0）**；`bloomed` / `wilting` / `dead` **不动**——清掉已开花的植物等于抹掉成就感，非玄参本意。
- ⚠️ **时间必须写秒**（`DateTime.now().millisecondsSinceEpoch ~/ 1000`）：本仓未开 `storeDateTimesAsText`，drift 把 `DateTime` 落库为 **unix 秒 INTEGER**，SQL 里写毫秒会算出 1970 年。
- 旧进度是按 24h/阶段、且**非幂等**累加出来的，**无法与新口径对齐**（真机上已表现为进度虚高），故玄参选「全部重置清零」而非平滑衔接。

## 植物成长 V2 轮 · 校验

- **实测结果（工程师实测，非估算）**：普通 不养护 → **30 天**（正好命中）；普通 每天满养护 → **17 天**（理论 16.67 进位，比预期 18 少 1 天，见 F33）；精品 不养护 → **60 天**；幂等性——同一时刻连 tick 4 次增量 **0.0**，浇水后 1 分钟再 tick 增量 **6.944e-5**（= 1min/240h，修前是 **0.06944**）。
- **新增回归测试**：`test/m3/plant_growth_v2_test.dart` **9 条**；`test/m3/migration_v6_to_v7_test.dart` **7 条**（全部**读回断言**，含跨版本 v5→v7 / v3→v7、幂等重开不被二次清零、三种非 growing 状态原样保留）。
- **连带改动（必然连带）**：`test/m3/migration_v4_to_v5_test.dart:209` 与 `test/m4/migration_v5_to_v6_test.dart:247` 硬编码 `expect(schemaVersion, 6)` → 改 **7**（与上次 5→6 同样的跟进）；`plant_card`「还需约 N 次浇水」→ **「每天按时养护，还需约 N 天长成」**（选时间口径，保留延迟满足激励）；`garden_page` 说明卡同步新数值 + 每日次数上限。
- **收尾校验（本阶段）**：`flutter analyze` **0 error**；`flutter test` **295/295 全绿**（279 基线 + 新增 16）。
- **已提交**：随 commit **`34e1541`**。

---

# 植物模块接口化（2026-09-22，需求类 · 非缺陷，分支 `m2/economy`）

> 玄参大人原话：「植物这个地方，你要做一些个接口，因为现在还只是个卡片形式。我以后还要做美术，替换为美术资源，把它做进去」
> 「植物长成到成长阶段之后，它会有一些其他的属性，比如说偶尔可能会往外生产阳光，需要用户去收集。或者说还有其他的比较有意思的方案会接入」
>
> 玄参 AskUserQuestion 拍板：① 本轮范围 = **渲染抽象 + 能力接口骨架**（不做产阳光的具体规则）；② 美术资源接入 = **按命名规范自动匹配**（美术只需丢图，代码零改动）；③ 占位方案 = **自绘简笔植物**。
>
> ⚠️ 本条**不是修 bug**，是**为将来换美术 / 加玩法预留的扩展点**。

| ID | 模块 | 现象 / 需求 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F27 | 植物/扩展点 | 植物外观硬编码为 Material 图标（`CircleAvatar + _stageIcon`），换美术必须改代码；未来「植物产阳光、用户去收集」一类玩法无处挂载 | 渲染与能力都写死在 `plant_card.dart`，没有抽象层 | ①**渲染抽象**：新建 `lib/presentation/child/widgets/plant_artwork.dart`。**三级回退命名规范**（美术按此丢图，代码零改动）：`assets/plants/{speciesId}_{stage}_{status}.png` → `{speciesId}_{stage}.png` → `{speciesId}.png` → 内置自绘 `PlantPlaceholderArt`（例：`species_sunflower_adult_bloomed.png`）。`_PlantArtAssets` 懒加载 `AssetManifest.json`（进程内解析一次）+ 按「物种_阶段_状态」缓存；`PlantArtwork` 用 `FutureBuilder`，命中走 `Image.asset`，未命中 / 解码失败一律回退占位（坏图不至于整页崩）；`PlantPlaceholderArt` Canvas 自绘，按 speciesId 区分形态、stage 区分高矮、status 调色。`plant_card.dart` 改用 `PlantArtwork(plant, species, size:44, tint:_statusColor)`，删 `_stageIcon`。②**能力接口骨架**（领域层，纯 Dart、不 import flutter）：`lib/domain/entities/plant_perk.dart`（`PlantPerkKind { sunlightDrop, custom }` / `PlantPerkState { locked, idle, ready }` / `abstract class PlantPerk`（`isUnlocked` 有默认实现，`evaluate` 由子类实现，**只描述状态、不含任何数值规则**）/ `PlantDrop` 掉落物模型——**不落库、不含规则**）+ `lib/domain/services/plant_perk_registry.dart`（`instance` 单例 + `register` / `unregisterById` / `all` / `unlockedFor` / `readyFor` / `hasAnyReady` / `resetForTest`）。**注册表默认为空** → 当前 UI 不出现任何新玩法（这是本轮预期，也是测试断言）；`plant_card` 挂接线点 `_perkEntries()`，空列表时**零视觉变化**。`pubspec.yaml` 新增 `- assets/plants/`（目录含 `.gitkeep`，空目录不建会导致构建报找不到目录） | ✅ 已实现（待真机） |

## 植物模块接口化 · 架构纪律（本次沉淀）

- 给未来美术 / 玩法留接口时，先抽**「渲染」**和**「能力」**两个方向：渲染靠「命名规范 + 自动回退」（美术零代码介入），能力靠「抽象接口 + 空注册表」（玩法零 UI 改动）。共同点是**调用方代码一行不改**。
- **领域层必须 flutter-free**，否则纯 dart 单测跑不起来（本轮领域层 + 测试全部无 Flutter 依赖，29 条跑在 `package:test`）。
- **单例注册表必须提供 `resetForTest()`**，否则跨测试串味。
- **校验参数用 `StateError` 不用 `assert`**：release 构建会剥离 assert，校验等于没有。

## 植物模块接口化 · 校验

- **新增测试**：`test/m3/plant_perk_skeleton_test.dart` **29 条**（纯 `package:test`）：默认空注册、重复 / 空 id 抛 `StateError`、默认解锁门槛四种组合、子类覆盖生效、ready 才命中、`PlantDrop` 收集 / 过期边界、`resetForTest`。
- **收尾校验（本阶段 = 当日最终基线）**：`flutter analyze` **0 error**；`flutter test --no-pub` **324 passed 全绿**（295 基线 + 新增 29）；`flutter build apk --debug` **✓ Built** `build/app/outputs/flutter-apk/app-debug.apk`。
- **装包（22:50，玄参重连手机）**：`adb devices` 恢复 `f05bbc46` / shennong / 23116PN5BC（**注意：手机断开后即使重插，有时 adb 仍列空，需 `adb kill-server` + `start-server` 才扫到**）；`adb -s f05bbc46 install -r` → **Success**（覆盖装，保留数据）；`am start -n com.example.sunflower_time/.MainActivity` → 进程 **PID 29113 存活**，无崩溃。
- **已提交**：commit **`34e1541`**（`m2/economy`）；同日 `--no-ff` 合回 `main` → 合并提交 **`421df23`**，`origin/HEAD` 指向 `421df23`。

---

# 环境类问题（iOS 模拟器构建，2026-09-22，分支 `m2/economy`）

> 玄参想在 Mac 上用 iOS 模拟器做功能 / 页面自测。授权范围：**只在 `m2/economy` 分支加 `ios/` 工程 + 本地 pod 顶替**，只做 iOS 模拟器，不做 macOS 桌面版。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F28 | 环境/iOS 构建 | `flutter build ios --simulator` 在 `debug_unpack_ios` 的 `thinFramework` 阶段失败 | `~/development/flutter/packages/flutter_tools/lib/src/build_system/targets/darwin.dart` 调用 `lipo <path> -verify_arch arm64 x86_64`（**双架构**），而本机 **Xcode 27 的新 lipo 的 `-verify_arch` 只接受单架构** → 报 `requires exactly one input file`（即便 `lipo -info` 显示 x86_64 / arm64 都在） | 把该校验改为**逐架构循环**单条 `lipo <path> -verify_arch <arch>`（顺带覆盖 macOS 同名函数），并删 `flutter_tools.snapshot` / `stamp` 强制重建。备份：`/tmp/darwin.dart.bak_20260922` | ✅ 已确认正确 |
| F29 | 环境/iOS 构建 | 部署目标 13.0（Runner）/ 12.0 / 9.0（Pods）报 Target Integrity 失败 | 本机 Xcode / iOS 26 SDK 要求模拟器 `IPHONEOS_DEPLOYMENT_TARGET ∈ [15.0, 27.0]` | `ios/Runner.xcodeproj/project.pbxproj` 三处 13.0 → **15.0**；`ios/Podfile` 启用 `platform :ios, '15.0'` 并在 `post_install` 遍历所有 pod target 强制 `config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'`。**副作用**：iOS < 15 的旧设备跑不了（模拟器 iOS 26 无影响） | ✅ 已确认正确 |
| F30 | 环境/iOS 依赖 | `pod install` 必败 | `sqlcipher_flutter_libs` 依赖 CocoaPods 上的 `SQLCipher ~> 4.5.4`，其源码指向 `github.com/sqlcipher/sqlcipher.git`，**本机屏蔽 github** | 新建本地空壳 pod `ios/local_pods/SQLCipher/`（podspec 版本 4.5.7 + 空 `Classes/Empty.m`），在 `ios/Podfile` 用 `pod 'SQLCipher', :path => 'local_pods/SQLCipher'` 顶替；`pod install` 成功（10 pods）。安全性：pubspec 里 sqlite3 native assets 配 `source: system`（iOS 用系统 libsqlite3），且 `sqlcipher_flutter_libs` 的 iOS 原生类是空实现 → **顶替零行为影响**；差异是 **iOS 库不加密**（与既定行为一致） | ✅ 已确认正确 |
| F31 | 环境/包名 | Android `applicationId` = `com.example.sunflower_time`（下划线）与 iOS `PRODUCT_BUNDLE_IDENTIFIER` = `com.example.sunflowerTime`（camelCase）**不一致** | `flutter create` 按项目名 `sunflower_time` 默认生成，**非本轮引入** | **已改（2026-09-23 玄参拍板）**：包名统一为 `com.sunflowertime.app`（Android/iOS 一致）。当前纪律：所有 `adb` 命令改用 `com.sunflowertime.app`（launch / pidof / install -r 均以此为准），iOS 模拟器同用 `com.sunflowertime.app` | ✅ 已改 |

## 环境轮 · 校验

- **`flutter create` 副作用已修**：`.metadata` 被改写为只剩 `platform: ios` → 已恢复 `platform: android` + `platform: ios` 两条；`pubspec.lock` 被重写（丢了 1090 行 dev 依赖）→ `git checkout -- pubspec.lock` 还原；模板 `test/widget_test.dart`（引用不存在的 `MyApp`）已删，避免污染测试套件。
- **构建结果**：`flutter build ios --simulator --debug` ✅ → `✓ Built build/ios/iphonesimulator/Runner.app`（Xcode 编译 14.2s；清快照后首次重建 flutter_tools + 代理 502 重试共约 27 分钟，依赖命中缓存后过关）；`lipo -info` → `x86_64 arm64`（fat，符合 iOS 26 模拟器要求）。
- **启动验证**：`xcrun simctl install` + `launch`（PID 19008）→ 无崩溃诊断报告 → App 在 **iPhone 17 模拟器（iOS 26.5，UDID `DAA7C94F-F995-47CB-A010-2920AC1480F8`，已 Booted）** 正常启动。
- **已知限制（不是缺陷）**：模拟器无 `CMMotionManager` 硬件，`native_device_orientation` 返回 `orientation_not_available` → 「物理竖屏 → 退出确认弹窗」这一个交互在模拟器上**静默不 arm**；其余功能 / 页面照常可测，方向相关仍需小米 14 Pro 真机补测。
- **已提交**：`ios/` 工程随 commit **`34e1541`** 入库；`ios/Pods`（828K）与含本机绝对路径的 `Generated.xcconfig` / `flutter_export_environment.sh` / `ephemeral/` / `xcuserdata/` 已加进 `.gitignore`（新增 7 条规则，`git add -A` 时命中忽略）。

---

# 遗留待玄参拍板 / 已知技术债（2026-09-22 盘点）

> 按玄参大人要求**不掩盖**，此处如实登记本轮**已发现但未修 / 未定夺**的事项。

| ID | 模块 | 现象 | 根因 / 影响 | 处置 | 状态 |
|---|---|---|---|---|---|
| F32 | M2/日上限 | **[P0] PRD §4.5「日上限 79」实际未按「日」封顶**：一天多场专注可远超 79 | `lib/domain/services/sunlight_service.dart` 的 `settle()` 里 `net = computeEffective(rawS)`，而 `rawS` 是**本次会话自己的**原始产出 → 软顶是**按会话逐次套**的，不是按当日累计；`todayCumulativeNet()` 只用于展示，没有参与约束。连带影响：成长项打卡按「当日累计差额」发阳光，若某日专注侧已超发（net > 79），打卡会 `grant == 0`，看起来像「打卡不发阳光」 | **玄参 2026-09-23 拍板修法（见 `口径裁定表_v1.md` C11）**：① 取消分段打薄（`computeSoftCap` + 6 个 `kSoftCap*` 常量全删），专注 **1 分钟 = 1 阳光**、年段日上限 **60/90/120** 硬封顶；② 成长奖励改**独立额度 79**，`_dailyRewardGrant` **只读 `task_checkin` 自身账目**（不再读当日全部 earn）→ 两条额度线解耦，连带影响同步消除；③ **三道拦**：选时长页灰超额度档位 → 开始前截断 → **结算硬截断**（`settle` 新增 `required int dailyFocusCap` + `effectiveFocusSunlight`）。详见下文「G02」 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F33 | M4/植物养成 | 满养护实测 **17 天**，与理论 **18 天**差 1 天 | 种下当天即可养护 → 少 1 天（理论 16.67 进位）。要严格 18 天，需把每天养护从 8% 降到约 6.7%（浇水 0.5%/次 或施肥 4%），会**破坏已拍板的 +1% / +5% 整数口径** | 玄参 2026-09-22 23:49 **拍板：就 17 天，不细调**（差 1 天无感知，凑 18 天要破坏 +1% / +5% 整数口径，不值得） | ✅ 已拍板（不改） |
| F34 | 孩子端/我的 | `child_profile_page.dart` 底部 `DEBUG 加1000阳光` 按钮仍在（源码自标「提交前删除」） | 玄参真机验收兑换链路要用，故暂留 | **提审前必须清理** | 🔧 待清理 |
| F35 | 全仓/文案 | 注释里的「任务」字样约 **26 处**未统一为「成长」 | 均在 `///` / `//` 注释中（**非用户可见**），其中若干处直接指代 tab 名（如 `child_shell_page.dart:3`），对新维护者有误导性 | 工程师按纪律未改（不在本轮范围）并已逐条列出 | 🔧 待清理 |
| F36 | M3/完美日口径 | 完美日按「**已提交**」判定（联动 = 自动结算；非联动 = 已打卡），而非「家长已核销」 | 玄参拍板：保持**即时情绪反馈**（不等家长核销）；完美日本身不发钱，故无经济风险 | **不改**（已拍板） | ✅ 已确认正确 |
| F37 | M2/指标 | **「核销履约率」指标（含 G2 ≥70% 硬门槛）取消** | 玄参：「简单一点，不要什么核销履约率」。该指标① 口径虚设（分母要排除免确认自动通过，但当前兑换一律走待核销、无样本可排除）；② **从未实现**（全库仅 3 处注释提及，`parent_report_page` 无任何计算代码，`autoApproved` 列无人读取）；③ 还要拆小额/大额分层判读，对单机 MVP 属过度设计 | **已删除**：`redemption_service.dart:29`、`enums.dart:22/113` 三处注释中的「履约率」字样已清理。⚠️ 历史文档（`软件设计文档_M2.md`、`MVP执行规划_v2.md`、`验证计划_SunFocus_G0G2.md`、`架构设计_SunFocus_MVP.md`、`软件设计文档_spikes.md`、`sequence-diagram-M2.mermaid`）中仍留有表述，**是否一并清理待玄参发话** | ✅ 已执行（历史文档待定） |
| F38 | M2/周池 | 周池预算区间 **50–1200 只在 UI 校验**（`pool_indicator.dart` 硬编码），常量里没有周池 min/max；1200 过大 | `prd_params.dart` 的 `kMonthlyPoolMin=100 / kMonthlyPoolMax=1200` 是**月池遗留**（名字带 Monthly），与周池无关；`weekly_pool_service.dart` 领域层**零校验** | **玄参 2026-09-23 拍板改掉**：新增 `kWeeklyPoolBudgetMin=50` / `kWeeklyPoolBudgetMax=500`（`prd_params.dart`），`pool_indicator.dart` 校验与提示文案改为引用常量（不再有裸字面量）。区间 50–1200 → **50–500** | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F39 | 家长端/设置 | 每日专注上限下拉 `options: [60, 75, 90]`（`parent_settings_page.dart`）中的 **75 是孤儿**，且三档默认值不合理（低=中=90、高=60，高年段反而更少） | `prd_params.dart` 旧值只有 `kDailyFocusCapLow=90`（低/中都用它）/ `kDailyFocusCapHigh=60`；75 只存在于 UI 字面量 | **玄参 2026-09-23 拍板改掉**：改为**年龄越大上限越高**的阶梯 —— 低 60 / 中 90 / 高 120。新增 `kDailyFocusCapMid=90`，`kDailyFocusCapLow` 90→60、`kDailyFocusCapHigh` 60→120；`age_tier_params.dart` 三档同步；下拉改为引用三个常量（75 消失，不再有裸字面量）。新增 `test/m2/age_tier_params_test.dart` 7 条断言锁死阶梯与区间 | ✅ 已修复（真机已验证，2026-09-23 21:41 装机） |
| F40 | M4/植物养成 | 施肥 **+5%/次** 进度增长偏快（每天满养护 18%/天，长成只要 17 天） | 玄参大人 2026-09-25 拍板：「施肥增长 5% 的进度有点快」；每天满养护推进量 = 自动 10% +浇水 3×1% +施肥 5% = **18%**，节奏过快 | `kPlantFertilizeProgressGain` **0.05 → 0.03**（`prd_params.dart:203-206`，唯一真源，UI 文案从常量派生故自动同步）；每天满养护推进 **18% → 16%**；满养护长成 **17 天 → 约 19 天**（实测 19 天 = 理论 3.0 阶段 ÷ 16% = 18.75 进位，符合预期）；**不养护仍 30 天不变**（未动 `kPlantGrowthHoursPerStageDefault`）。测试 `test/m3/plant_growth_v2_test.dart` 常量钉死断言同步为 `0.03` / 每天养护上限 `0.06`、长成天数区间改为 `19..20` | ✅ 已修复（2026-09-25 玄参拍板） |

## 遗留项 · 校验

- **本轮最终基线（commit `34e1541`）**：`flutter analyze` **0 error**；`flutter test` **324 passed 全绿**；`flutter build apk --debug` 成功；小米 14 Pro **`f05bbc46`** 覆盖装成功、进程存活无崩溃。
- **真机复测状态**：上列 F07–F27 中标注「待真机」的条目，截至 2026-09-22 22:50 装包后**结论待玄参回**；本文档在收到回执后再行订正状态列。
- **提交纪律**：先 `flutter analyze` 0 error + `flutter test` 324 绿，再经玄参明确允许（22:54 授权）才 commit / push / merge。

---

# 花园改造轮 + 日上限口径重构轮（2026-09-23）

> 玄参口径原话：「每日上限**仅作用于专注时长**，防刷阳光，成长奖励不算在内；低 60 / 中 90 / 高 120 分别对应 1–2 / 3–4 / 5–6 年级；其他年级无限制。」
> 该口径的**技术裁定**落在 `口径裁定表_v1.md` **C11**（项目宪法，优先级最高）；PRD §4.5 的旧软顶公式被本条覆盖。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| G01 | 孩子端/花园 | 花园是「卡片列表 + 容量横幅」，一屏看得全但**没有花园感**；点植物只能在一排按钮里挑动作 | 原 `garden_page.dart` 用卡片列表渲染，缺乏空间感；容量入口是独立横幅，与花盆不在一处 | 重写为**草地 + 3 列花盆网格**：新建 `garden_pot.dart`（`GardenGrid` / `GardenPot` / `EmptyPot` / `ExpandPotSlot` / `_PotPainter` 自绘陶盆）；点植物弹**底部养护面板**（新建 `plant_care_sheet.dart`，复用 `PlantCard` 的展示与按钮，**不复制第二套按钮逻辑**）；空盆即种植入口；加盆收进网格**末尾一格**（三态：带价可点 / 差多少不可点 / busy 不可点）；植物按进度**略微变大**（`plant_artwork.dart` 新增 `growthScale`，靠内边距收缩实现，**不会顶破圆形裁切**）。新增 `test/m3/garden_pot_layout_test.dart` **11 条**布局断言（320/360/390 三档屏宽不抛 overflow；同行 x 递增且同高、第 4 格换行；标签不越界；盆沿压在盆口上） | ✅ 已修复（真机复测通过，commit `c0f8298`） |
| G02 | M2/日上限 + M4/打卡额度 | **[P0]** 日上限只在「点开始专注」时检查一次，**不检查这一场会不会超** → 孩子可选自定义 180 分钟，一场拿下 180 分钟、到账 79 阳光，**一次超掉低年段 60 上限的 32%**。**另一处 [P1]** 当天专注或家长赠予拿满额度 → 成长打卡奖励归 0（打卡「发不出来」） | ① `settle()` 里 `net = computeSoftCap(rawS)`，`rawS` 是**本次会话自己**的原始产出 → 按会话逐次套，非当日累计；`dailyFocusRemaining()` 早已写好却**全仓零调用**（当初就打算这么接，没接上）。② `_dailyRewardGrant` 读的是**当日全部 `earn`**（`earnGrossOnDay` / `earnNetOnDay`），专注 / 赠予一拿满就把成长奖励额度吃干净。③ 分段软顶「第一段即 60 分钟全额」，与「封顶跟随年段」在数学上**不能共存** —— 高年段 120 分钟永远只能拿 79，是摸不到的天花板 | **取消分段软顶**：删 `computeSoftCap()` 与 6 个常量（`kSoftCapDailyMax` / `kSoftCapSeg1..3` / `kSoftCapSeg2Rate` / `kSoftCapSeg3Rate`），改 **1 分钟 = 1 阳光 + 年段硬封顶**。**两条独立额度线**：专注（跟随年段 60/90/120，按 `refType='focus_session'` 聚合）/ 成长奖励（新增 `kTaskCheckinDailyCap = 79`，按 `refType='task_checkin'` 聚合），互不挤占。**额度三道拦**：选时长页灰超额度档位 + 提示「今天还可以专注 N 分钟」→ 开始前按剩余额度截断 → **结算时硬截断**（新增 `effectiveFocusSunlight`，唯一可靠兜底）。**接口与改名**：`settle` 新增 `required int dailyFocusCap`；`sunlight_service` 新增 `focusEarnedToday` / `focusRemainingToday`（额度口径单点收口）；`cappedBySoftCap → cappedByDailyCap`；`_softCapGrant → _dailyRewardGrant`；`FocusSettlement.capped` 改为直接比较 `net < rawS`（不再靠「是否超第一段」推断） | ✅ 已修复（代码 + **348 条测试全绿**；**2026-09-23 21:41 已装机，三点均真机验证通过**） |

## 花园/日上限轮 · 校验

- **`flutter analyze lib test`** → **0 error**。4 条 warning（`adversarial_task_checkin_test.dart` 与 `adversarial_v1_v10_test.dart` 的 `unused_import`、`unused_element_parameter`）已用 `git stash` 对比 HEAD 确认**改动前既有**，非本轮引入，按最小改动纪律**未清理**。
- **`flutter test --no-pub`** → **348 条全绿**。计数演进：该轮起点 **331** → 花园 +11 = **342** → 日上限 +6 = **348**。
  - 新增 O1–O6（`test/sunlight_settle_p2_test.dart`）：`effectiveFocusSunlight` 边界 / 单场截断 / 多场累计 / 成长奖励不占专注额度 / 任务奖励单独记账 / `rawS` 语义。
  - 新增回归（`test/m4/task_checkin_test.dart`）：「**专注拿满 + 家长赠予 → 成长奖励仍发得出来**」。
- **⚠️ 测试自身的缺陷（本轮一并修，这才是 bug 长期潜伏的真因）**：4 个测试文件里 `netByRefTypeOnDay` 的手写 fake **忽略 `refType` 参数、一律返回当日全部 earn 合计** → 「额度互相挤占」这类缺陷在测试里**永远是绿的**。已全部改为**真按 refType 过滤**（`test/sunlight_settle_p2_test.dart`、`test/m4/task_checkin_test.dart`、`test/m4/adversarial_task_checkin_test.dart`、`test/qa/adversarial_v1_v10_test.dart`）。**纪律：后续新增 fake 必须真过滤 refType。**
- **装包**：花园轮 `adb -s f05bbc46 install -r` → **Success**；`monkey` 启动后进程存活（PID 3924），logcat 无 `FATAL` / `E/flutter`。**日上限轮按玄参指示暂不出包**（先提交推送，装包另择时间）→ 上表 G02 状态为「待真机复测」。
- **文档同步（本轮一并做）**：`口径裁定表_v1.md` 新增 **C11**；同步 `产品开发文档_M2M3M4.md`（§1.3 / §3.5 / §3.6 / §6）、`软件设计文档_M1.md`（§7 / §8）、`软件设计文档_M2.md`（结算时序图）、`软件设计文档_M3M4.md`（§3.2 / §3.3 / §9 / §10）、`软件设计文档_M0.md`、`软件设计文档_spikes.md`、`架构设计_SunFocus_MVP.md`（§3.2 / §4.3 / §5 目录 / §6 任务表）、`验证计划_SunFocus_G0G2.md`（§4.3 DoD / 埋点字段名 `softcap_hit → capped`）。**PRD v2.0 正文按玄参自维护处理，保留为历史版本，不在回写范围。**
- **已知技术债留存**：`child_profile_page.dart` 的 `DEBUG 加1000阳光` 按钮（F34）**提审前必须删**。

---

# 植物状态规则 + 花园美术接入 + 花园页 v2/v3 轮（2026-09-23 下午–晚）

> 玄参当天多轮真机截图反馈驱动的连续改造。**本节所有条目已装机验证**（`adb -s f05bbc46 install -r` → Success，21:41）。
> 口径落在 `口径裁定表_v1.md` **C12**（植物枯萎 / 恢复 / 花谢循环）与 **C13**（花园表现层与美术规格）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| G03 | M3/植物养成 | 枯萎 7 天太久；付费救回（20/8 阳光）与「靠养护把花救活」的自然直觉不符 | 原为 PRD §4.6 设计 | **玄参拍板**（宪法 **C12**）：枯萎 **7 → 3 天**；**取消付费救回**（删 `revive()` + `kPlantReviveCostLow/High`）→ 改**养护恢复**（未满 3 天浇水 1 次；满 3 天需浇水 3 次 + 施肥 1 次）。恢复次数**以账本为唯一事实源**（新增 `countByRefTypeAndRefIdSince`，**不给 Plants 加计数列**）。枯萎期间放开养护（actionable = `growing \|\| wilting`）。⚠️ 踩坑：恢复需清空 `wiltedAt`，而 `Plant.copyWith` 的 `?? this.x` **清不掉可空字段** → 改用 `Plant(...)` 构造器显式重建 | ✅ 已修复（真机已验） |
| G04 | M3/植物养成 | 成株盛开后**永久停留**，不符合自然规律 | 原设计把「开花」当终点，无任何回退 | **玄参拍板**：**花谢循环** —— 盛开保持 `kBloomDurationDays = 3` 天 → 花谢（`status → growing`、进度回落 `kBloomWiltProgressFloor = 0.5`，**体型保持成株不缩回幼苗**）→ 由时间/养护重新养满后**自动再盛开**。新增 `Plant.bloomedAt`（**v8 迁移**，`_ensureColumn` 幂等）；老库升级来的已开花植物首次 tick 补计时起点，**不立即花谢** | ✅ 已修复（真机已验） |
| G05 | M3/花园美术 | 「花盆怎么调都太小」；一格画**两个盆**、边缘错位不干净 | **两层根因**（都不是「调比例参数」能解决的）：① 原图为 2048×2048 画布但**内容只占 35%×30%**，`BoxFit.contain` 按整张画布缩放 → 花盆只显示约 **29px**；② **植物图自带花盆**，而 `GardenPot` 又叠了一层 `pot.png` | ① 美术侧新增 `tools/normalize_plant_art.py`（幂等；glob 扫 `assets/plants/*.png` + `assets/pots/*.png`，新增图自动纳入）→ 全部重排为统一画布 **1200×2000**（盆宽 800、盆底贴底、盆心 x=600），原图备份 `assets/_originals/`（**不在 pubspec 声明内，不入包**）；② **玄参拍板「代码不要自动叠花盆，只要植物自带的花盆」** → `GardenPot` 只渲染一张植物图；③ `growthScale` 0.18 → **0**（所有盆必须等大，进度反馈交给盆下细进度条） | ✅ 已修复（真机已验） |
| G06 | M3/花园页 | 「我的阳光」通栏大卡**挡住草地**；空花盆「这么大点儿下面还有一条横线，看不出种没种」 | 通栏卡横在草地上方；空盆与有植物的盆**两套尺寸不一致** | 「我的阳光」→ **顶部栏左上角胶囊**（新建 `sunlight_pill.dart` + `sunlightBalanceProvider`，**仅花园 tab 显示**；加载/出错显示 `— ☀`，**绝不显示 0**）；空花盆只显示陶盆（去掉「+ 点击种植」） | ✅ 已修复（真机已验） |
| G07 | M3/花园页 | 第三排花盆**挡住背景植物**；加号格**飘在花盆上方**；「还差 400 阳光」**看不清**；底部半透明白块难看 | ① 网格按容量自然填行、不设可视上限；② 加号按**整张画布**正中（50%）居中，而 `pot.png` 的盆心在 **82.95%** → 必然高出一截；③ 11px 彩字**直接压在草地上**（不可点态尤其几乎看不清）；④ 通栏白块占草地 | ① 网格**锁 2 行**（超出部分**区域内纵向滚动**，滚动条**仅在溢出时**可见），滚动区底界按背景图映射到**菜地上沿之上**，永不遮挡背景植物；② 加号圆心对齐**盆心**（360 屏实测误差 **0.0px**）；③ 三类格子文案统一**半透明白胶囊底** `0xE6FFFFFF` + 加深字色（枯萎态对比度 **3.50 → 5.18**，五态全部 ≥4.5:1）；④ 白块**整块删除**，容量/养护信息收进**木牌弹窗**（背景图左下角木牌做成可点击 + 呼吸高亮 → 「花园说明」） | ✅ 已修复（真机已验） |
| G08 | 测试质量 | 花园 v3 有 **2 个用例形同虚设**（改坏生产代码仍全绿）；1 处文字对比度不达标 | ① 该组测试**自建 `SingleChildScrollView` 复刻了布局**，根本没渲染真实 `GardenPage`（且 `gridWidth` 用 `360-44`，生产是 `360-24`）；② 木牌用例只断言「≥44px 且在容器内」→ **右移 248 源像素**仍全绿；③ 加号断言**引用被测常量本身**（自指 = 永不红） | QA 严过关用**变异测试**（故意改坏实现看测试会不会红）戳穿 → ① 「锁 2 行」抽成公共纯函数 `gardenGridVisibleHeight()` + 补**真实 `GardenPage` 渲染用例**（假仓储 + `ProviderScope` overrides）；② 木牌坐标改为**从源图像素独立推导 + 硬钉实测值**；③ 加号期望值改为**从 `pot.png` bbox 独立推导**；④ 加严变异又挖出 `firstRowTop` 窄覆盖洞 → 补**矮屏 360×380 真实页用例**；⑤ 枯萎态 `orange.shade900` → `deepOrange.shade900` | ✅ 已修复（真机已验） |

## 花园 v2/v3 轮 · 校验

- **`flutter analyze`** → **0 error**；3 条 warning 全在**既有**测试文件（`test/m4`、`test/qa` 的 `unused_import`），非本轮引入。
- **`flutter test --no-pub`**（摘四个代理变量）→ **412 条全绿**。计数演进：360 → 370（花谢循环）→ 385（植物状态规则）→ 387（花园根因修复）→ 404（花园 v3）→ **412**（v3 缺陷修复 + 矮屏用例）。
- **变异测试（本轮最有价值的方法论，已写进 `软件设计文档_M3M4.md` §8.4）**：
  - M1 `kPotBodyCenterYFraction` 0.8295 → 0.5 → **变红** ✓
  - M2 木牌归一化矩形右移 +0.05 → **3 个用例变红** ✓
  - M3 `visibleRows` 2 → 3 → **3 个用例变红**（含真实 `GardenPage`）✓
  - M4（加严）改 `gardenGridVisibleHeight` **内部逻辑**（两行高度算错 / 去掉 `min` 约束）→ 变红 ✓
  - M5（加严）`firstRowTop` 传 `0` → **修前全绿（残洞）** → 补矮屏用例后**变红**（偏差恰 +12px）✓
  - 所有变异均 `shasum -c` **byte-identical 还原**，工作区无残留。
- **滚动条机制逐帧实测**（QA 用真实 `GardenPage`）：首帧 `maxScrollExtent` 即 >0 → **第 2 帧滚动条出现** → 60 帧内**只翻转 1 次**（无自激排帧）→ 容量 12 降回 4 时**正确消失**。
- **像素级验证（AI 不截图，靠度量）**：11 张图画布统一 1200×2000、内容底边全 = 2000、口沿宽 795~803、盆心 599~601；木牌归一化矩形反推源像素 = **x 47.95~285.03 / y 1655.04~1825.02**（与标定吻合），并**裁图目视确认是木牌**；`assets/_originals` **未入包**（解包 APK 抽图 md5 与磁盘一致）。
- **装包**：`flutter build apk --debug` → ✓ Built；`adb -s f05bbc46 install -r` → **Success**（21:41）；`dumpsys` 确认 `com.sunflowertime.app` / `versionName 0.1.0`。
- **文档同步（本轮一并做）**：`口径裁定表_v1.md` 新增 **C12 / C13**；`项目进度跟踪表.md` 重写；`美术资源清单_花园植物.md` 升 **v2**；`产品开发文档_M2M3M4.md`；`软件设计文档_M3M4.md`；`交接总结_下一阶段.md`。

- **⚠️ 本轮修正了一个旧结论**：v1 美术清单称「`seed_dead` **三物种全不可达**」。枯萎改 3 天后重新推导：**普通植物（240h/阶段）仍不可达**（死亡与阶段推进同日，tick 内先推进、后判死）；但**精品仙人掌（480h/阶段）现在可达** —— 第 3 天枯萎（进度 15%）、第 10 天死亡时进度仅 50%，**仍在 seed 阶段**。故仙人掌需**多出 1 张 `species_cactus_seed_dead.png`**；可达槽位总数 **27 → 28**（详见 `docs/美术资源清单_花园植物.md` §3.2）。
> ⚠️ **此「28」已被下一节 G12 的「种子通用」重算为 24**，以最新口径为准。

---

# P0 缺口补全 + 真机两个 Bug + 背景换图轮（2026-09-23 深夜）

> 玄参 22:44 自行更换 `assets/garden/background.png`（**1056×2336**，原 1161×2560），
> 22:5x 反馈花园两个真机 Bug（附图）。本轮同时收口 P0 三项缺口。
> ⚠️ **本轮代码改动尚未装机复验**（最后一次装机是 21:41）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| G09 | M3/花园页 | **左上角阳光余额溢出**：余额到 4 位以上，AppBar 左上角出现**竖排数字** | `SunlightPill` 的 `Container` 直接包 `Row`，AppBar `leading` 宽度有限（原 `leadingWidth` 96，扣左边距实际 ≈84px），位数一多 `Row` 放不下 → RenderFlex overflow | ① 胶囊内容包 `FittedBox(fit: BoxFit.scaleDown)`（等比缩小，任意位数都不溢出）；② `leadingWidth` 96 → **112**（注释写明「容纳 ☀ + 6 位数余额」）；③ 新增 `test/m3/sunlight_pill_test.dart` 两条（**6 位余额** `123456` 在 112 窄约束下 `takeException()` 必须为 null；4 位以内布局不变） | ✅ 已修复（**待装机复验**） |
| G10 | M3/花园页 | **点「+」加号无法添加花盆**（点了没反应，也没任何提示） | 花园页 v3 重写时**弄丢了 `economyRevisionProvider` 监听** → 别处（如扩容扣 400）改了余额后，`IndexedStack` 保活的花园页 `_balance` **仍是旧值** → `shortfall = _expandCost - _balance` 误算为正 → `affordable = false` → `InkWell.onTap` 传 **null**（连「阳光不足」提示都不弹，表现为纯「点不动」） | 在 `GardenPage.build()` 内补 `ref.listen(economyRevisionProvider, …)` → `_reload(silent: true)` 静默重载（**必须写在 `build()` 内**，`initState` 会触发 `debugDoingBuild` 断言崩溃；`silent` 避免闪全屏 loading）。**账本是准的，未改领域层** | ✅ 已修复（**待装机复验**） |
| G11 | M4/孩子端外壳 | **定时器泄漏**（测试抓出，非玄参反馈）：离开外壳后 App 时长 ticker 仍在跑 | `ChildShellPage.dispose()` 里用 `ref.read(appUsageControllerProvider.notifier)` 停表 —— 但 Riverpod 的 `ConsumerStatefulElement.unmount()` **先把 ref 标为 disposed 再调 `state.dispose()`**，所以 `ref.read` 必抛 `Bad state: Cannot use "ref" after the widget was disposed.`；而外层 `catch (_) {}` **静默吞掉** → ticker 从未取消 | ① `initState` 抓 notifier 引用存字段 `_usageCtrl`（加注释说明为什么不能走 ref）；② `_stopAppUsageCounting()` 改用该引用；③ 新增 dispose 停表用例（`UncontrolledProviderScope` + 手动 `ProviderContainer`，**排除 `ref.onDispose` 兜底**，只剩 `dispose` 自身路径）→ 修复前红、修复后绿 | ✅ 已修复（测试已锁） |
| G12 | M3/美术契约 | 出图账目与命名契约不匹配「种子通用」的新规划 | 玄参拍板「**种子通用**，幼苗/成株按物种各自出图」，原 3 级候选回退无通用层 | ① `plant_artwork.dart` 候选 **3 级 → 5 级**：`{id}_{stage}_{status}` → `{id}_{stage}` → `{id}` → `shared_{stage}_{status}` → `shared_{stage}`（**物种图恒优先于通用图**）；② 命名契约抽成公开纯类 `PlantArtCandidates`，**护栏测试与实现共用同一份**；③ 出图账目重算：总槽位 **28 → 24**（通用种子 2 + 向日葵 7 + 雏菊 7 + 仙人掌 8），**待出 18 → 17**；④ 美术清单 / 进度表数字全部对齐 | ✅ 已结案 |
| G13 | M3/花园背景 | 玄参换新背景图后，木牌热区与背景尺寸常量仍是旧值 | 背景由 1161×2560 换为 **1056×2336**（构图完全不同） | `kGardenBackgroundSize` → `Size(1056, 2336)`；木牌归一化矩形重新标定为 `Rect.fromLTRB(0.082, 0.642, 0.258, 0.722)`（源像素 x≈86.6~272.4 / y≈1499.7~1686.6）；新增**背景图资产守卫测试**（直读 PNG IHDR 比对常量，改回旧值立刻变红）；木牌弹窗按玄参拍板改名「**玩法说明**」（原「花园说明」），文案扩为完整玩法说明 | ✅ 已修复（**待装机复验**） |

## P0 缺口补全轮（同一批次）

| ID | 项 | 内容 | 状态 |
|---|---|---|---|
| G14 | 调试代码清理 | 删 `child_profile_page.dart` 的 `DEBUG 加1000阳光` 段与「调试区」标题；删 `app_router.dart` `/s1-demo` 路由 + import；删 `s1_demo_page.dart`（grep 证实 `lib/` 内 0 引用，`SunflowerCanvas`/`FeedbackOverlay` 仍被 `focus_page`/`settle_page` 使用不受影响）。新增回归用例「孩子端『我的』页不得再出现 DEBUG 入口」 | ✅ 已结案 |
| G15 | App 总时长防沉迷 | 新增 `lib/domain/services/app_usage_service.dart`（`AppUsageTick` + `advance` + `isCapReached` **唯一判定入口**）与 `lib/presentation/child/state/app_usage_controller.dart`（`Timer.periodic` 计时、切后台暂停、跨自然日清零）；`anti_addiction_service.isAppCapReached` 改为**一行委托**（**判定孪生已消除**）；外壳拦**花园/商店/我的**三个娱乐 tab，**今日/成长永远放行**（有变异测试锁住） | ✅ 已结案 |
| G16 | 纪念册埋点 | 新增 `lib/domain/services/memoir_service.dart`（`ensureWeeklySnapshot` / `recordMilestone` / `recordPraiseSent`）+ 事件名常量。口径按玄参拍板：① 计时**只算**花园/商店/我的（不含今日/成长）；② `praise_sent` 以**「家长写就记」**为 emit 点；③ 里程碑 **4 类** | ✅ 已结案 |

## 本轮校验

- **`flutter analyze`** → **0 error**（3 warning 均为既有测试文件遗留，已 git 对比确认非本轮引入）。
- **`flutter test --no-pub`** → **450 条全绿**。计数演进：412 → 435（QA 补强 +11 等）→ 447 → **450**（+阳光胶囊 2 条 +dispose 停表 1 条）。
- **QA 变异测试（本轮 17 个变异点）**：**15 个有效打红、0 严重假绿**；其中「含今日(0)/成长(1)」两个变异**都打红** = 「专注入口不可被挡」已被测试锁住。
- **G11 的用例有效性已实证**：修复前该用例红（报 `A Timer is still pending`）、修复后绿 —— **不是空转断言**。
- ⚠️ **未装机**：本轮所有改动最后一次真机验证停留在 21:41，需玄参安排 `flutter build apk --debug` + `adb -s f05bbc46 install -r` 复验 G09 / G10 / G13。

---

# iOS 模拟器反馈轮（2026-09-24 深夜）

> 玄参不在真机旁，改为 **iPhone 17 / iOS 27.0 模拟器**验收（逻辑 402×874 @3x）。
> 玄参反馈两条：① 点「+」加盆**仍无响应**（G10 的修复没治到根）；② 点已种植物弹出
> 的养护面板**溢出**（黄黑警示条贯穿全屏，附截图）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| G17 | M3/花园页 | 点「+」加盆**仍然没反应**（G10 修复了数据陈旧，但没治静默点击） | `ExpandPotSlot` 里 `onTap: (affordable && !busy) ? onTap : null` —— **阳光不足时点击被拦成 null**，而页面层 `_confirmAndExpand` 早已写好兜底提示（SnackBar「阳光不足，还差 N ☀」），永远调不到；且 `garden_pot_layout_test.dart` 还把「点了没反应」**锁成了预期行为**。模拟器是新数据（余额 0）→ 必然走这条路径 | `onTap: busy ? null : onTap` —— 阳光不足**仍回调**，分因提示由页面层兜底（文案升级为「阳光不足，还差 N ☀ —— 去专注赚阳光吧」）；busy 防连点保持拦截；测试断言同步改为「点击仍回调」 | ✅ 已修复（模拟器待玄参复验） |
| G18 | M3/养护面板 | 点已种植物 → 养护面板**右侧黄黑溢出条贯穿全屏**（附截图） | `PlantArtwork` 命中美术资源时 `Image.asset` **无显式宽高** → 按**原图逻辑尺寸**布局（画布 1200×2000 @3x → 400×667pt）。草地格子外层有 tight `SizedBox` 兜住所以没事；`PlantCard(size: 44)` 头部 Row 是 **loose 约束** → 必炸。**探针实测：`A RenderFlex overflowed by 870 pixels on the right`，Row size `342×2000`（高度=画布原高）**。真机此前没炸只因美术图接入后没人点开过养护面板 | ① `PlantArtwork` 内 `Image.asset` 包 `SizedBox(width: size, height: size)`（tight 约束下被外层覆盖、草地行为不变；loose 约束下提供安全上限）；② 顺手修养护按钮 label 加 `maxLines: 1` + 「5 ☀」→「5☀」（iOS 字体略宽，emoji 单独换行掉底） | ✅ 已修复（探针复跑实证 0 overflow） |
| G19 | M2/家长端 | 家长赠予 **30 阳光，孩子端「没收到」** | ⚠️ **不是同步 bug**：`kParentGiftDaily = 20`（PRD §4.5 当日赠予 ≤20）→ 赠 30 被 `dayTotal + amount > 20` 直接 return，旧实现只弹一条**一闪而过的 SnackBar** → 家长以为赠成功了，实际一分没入账（**静默失败**，与 G17 同款教训）。同步链路（append + `economyRevision++` + 孩子端 listen）本身完整 | 弹窗**先显示**今日/本月已赠与剩余额度；`StatefulBuilder` 实时校验 → 超额即红字「最多可赠 N ☀」+ **「赠予」按钮禁用**（点不下去）；额度耗尽直接分因 SnackBar 不弹窗；成功后提示含剩余额度；二次校验保留防绕过。⚠️ **日上限 20 是 PRD 口径，未擅改**（属产品决策，待玄参拍板） | ✅ 已修复（模拟器待复验） |
| G20 | 调试设施 | 玄参要求把「DEBUG 加1000阳光」**加回来**（昨晚 P0 清理时删掉的） | 删除后调试不便（刷余额只能靠赠予，而赠予有日上限 20） | 加回至「我的」页底部，但**升级为受 `kDebugMode` 约束**（release 自动不渲染，不必再担心「提审前忘了删」）；且加完后**自增 `economyRevisionProvider`**（旧版只 `_reload()` 本页 → 花园胶囊/商店仍显示旧值）。测试：`child_shell_app_cap_test` 的「不得出现 DEBUG」改为**源码守卫**（正则断言 `if (kDebugMode) … DEBUG 加1000阳光`；widget 测试恒 debug 无法直接断言 release 行为）+ 新增「点按钮真的入账 1000」（spy 账本记录 append 金额） | ✅ 已完成（452 全绿） |

## 本轮校验

- **探针法（本轮最重要的调试手段）**：无模拟器点击能力（`simctl` 无 tap、osascript 无辅助功能权限）
  → 写**临时探针入口** `lib/garden_probe_main.dart`（复用主 App DI 读模拟器里玄参种的真实植物，
  启动后自动弹 `PlantCareSheet`），`flutter run` 的 stdout 直接吐出溢出报告（含 widget 链）。
  **修复前：overflow 870px；修复后：0 异常 + 截图确认面板正常渲染。探针已删。**
- **⚠️ widget 测试抓不到 G18**：`flutter test` 环境 `AssetManifest.loadFromAssetBundle` 读取失败 →
  `PlantArtwork` 静默走自绘占位 → 「命中美术图才溢出」在测试里 `takeException()` 恒为 null（假绿）。
  已新增 `test/m3/plant_care_sheet_iphone_test.dart`（iPhone 17 402×874 渲染真实 GardenPage + 弹面板）
  作为占位路径回归；**真验证靠探针实跑**。
- **`flutter analyze`** → **0 error**；**`flutter test --no-pub`** → **451 全绿**（450 → +1）。
- 正式构建（main 入口）已装 iPhone 17 模拟器并启动，玄参可继续验收。

### 深夜追加：G19 赠予静默失败 / G20 调试入口加回

- **`flutter analyze`** → **0 error**；**`flutter test --no-pub`** → **452 全绿**（451 → +1 调试入口入账用例）。
- G19 的关键结论：**「孩子端没收到」≠ 同步坏了**。排查时先确认**动作到底有没有成功入账**
  （本例是日上限 20 直接 return，只留一条一闪而过的 SnackBar）。
  → 通用纪律：**任何「被规则拒绝」的操作，都必须可见地拒绝**（禁用按钮 / 弹窗内实时报错），
  不能只靠一次性 SnackBar。
- G20 的关键决定：调试入口**不再靠人工记得删**，用 `kDebugMode` 让它 release 自动消失；
  测试改用源码守卫锁住这条约束。

---

# 成株后循环玩法 Batch 1 轮（2026-09-27，分支 `main`，✅ **已提交**：`4ae7a58`）

> 落地「成株后循环玩法 Batch 1」：复开花双档节奏（普通 7/14、精品 ×1.5）+ 花期双阶段奖励（48h 气泡手动收集）+ 物种表改版（8 物种 / 稀有度两档 / 死亡全损 / 月光兰首购）+ 奖励物图标化 & 掉落即定奖（C16）。口径见宪法 **C15 / C16** 与 `docs/成株后玩法_Batch1_PRD.md`。
> 本轮修掉的两个缺陷：

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| B-NEW-1 | M3/花园页 | 点击「48h 奖励气泡」**崩溃**：`SqliteException(1555): UNIQUE constraint failed: pending_bloom_rewards.id` | DAO 对 `PendingBloomRewards` 用**裸 `insert`**，而内存 Fake 实现走 **upsert** 语义 → 真机重复写入同一 pending（同 id）时主键冲突崩溃；**两侧语义不一致**（测试环境的 Fake 掩盖了真机 SQLite 行为） | DAO 改为 **`insertOnConflictUpdate`**（与 Fake 的 upsert 语义对齐）；补回归用例覆盖「同 id 重复写入」 | ✅ 已修复（待真机/QA 复验） |
| DEF-1 | M3/植物成长 | **盛开次数被静默清零**：`bloom_count` 意外归零，复开花档位 / 节奏判定随之不稳 | `_maybeRecover`（枯萎恢复路径）重建 `Plant` 时**漏传 `bloomCount`** → 恢复后 `bloomCount` 回到默认 0（重建时漏参比 `copyWith` 清空更隐蔽） | `_maybeRecover` 重建 `Plant` 时**显式带上 `bloomCount`**；新增回归测试断言「枯萎 → 恢复后 `bloomCount` 不变」 | ✅ 已修复（+ 回归测试） |

**本轮口径关联**：死亡全损（废止 `kPlantDeathRefundRate`）/ 月光兰首购 400 阳光・其后碎片 / 满 8 片手动解锁废止（改花园页按物种直接兑换）——详见 `口径裁定表_v1.md` **C15**；**奖励物图标化 + 掉落即定奖**（`pending_bloom_rewards` +3 列 `reward_sunlight`/`reward_fragments`/`reward_species_id`、schemaVersion **11→12**、花谢自动到账提示、碎片对外改名「植物碎片」）——详见 **C16**。

---

# 养护动效序列帧 + 花园背景音轮（2026-09-28 ~ 09-29，分支 `main`，✅ **已提交推送**：`5b1cf49`）

> 玄参交付 7 物种开花图 + 向日葵三段成长序列帧 + 浇水/施肥帧 + 音频，要求接入并按相机/中央卡演出。三轮模拟器/真机反馈后修复 7 处。口径见宪法 **C18** 与 `docs/美术资源_序列帧与音频命名规范_v1.md`。

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F41 | iOS 构建 | 调试按钮报 `OSStatus -34018`（keychain 解锁失败，App 起不来） | 构建误加 `--no-codesign` → 产物无签名 → keychain 不可访问 | 去掉 `--no-codesign`，走默认 adhoc 自签 | ✅ 已修复 |
| F42 | 美术接入 | 只听到水/肥音效、看不到帧，仍是旧粒子；花盆随帧上下移动 | ① `pubspec.yaml` 的 `flutter.assets` **目录声明不递归** → `grow/sunflower/*`、`care/*` 子目录帧未进包；② 旧 overlay 自绘带盆植物副本且错位 → 花盆跳动 | ① 改登 **5 个叶子目录**（`assets/fx/grow/sunflower/{seed_to_sprout,sprout_to_adult,adult_to_bloomed}` + `assets/fx/care/{water,fertilize}`），新增 `fx_frame_assets_guard_test` 护栏；② **整体删除 overlay 的 plant 层** | ✅ 已修复 |
| F43 | 动效 | 浇水/施肥「一闪一闪」、落点掉到花盆底部而非根部 | ① 720 PNG 逐帧重解码白屏 → 闪烁；② 旧「底边对齐格底」定位 → 帧掉到盆底 | ① `precacheFxFrames` 预载 + `gaplessPlayback`；② 几何重定位：盆口 = 画布 0.659 高，水柱末端 x=0.21、肥 x=0.31，帧宽 1.15×格宽（允许越界），根 Stack 改 `Clip.none` | ✅ 已修复 |
| F44 | 动效 | 进化（开花/成长过渡）动画**没播** | 旧设计在目标花盆格上放大 1.4×，格子太小看不清、与底层花盆重叠显乱，且实际未触发 | 改为**屏幕中央焦点卡**（`GrowthFxOverlay`）：奶油渐变底 + 金色径向柔光 + 阳光黄胶囊标题，弹入 → 播放 → 300ms 整卡淡出 | ✅ 已修复（玄参 2026-09-29 验收「可以」） |
| F45 | 音频 | 花园背景音**从没响过** | `AudioService.applySettings({soundOn,bgmOn})` 全项目**零调用** → `bgm_on` 默认 false 永远不播；且存量库 `bgm_on=false` | ① 接线：外壳 `initState` 读设置后调 `applySettings`；设置页改完即时调；② `bgm_on` 默认 **false → true**；③ v12→v13 迁移把存量 `bgm_on` 翻 true；④ 新增 `startGardenAmbient` 每 30s 循环 `background.mp3` | ✅ 已修复（真 bug） |
| F46 | 美术 | `tools/normalize_plant_art.py` 误把向日葵萎/死 6 图二次缩放（已归一化图被误伤） | 脚本无「防重跑」保护 | 加防重跑：无 `_originals` 备份且已是 1200×2000 则跳过；6 图已从 git 恢复 | ✅ 已修复 |
| F47 | UI | 成长卡片**纯白底不好看** | 旧 `growth_fx_overlay` 用纯白卡 | 重做为「奶油阳光风」中央焦点卡（#FFFDF7→#FFF2D9 渐变 + 暖黄描边 #FFE0A3 + 暖棕阴影），与 App 马卡龙/奶油语言一致 | ✅ 已修复（玄参验收通过） |

**本轮校验**

- `flutter analyze` → **0 error**
- `flutter test --no-pub`（摘四个代理变量）→ **663 全绿**（645 基线 + 新增：`fx_frame_assets_guard`（叶子目录/帧计数/命名/音频/8 图尺寸）/ `growth_fx_overlay` 3 / `migration_v12_to_v13` 4 / `care_effect_overlay` 更新）
- 资产落位：`assets/audio/bgm/background.mp3`、`assets/audio/sfx/{grow_*,care_water,care_fertilize}.mp3`、`assets/fx/grow/sunflower/{seed_to_sprout,sprout_to_adult,adult_to_bloomed}/frame001..025.png`、`assets/fx/care/{water,fertilize}/frame001..025.png`、`assets/plants/species_*_adult_bloomed.png` ×8
- iOS 模拟器（iPhone 17，无 GUI，用 `xcrun simctl` 装启）已装最新奶油卡版；Android APK 仍为旧包、真机未连

---

# 专注/结算页体验修订（2026-09-30，分支 `main`，✅ **已提交推送**：`fb104b1` + `0af3c17` + `fa441e3`（C24/F56）+ `e8ee466` + `7710ed4`（C25/F57））

> 玄参真机验收专注页序列帧（C21）的 4 条反馈：专注静音拍板、构图优化、结算页三问题、欢迎音无声。口径见宪法 **C22**。

| ID | 模块 | 现象 / 报错 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| F48 | 音频 | 离席回来 welcome 动画正常但**无声**（settle 音正常，排除 soundOn/素材问题） | app 刚从后台恢复时音频会话尚未就绪，首次 `play()` 被系统静默吞掉（catch 吞掉无感知） | `AudioService._playSfx` 首败后延迟 600ms 重试一次（仍静默降级） | ✅ 已修复 |
| F49 | 结算页 | settle 动画帧**无限循环**但音效只播一次（6.09s 音 vs 36 帧同速循环 → 失同步感） | C21 按旧口径把 settle 接成 `loop:true` | 玄参拍板「播放一次就可以」：`loop:false + holdLastFrame:true`（新参数：播完停末帧常驻，与音效同起同止） | ✅ 已修复 |
| F50 | 结算页 | 横屏进入结算页 `BOTTOM OVERFLOWED BY 267 PIXELS`（截图实证） | 专注页锁横屏，结束时只「复位方向」（=跟随传感器），手机横持则保持横屏；竖版结算页 Column 超高 | `settle_page.initState` 强制 portraitUp/Down；另加 `LayoutBuilder+SingleChildScrollView+IntrinsicHeight` 滚动兜底 | ✅ 已修复 |
| F51 | 结算页 | 结算页纯黑背景生硬；自制「光回罐+阳光罐」卡与帧内特效重复 | C21 保留了旧矢量时代的特效卡 | 删 `_LightBackToJar`/`_Jar` 及说明小字；背景升级为与专注页一致的深蓝紫渐变 + 暖金光晕（参考潮汐「深色沉浸+层次渐变」） | ✅ 已修复 |
| F52 | 结算页 | <5 分钟短专注（net==0）结算中央回到系统默认矢量向日葵，与正式庆祝帧视觉割裂（孩子困惑「换图了」） | `settle_page.build` 原判定 `net > 0` 才播 settle 序列帧，net==0 走默认花 | 方案A：改为 `settlement != null` 才播 settle 帧——短专注也播（画面统一）；音效仍只在 net>0 播（短专注静音）；仅深链 `settlement==null` 才回退默认花 | ✅ 已修复 |
| F53 | 专注页 | 1/3 收集阳光时文案「我去把它放好。」以底部白色横条压在向日葵身上、遮挡角色 | 旧 `FeedbackOverlay` 为屏幕底部横向白底圆角条 | 重写为「向日葵说话气泡」：暖黄奶油底+深棕字+左下小尾巴指向花心，锚定花头右上，不遮挡；lvl2 文案后修订为「太好了，又收集到阳光了。」 | ✅ 已修复 |
| F54 | 专注页 | 离席≥30s 回来的「欢迎回来」用独立顶部金色大字，与向日葵重叠/压住角色 | 欢迎回来走独立 `Text` 块而非气泡层 | lvl3 现也出气泡（`_bubbleText` 增 `lvl3⇒'欢迎回来'`）；`focus_page` 删独立金色大字块，统一走 `FeedbackOverlay` 右上角气泡，3 秒消失逻辑不变 | ✅ 已修复 |
| F55 | 专注页 | 说话气泡初版被 `Align.topRight` 推到屏幕最右缘，离居中向日葵太远，不像向日葵说的话 | 气泡定位在屏幕边缘而非角色旁 | `feedback_overlay` 去内部 Align/Padding（只渲染本体）；`focus_page` 中部 `Center+SizedBox(s×s)+Stack`，气泡 `Positioned(top:s*0.04, left:s*0.92)` 锚花头右上外沿（随缩放联动），尾巴指向花心 | ✅ 已修复 |
| F56 | 专注入口页 | 预设时长胶囊「点击的时候来回变动」——选中某档后胶囊位置跳动、整排排列不稳（玄参 2026-09-30） | 旧用 `Wrap` 流式排布：选中态会插入打勾图标 → 胶囊变宽 → **触发重新换行（重排）** | 改为**固定三排等宽**布局 `_DurationRow` + `Expanded`（15-20-25 / 30-45-60 / 自由-自定义），胶囊宽度由 `Expanded` 锁定，选中不再引起任何重排 | ✅ 已修复 |
| F57 | 专注页 / 结算页 | 自由专注下**今日额度用完后全程零提示**：孩子不知道已不再产阳光，只有结算才发现「时长够却没阳光」（C24 遗留边界） | 额度收口只在入口（灰档 / 开始前截断）与结算（硬截断）两处，**专注进行中没有任何反馈** | 玄参拍板「轻提示、不打扰、**不加定时器**」：判定**复用专注页既有每秒 `_ticker`**（`_maybeShowQuotaHint()`），命中即在**屏幕左上角**淡入暖黄小卡（不遮挡居中向日葵），驻留 `kFocusQuotaHintSeconds=8` 秒后淡出、**整场仅一次**；判定抽为公开纯函数 `focusQuotaExhausted`；超额的完整说明放**结算页**（取 `settlement.capped` + `rawS` 显示「原本 X ☀️，实到 Y ☀️」） | ✅ 已修复（✅ **已提交**：`e8ee466` + `7710ed4`） |

**同轮非 Bug 拍板（玄参）**：专注中**不放 BGM**（`focus_loop.mp3` 资产保留不使用）；专注页构图优化（elapsed 放大 46 号主视觉、向日葵 320→`kFocusStageSize=220`、底部提示半透明胶囊、双页深色渐变）。

**本轮校验**：`flutter analyze` 0 error（92 info 基线）；`flutter test --no-pub`（摘四代理）**679 全绿**（678 + `holdLastFrame` 行为用例 1）。

---

## 2026-09-30 深夜轮：入口页档位三排 / 删横屏贴士 / 自由专注

**同轮非 Bug 拍板（玄参）**：

1. **删除底部「把手机横过来…」引导贴士**——直接点「开始专注」即可，不再口头引导转横屏。
2. **时长档位固定三排**：15-20-25 / 30-45-60 / 自由-自定义；`kFocusDurationOptions` 由 `[15,20,25,30,45]` 增至 `[15,20,25,30,45,60]`（补 60 档）。
3. **新增「自由」档（自由专注）**：不预设时长、**不自动结算**，孩子自己决定何时结束；计时照走、每日额度与防沉迷约束仍在。落库 `plannedMin=0`（`plannedMin==0` 在结算 / 成长项 / 完美日各处既有守卫天然兼容）。
4. **「提示音效」开关保留不动**——该开关实际控制收集阳光 / 欢迎回来 / 结算庆祝音效；删除会导致这些音效**默认常响**（仅家长端可关），故维持现状。

**实现落点**：`app_constants.dart`（档位 +60）、`focus_engine.dart`（构造增 `freeMode=false`；`_advance` 到时判定加 `!_freeMode` 守卫 → 越过 planned 不自动结算，离席打断 / 产光 / 额度照旧）、`focus_page.dart`（增 `freeMode`；自由模式引擎 `planned` 改用 `kFocusDurationDefaultMinutes`(20) **仅推导 1/3 报信节奏**；计时标签「自由专注」、隐藏「/ 计划时长」）、`app_router.dart`（`free=1` → `plannedMinutes:0` + `freeMode:true`）、`entry_page.dart`（删横屏贴士、`Wrap` → 三排等宽、增 `_free` 状态、`_start()` 自由分支跳 `free=1`）。

**护栏**：`focus_engine_advance_test` 新增 **N 组 4 条**——N1 越过 planned 不结算仍 running 且产光照旧 / N2 手动 `stop()` 出 manual 结算 / **N3 对照组：非自由模式仍自动 `timedOut`**（防改坏定时专注）/ N4 自由模式离席 320s「打断」照旧生效。

**本轮校验**：`flutter analyze` 0 error；`flutter test --no-pub`（摘四代理）**684 全绿**（680 + 自由模式 4）。

**已知边界（已于同日定夺，见 F57 / 口径 C25）**：自由模式仍是「孩子点结束才结算」+ 结算侧额度硬截断；额度用完后**不自动弹结算**（违背「孩子自己决定何时结束」），改为**专注页左上角轻提示卡 + 结算页超额说明**。

---

## 2026-09-30 额度提示轮：自由专注额度用完的告知方式

**玄参拍板（2026-09-30）**：

1. **否决「在专注页加额度看护定时器」**——自由专注的精神是孩子自己决定何时结束，软件不应替他结束，也不该常驻一个轮询定时器。
2. **只在专注页轻弹一次提示卡**（左上角、8 秒后淡出、不遮挡向日葵、不可点击、不暂停专注），**不新增定时器**（复用既有每秒 tick 判定）。
3. **超额的完整说明放在结算页**：显示「原本 X ☀️，实到 Y ☀️」，让孩子理解「不是向日葵没收，是今天的额度到顶了」。
4. **额度三处收口（入口灰档 / 开始前截断 / 结算硬截断）一个不动**——本轮只新增「告知」，不改任何扣费或截断结果。

**实现落点**：`prd_params.dart`（`kFocusQuotaHintSeconds = 8`）、`focus_page.dart`（`_maybeShowQuotaHint()` + `_FocusQuotaHintCard` + 顶层纯函数 `focusQuotaExhausted`）、`settle_page.dart`（`capped` / `rawS` 超额说明卡）。

**护栏**：新增 `test/m3/focus_quota_hint_test.dart` **6 条**纯函数用例（充足 / 差一点 / 刚好 / 超出 / 零头 <1min / 为 0）。

**本轮校验**：`flutter analyze` 0 error；`flutter test --no-pub`（摘四代理）**690 全绿**（684 + 6）。

**纪律说明**：本轮代码先于文档提交（commit `e8ee466`），文档（口径 C25 / bug F57 及本段）随后补齐 —— 玄参已明确：**「同步到 GitHub」＝先同步相关文档、再提交推送，两者同批完成**，后续不得再拆分。


---

## 2026-10-03 全项目盘点轮（资源缺口发现，**未改码**，待玄参定夺）

> 玄参 2026-10-03 要求「同步文档、保持台账与代码一致」。本次盘点用 `ls assets/{plants,rewards,fx,audio}` + 代码 grep 实证，
> 查出 **两条 690 测试全绿也测不出来的资源缺口**（不崩、不报错、静默回退）。**AI 不改码，只登记 + 出方案。**

| ID | 模块 | 现象 | 根因 / 实况 | 建议 | 状态 |
|---|---|---|---|---|---|
| **F58** | 奖励图标（头顶/掉落物） | 奖励物图标位**显示成内置矢量 `Icons`**，而非美术图标 | `lib/presentation/child/widgets/bloom_reward_icons.dart:151/154/158` **只认** `assets/rewards/sunlight.png` / `fragment.png` / `seed.png` 三张；实测 `assets/rewards/` 目录里**只有一个 `README.txt`**，清单为空集 → 回退链直接落到内置 `Icons`，**不抛异常、无日志** | 补三张 PNG 到 `assets/rewards/` 并在 `pubspec.yaml` 逐个登记叶子目录（**目录声明不递归，登父目录 = 静默不进包**，同 F42 坑）；等价于 C16「奖励物图标化」美术侧此前**并未真正落地** | ✅ **已结案（2026-11-04 实测复核）**：`assets/rewards/` 下 `sunlight.png` / `fragment.png` / `seed_common.png` / `seed_premium.png` 四张美术图均已随包；`bloom_reward_icons.dart:482` 走 `Image.asset` **优先**、**仅资源缺失才回退 `Icons`**；历史行礼包 `Icons.card_giftcard`（`:246`）是**设计内恒定矢量**，非遗漏。原「待确认图标位是否为空」的前提已不成立 |
| **F59** | 植物美术（非向日葵 6 物种） | 非向日葵物种（番茄/草莓/月光兰/星辰花/虹影蕨/珊瑚岭兰/翡翠绣球）**只有 `*_adult_bloomed.png` 一张**，`sprout` / `adult` 各状态（growing / wilting / dead）**全无图** → 回退到⑥自绘占位 `[PlantPlaceholderArt]`（简笔绿块 + emoji） | 出图只覆盖了「开花态」；种子期靠 C20 三张通用图兜住，**因此整条主链路看起来是通的**，掩盖了中后期缺口 | 属**出图量决策**：建议「幼苗先通用（`shared_sprout`）、成株按物种差异化」混合方案，先补向日葵以外 6 物种的成株三态 + 通用幼苗；**口径待玄参拍板**（项目决策点） | ✅ **已结案（2026-11-04 实测复核）**：`assets/plants/` 下**8 个物种目录**（sunflower / tomato / strawberry / rose / grape / moon_orchid / coral_orchid / jade_hydrangea）**每个 7 张**状态图齐全 —— `sprout`、`sprout_dead`、`sprout_wilting`、`adult`、`adult_bloomed`、`adult_dead`、`adult_wilting`；另有 `shared/` 3 张通用种子图（`shared_seed` / `_dead` / `_wilting`）。当时建议的「成株按物种差异化 + 通用幼苗」混合方案即按此落地 |

**本轮校验**：`flutter analyze` 0 error（92 info 基线）；`flutter test --no-pub`（摘四代理）**690 全绿**。
**本轮其他**：校准 `项目进度跟踪表.md`（提交数 38→**45**、测试 663→**690**、HEAD `58ce640`→`7710ed4`、补记 §1.7 五个提交、§4 美术线重盘）；
新立**「提交前文档同步纪律」**（见 `项目进度跟踪表.md` §7）——每次 push 前必须同步本表 + 进度表 + 口径裁定表 + 产品开发/软件设计文档，文档未齐不得 commit/push。

## 2026-10-03 C26 花园干扰物轮

> 实现 C26（杂草/害虫）过程中，新功能与存量测试互相作用的**三条实现级坑**，全部有测试钉死。
> 本轮校验：`flutter analyze` 0 error（97 info 基线）；`flutter test --no-pub`（摘四代理）**706 全绿**（修复前 31 条红）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F60** | `Plant.copyWith` | 测试 ③「拔草后成长恢复」失败：`copyWith(weedAt: Plant.kClear)` 清不掉字段，杂草永远在 | 「未传」与「清空」用**同一个哨兵实例**，`_resolve` 把显式清空判成「没传」→ 静默保持原值（即 `copyWith ?? this.x` 老坑的变体） | 改**哨兵三态**：`_unset`（未传，默认）/ 传入值 / `Plant.kClear`（清空）三个不同实例；`garden_weed_pest_test` 哨兵三态用例钉死 | ✅ 已修复 |
| **F61** | `GardenPot` 布局 | 干扰物浮标接入后，「空盆与有植物盆图片框等大」测试红（83.7 vs 139.5，恰为 5:3 倒置） | 植物图从「紧约束 SizedBox 直包」改成 `Stack(fit: StackFit.loose)` 子级后失去紧约束，占位图按**自身逻辑尺寸**布局（测试环境无真图，回退占位） | 植物图改 `Positioned.fill` 钉满紧约束框，浮标仍走 `Positioned` 叠加（不占布局高度）；几何契约与改造前完全一致 | ✅ 已修复 |
| **F62** | 存量测试回归 | C26 接入后全量 **31 条红**：GardenPot 新 required 回调 2 文件编译失败；成长/奖励类测试的精确天数与「结算零消耗」断言被打红 | ① 干扰物 roll 走主随机源，消耗随机数且可能 roll 出杂草 → 成长暂停、盛开分支被跳过（seed=2 实证）；② 固定种子治标不治本（序列跑久了必命中 40%/25%） | 服务构造器加独立 `Random? weedRandom` 注入点（默认与 `random` 同源，生产行为不变）；存量测试注入 `NoHitRandom`（`test/helpers/no_hit_random.dart`，`nextDouble()` 恒 0.999…，永不命中、不耗主序列） | ✅ 已修复 |
| **F63** | iOS 模拟器钥匙串 | 点击家长空间 → `PlatformException(-34018, "A required entitlement isn't present")` | ① 项目从无 `.entitlements`，`flutter_secure_storage`（PIN 哈希）在 iOS 缺 **Keychain Sharing** 权限；② 首次修复后又失效：给模拟器装的包是 **`--no-codesign` 构建**（禁签 → entitlements 根本不进 App）；③ `$(AppIdentifierPrefix)` 在模拟器 ad-hoc 签名下展开为空 → 条目被打包工具剥离 | 新建 `ios/Runner/Runner.entitlements`（keychain-access-groups **硬编码** `6NW722K2GN.com.sunflowertime.app`）+ `pbxproj` 三个 Runner 配置加 `CODE_SIGN_ENTITLEMENTS`；模拟器构建**禁止 `--no-codesign`**。验证：`otool -s __TEXT __entitlements`（新 Xcode 由链接器嵌 entitlements 进该段，签名 blob 空属正常）。⚠️ 手动重签 .app 会 launch 失败，勿做 | ✅ 已修复（玄参 2026-10-03 真机确认） |

## 2026-10-03 除草 / 除虫动效轮（C27）

> 玄参真机验收除草/除虫动效过程中发现的两条缺陷，全部修复并复验通过。
> 本轮校验：`flutter analyze` 0 error（info 基线）；`flutter test --no-pub`（摘四代理）**718 全绿**（+2 条帧契约护栏）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F64** | 花园清除演出 | 点杂草后**草瞬间消失**，除草动画播在空盆上（玄参：「应该动画播完了之后再消失」） | 「写库 + 延迟 UI 刷新」的草地刷新有**两条独立触发路径**：`_run` finally 内部静默刷新 + `economyRevisionProvider` 的 `ref.listen` 监听。第一版只挡了内部刷新，监听路径仍把草在动画开播前移除 | 加 `_suppressReload` 抑制闸门**同时压制两条路径**：写库阶段置 true → 动画播完 → 浮标淡出 300ms → 解锁并 `_reload(silent)`。⚠️ 凡「写库 + 延迟 UI 刷新」的动效流程，必须同时挡两条路径，只挡一条必然漏 | ✅ 已修复（玄参复验通过） |
| **F65** | 清除成功飘字 | 「除草成功，阳光+1」**显示不全**（窄格截断成省略号）；且玄参要求「阳光」用图标不是文字 | 飘字是单行 `Text` + `TextOverflow.ellipsis`，花盆格窄时被截断；纯文字无图标 | ① 内容改富排版「文字 + 阳光美术图标（`assets/rewards/sunlight.png`，缺失回退内置图标）+ 数字」；② 胶囊外套 `FittedBox` 等比缩放，超宽整体缩小不再截断；③ 起始位置上移到花盆格垂直中心（玄参「出现位置在花盆口上方一点」） | ✅ 已修复（玄参复验通过） |

## 2026-10-03 休息节奏计时轮（F66）

> 玄参真机反馈：完成 2 场专注后锁屏离开 20 分钟，回来点专注仍被要求「休息满 10 分钟」。
> 本轮校验：`flutter analyze` 0 error（info 基线）；`flutter test --no-pub`（摘四代理）**726 全绿**（+8 条 F66 单测）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F66** | 防沉迷·休息节奏 | 第 2 场结束后锁屏离开 ≥10 分钟，回来点「开始专注」仍弹**满 10 分钟**休息倒计时；杀进程后同样复发 | ① `restRequired` 按「今日完成场数 % 2 == 0」判定无误；② `restSatisfied` 是**内存 StateProvider**，唯一置 true 途径 = 休息页本地 `Timer.periodic` 走完；③ **Timer 只在休息页打开且 App 前台时走**——锁屏/切走期间计时冻结，真实休息时长不被计入；④ 标记不落库，杀进程即丢 | **墙上时钟推导，零 schema 变更**：休息义务起始基准 = 今日最后一场完成会话的 `end`（触发场结算时刻）。`AntiAddictionService` 新增 `lastCompletedSessionEnd` / `restNaturallySatisfied`（结束至今 ≥ restMinutes → 自动放行）/ `restRemaining`（剩余 = restMinutes − 已流逝，基准缺失回退完整时长安全侧）三个纯函数；`entry_page._start` 传入「内存标记 OR 自然满足」；`rest_page` 打开时按墙上时钟校正剩余秒数。休息的本质是眼睛离开屏幕——待在休息页、锁屏、切走都算休息；幂等、杀进程不丢 | ✅ 已修复（8 条单测钉死；待玄参真机复验） |
| **F67** | 音频·花园氛围音 | 花园背景音（ambient `background.mp3`）播放中，浇水/施肥/除草音效一响，**背景音被打断**且养护结束后**不再恢复**（静默直到离开花园） | ambient 与 SFX 在 `AudioService` 内虽是**独立 just_audio 播放器**，但共享同一 iOS 音频会话：SFX 播放器启动触发会话激活/重配 → just_audio 默认打断处理把 ambient **暂停**，而原逻辑**无任何续播机制**（`_ambientPlaying` 翻 false 后只剩花园页 30s 定时器兜底，会话激活混乱时甚至一直静默） | **自愈监听**：`_playGardenAmbient` 首次拿到播放器时挂 `playerStateStream` 监听——花园 tab 可见（新闸门 `_ambientShouldPlay`）且设置开启期间，凡「应播而未播」的**非自然暂停**（paused/idle，非 completed）→ 1s 节流后从头续播；配套 `_ambientReloading` 主动重载窗口守卫（防止把自己的主动 stop 误判为打断）、`stopGardenAmbient` 先翻闸门再停、`dispose` 取消订阅复位。判定逻辑收口纯函数 `ambientNeedsHeal`（4 条单测）。口径不变：ambient 仍 30s 一次、不循环 | ✅ 已修复（4 条单测钉死；待玄参模拟器复验） |
| **F68** | 花园·养护文案 | 玄参儿子给开过花的成株（复开花期 59%）施肥，预期 +3% 实际 59%→60%（实为 +1.2% 截断显示），被当计算 bug 上报 | **数值链路无误**：复开花增量走 Batch 1 拍板的 `kRebloomFertilizeProgressGain=0.012`（复开花放缓口径）；真 bug 是按钮/帮助文案**写死首花增量**（「施肥 +3%」「浇水 +1%」），复开花（普通/精品）植物显示的承诺与实际涨幅不符 | 玄参拍板**方案 A（修文案不动数值）**：`PlantGrowthService` 新增**公开单点口径** `careProgressGain({bloomCount, isPremium, firstGain, rebloomGain})`（私有 `_careProgressGain` 改为委托它）；`plant_card` 按钮、帮助浮层改走单点——首花标 +1%/+3%，复开花标 +0.8%/+1.2%（精品再 ÷1.5），与落库增量恒等；帮助浮层加「花谢后重新养时增量会小一些，看按钮上的实际数字」括注；3 条单测钉口径 | ✅ 已修复（文案随单点口径；待玄参模拟器复验） |
| **F69** | 护眼·结算页接线（C28 交付缺口） | 专注页已传 `SettleArgs.eyeCarePending`，但**结算页从未消费**——场末「先护眼、后领奖励」实际未生效；`_eyeCareDone` 声明后从未赋值 | 工程交付遗漏（工程师多轮 429 中断后手工收尾，漏接此环节）：C28 §1 场末插入点只完成了一半（专注页判定 + 参数传递有，结算页消费无）；widget 测试未覆盖该接线故未红 | 本轮随「结算页显示护眼奖励」需求一并补线：① `settle_page` initState postFrame 按 `eyeCarePending` 压入 `EyeCarePage`（skipAllowed 读设置，失败安全侧放行）；② 收 `EyeCareResult` 后翻 `_eyeCareDone`、记 `_eyeCareReward`（完成 = `kEyeCareRewardSunlight`，账本由护眼卡内部写入）；③ 护眼未收口时结算数字以「···」占位（先护眼后领奖励渲染闸门）；④ 新增「护眼奖励」行（完成 `+2 ☀️` / 跳过或未触发 `0 ☀️`，玄参拍板）；⑤ 文案「收到阳光」→「收集阳光」；3 条 widget 测试钉（含 offstage finder 坑：全屏路由下结算页被标 offstage，`find.text` 需 `skipOffstage:false`） | ✅ 已修复（待玄参模拟器复验） |

| **F70** | 花园音频 | 花园页**锁屏 / 退后台**后背景音乐继续响 | 花园页 30s 氛围音定时器在后台仍触发，且退后台只 stop 不拦新请求 → 定时器把音乐重新拉起 | AudioService 加**后台挂起闸门**（`pauseAllForBackground`/`resumeFromBackground` + `_suspendedForBackground`，挂起期间 `startBgm`/`playGardenAmbient` 直接短路），child_shell_page `didChangeAppLifecycleState` 接线；新增 `audio_background_suspend_test.dart` 2 用例。**v2（玄参 2026-10-05 复测仍响）**：闸门只在播放请求入口查一次，`setAsset/seek` 几百 ms 异步间隙内退后台会在途加载把音乐拉起 → `startBgm`/`_playGardenAmbient` 改 `play()` 前**二次复查**闸门（挂起态 stop 不发声、不置「应播」标记） | ✅ 待真机（v2 后需复测） |
| **F71** | 花园音频 | 花园页**切到其他 tab**后背景音乐继续播完整曲 | 花园页靠 `TickerMode` 依赖重建判「自己可见性」并启停氛围音，但 IndexedStack 更新隐藏子树的时机不保证本页立即重建 → stop 迟到或缺失 | 外壳 `_onSelectTab` 同步写入新增 `childShellTabIndexProvider`；花园页 build 改 **watch provider 确定性推导可见性**（不再依赖 TickerMode 重建时机） | ✅ 待真机（**2026-10-07 v3 见 F81**：stop 后在途 play 竞态 → 代际 guard） |
| **F72** | 花园 UI | 点奖励**阳光图标**直接消失、无「向上飘动淡出」动效（碎片图标正常） | 格内 `CollectGhost` 挂在花盆格 Stack 里，收集成功后 `_reload` 重建格子子树（奖励条移除 → 无 key 子节点整体重挂）→ 动画元素被销毁重建、动效被打断 | 幽灵改**根 Overlay 浮层**（脱离页面重建树 + 不受格内裁剪）：点击时经 `_potKey` RenderBox 取全局矩形插入 `OverlayEntry`，0.9s 动画 + 950ms 定时器兜底双保险，dispose 显式移除 。**v2（玄参 2026-10-05 复测：点阳光图标仍直接消失，碎片正常）**：真根因是**素材缺失**——`assets/rewards/` 只有 `fragment.png` 与两个种子图，**无 `sunlight.png`**；幽灵规则「解析不到素材的图标项不渲染」→ 纯阳光奖励的幽灵整个为空。修法：`CollectGhost` 改「清单可用（非空集）但个别素材缺失 → 内置 Icon 兜底照样飘」，测试环境空集维持不渲染；真素材 `sunlight.png` 落包后自动替换（F73） | ✅ 待真机（兜底已修 + F73 素材待交付） |
| **F73** | 花园美术 | `assets/rewards/` **缺 `sunlight.png`**：头顶奖励图标/幽灵的阳光项全部走内置 Icon 兜底（F72 v2 根因） | 素材交付缺口（2026-09-27 奖励物图标化时仅交付 fragment + 分档种子） | ✅ **2026-10-06 玄参已交付落包**；pubspec 目录注册本就在，重建即全量生效（头顶图标/幽灵/价签/飘字自动换素材）。同日玄参要求「所有用到阳光图标的地方都替换」→ 今日页阳光卡、阳光来源页余额横幅、家长报告本周专注卡、玩法说明「怎么挣阳光」行四处**写死内置图标**的点也改为素材优先 + 内置回退 | ✅ 已闭环（待玄参复测） |
| **F76** | 花园动效 | 一键浇水/施肥的每盆脉冲小图标（`_PotPulse`）**显示 1s 就消失，比同播养护音效（浇水 2.90s / 施肥 3.06s）短**（玄参 2026-10-06 真机反馈） | 脉冲总时长写死 1000ms、清场定时器写死 1100ms，未与音效时长联动 | `_PotPulse` 时长改按类型取 `kCareWaterDurationMs`(2900)/`kCareFertilizeDurationMs`(3056)（与效果帧常量同源单点）；清场定时器 = 脉冲时长 + 150ms；除草/除虫（逐株另有完整效果帧）维持 1s | ✅ 待玄参复测 |
| **F77** | 花园音频 | **收集音效无声**（玄参 2026-10-06 反馈，首轮修复「填静音」后复测仍无声） | **两层根因叠加**：① 素材层——iOS CoreAudio 无法解析过短 MP3，初版 1.04s 的 `collect_reward.mp3` 报 `-11849 NotOptimized`；② **框架层（主因）——just_audio 0.9.46 `setAsset` 把 bundle 资产拷贝到 `tmp/just_audio_cache/` 并只按路径判缓存、不校验内容**，旧 1.04s 拷贝在 App 数据容器 tmp 里长期存活（simctl/应用更新不清 tmp）→ 新素材永不生效，探针实证：同字节改名 `probe_pad.mp3` 能播、原名必挂 | ① ffmpeg `apad` 填静音至 3.58s（听感不变，红线「sfx mp3 ≥3s」已入命名规范 §4.1）；② `AudioService` 冷启动首次用播放器前调 `AudioPlayer.clearAssetCache()`（官方 API，一次性清 `just_audio_cache`），保证素材永远取自当前包；探针实测清缓存后 `setAsset OK dur=3.544s → play() OK`。诊断日志（SFXDBG）已摘除，探针文件已删，原件备份 /tmp | ✅ **已修复并复测通过（玄参 2026-10-06）** |
| **F74** | 花园 UI | 左下角木牌**热区框比牌面大出不少且错位**（玄参 2026-10-06 截图反馈） | 2026-09-23 标定与实际牌面不符：旧归一化矩形底边下探 ~35px 压到栅栏、顶边高 ~13px 在草上、左边缩进牌内 ~28px | PIL 逐像素扫「浅木色」边界 + 网格目视复核：牌面实测 x 58~268 / y 1513~1652 → 重标 `kGardenSignNormalizedRect = (0.0511, 0.6451, 0.2576, 0.7102)`（含 ~5px 点按余量，320 宽屏热区高仍 ≥44）；`garden_layout_v3_test` 独立推导常量与两处硬钉值同步 | ✅ 待玄参复测 |
| **F75** | 花园动效 | 头顶奖励图标**浮动不均匀**（有时高有时低、有时快有时慢，玄参 2026-10-06 反馈） | ① `_ctrl.repeat(reverse: true)` + `sin(2πv)`：往返边界（v=0/1）处于静止点、**最大速度瞬间反向**（快/慢感）；② 各漂浮条独立控制器从 0 起步，**相位不同步**（高/低感） | 改单向 `repeat()`（v 回绕处 sin 值与导数均连续，全程匀滑）+ 所有 `_Bobbing` 按纪元时钟推导同一初相（`millisecondsSinceEpoch % 1400`），duration 恒定 → 同涨同落、重建不跳相 | ✅ 待玄参复测 |
| **F78** | 花园经济 | 点一次「催熟到成株」后**一次蹦出好几个奖励**（第一株向日葵头顶一排 7 个奖励图标，玄参 2026-10-07 截图反馈） | **旧轮 pending 永久滞留累积**：`tickAll` 先 `_advanceGrowth`（花谢回落→重新开花→**插新轮 pending**）后跑 `_autoSettleUncollectibleRewards`；旧豁免条件只看「此刻 status==bloomed」→ 重新开花后旧轮未领取 pending 被豁免（植物看起来在盛开）、滞留不结算，每轮花谢再累积一排 | 判定单点 `_isRewardCollectible(Plant?, PendingBloomReward)`：**盛开 且 `!r.dueAt.isBefore(p.bloomedAt!)`（同轮花期）** 两个条件缺一不可；顺带开花奖励改每日 8 点晨露（C30）后 pending 条数变多，此修复成为前置必要 | ✅ 代码侧多场景复验通过；⚠️ 用户真机复测待确认（疑似其测试包为修复前构建） |
| **F78（补）** | 花园经济 | 同上（催熟到成株后头顶奖励图标显示） | —（二次修订，非新根因） | **2026-10-07 二次修订**：同轮花期判定加 **1s 时钟容差**（新常量 `kBloomSameRoundToleranceSeconds`），吸收同一 tick 内的时钟抖动——`_isRewardCollectible` 的「同轮」下界由 `p.bloomedAt` 放宽为 `p.bloomedAt - 1s`，`dueAt` 落在该窗口内即视为本轮；防御性硬化，不改 C30 晨露口径 | ✅ 代码侧多场景复验通过；⚠️ 用户真机复测待确认（疑似其测试包为修复前构建） |
| **F79** | 品牌/构建 | **Android 桌面图标还是原始默认图**（玄参 2026-10-07 反馈；APP 名称中文已生效） | C27 只生成了 iOS 15 档 + 声明了 `@mipmap/ic_launcher`，**Android mipmap 5 档从未替换**（`mipmap-*/ic_launcher.png` 全是 2026-09-15 默认 544B 占位），且无 anydpi-v26 自适应图标 | sips 从 `assets/appicon/icon_1024.png` 重新生成 48/72/96/144/192 覆盖 mdpi~xxxhdpi；Manifest 引用不变（无 round/adaptive），换图重跑 `tools/` 流程即可 | ✅ 已修复，待玄参真机看桌面图标 |
| **F80** | 花园 UI | 点植物后**种植卡弹出前明显卡顿**（支付按钮要等 DB 查券，玄参 2026-10-07 反馈「同步到种植卡慢」） | `_openPlantSheet` 每次打开现场 `await` 查 `plantPaymentOptions`（含券表查询），主线程等 DB 往返 | `_reload` 末尾**预取** `_paymentButtonsCache`（speciesId→buttons，数据变化时随 `_reload` 刷新）；`_openPlantSheet` 读缓存零等待，未命中（如刚改动券）现场查兜底 | ✅ 待玄参复测 |
| **F81** | 花园音频 | **切 tab 后背景音「停一下又继续直到播完」**（F71 v2 修复后玄参 2026-10-07 复测仍挂） | **stop 后在途 `play()` 竞态**：`_playGardenAmbient` 内有多个 await 间隙（取播放器/setAsset/play），stop 发生在间隙中时，旧代码继续执行 `play()` 并**重置 `_ambientShouldPlay=true`** → 已停的氛围音被重新拉起 | **代际 guard**：`_ambientGeneration` 计数，`stopGardenAmbient`/`dispose` 递增；`_playGardenAmbient` 开头捕获 gen，**每个 await 间隙后校验**，被 stop 过一律 stop+作废、不置「应播」标记；新增 `audio_background_suspend_test` ⑥ 代际用例 | ✅ 待玄参复测（v3） |
| **F82** | 花园音频 | **首次安装后第一次进花园背景音乐不响**，切几次 tab 才响（玄参 2026-10-07 真机反馈） | **冷启动首次启动被丢弃**：首次进花园时 iOS 音频会话尚未激活 / `AudioPlayer.clearAssetCache()` 清缓存后 `setAsset` 首次异步加载未就绪，此时 `play()` 在会话未就绪时被静默吞掉；原 `_playGardenAmbient` **只尝试一次**、失败即放弃置「应播」标记 → 只能等 30s 定时器或切 tab 重建子页才补播 | `AudioService` 新增静态 `startAmbientWithRetries({start, isPlaying, shouldAbort, onAbort, maxAttempts, retryDelay})`——最多 **3 次**、间隔 **400ms** 重试启动，**每次 await 间隙校验** `shouldAbort`（后台挂起 / 花园不可见 / 代际被 stop）避免误播；`_playGardenAmbient` 改走它，且**仅在真正 `started` 后**置 `_ambientShouldPlay = true`；常量落 `prd_params.dart`（`kAmbientStartAttempts = 3` / `kAmbientRetryDelayMs = 400`）；`audio_background_suspend_test` 新增 **F82** 用例组（首次进入重试直至成功 / 不可见期间不重试） | ✅ 待玄参真机复测（F70/F71/F81 口径不破） |
| **F82（补）** | 花园音频 | **首次进花园仍不响**（玄参 2026-10-07 真机复测反馈；F82 首修后仍挂） | **设置迟到竞态 + 未记录「想播」意图**：冷启动时 `playGardenAmbient()` 在 `_bgmOn`（默认 false）判定**之后**才 return → 连「想播」意图都没记，设置随后变 true 也**无人补触发**（只能等 30s 定时器 / 切 tab 重建子页） | `playGardenAmbient()` 改为**先记 `_ambientShouldPlay = true` 再判 `_bgmOn`**（意图与开关解耦）；`applySettings` 在「`bgmOn` 转 true 且意图仍在且未在播且未挂起」时**补播一次**（`_playGardenAmbient()`）；`stopGardenAmbient()` 清意图并 ++代际。代码侧用例已覆盖（`test/m3/garden_ambient_settings_late_test.dart`，3 条） | ✅ **代码侧已修复**；⏳ **真机复测顺延**（玄参 2026-11-04 起出差，暂无法真机）—— 复测口径见文末「待真机回归」专节 |
| **F83** | 花园音频 | **养护 / 种植音效一响，花园背景音就被打断、然后重头开始**（玄参 2026-10-07 真机反馈） | just_audio 0.9.46 `AudioPlayer` 默认 `handleInterruptions: true`，同 App 内 SFX 启动即被视作音频会话打断 → 氛围音被 `pause()`，只靠 `_attachAmbientHeal`「1s 后从头续播」兜底，听感＝断掉重来 | 背景类播放器（BGM / 花园氛围音）改 `AudioPlayer(handleInterruptions: false)`（`_defaultBackgroundPlayerFactory` / `_createBackground()`）；SFX 保留默认（尊重真实系统打断）；叠加 **ducking**（`kSfxDuckAmbientVolume`=0.35，SFX 播完或 `kSfxDuckMaxMs`=5000 兜底恢复）——「背景音正常播放，或降低音量」 | ✅ **代码侧已修复**；⏳ **真机复测顺延**（玄参 2026-11-04 起出差，暂无法真机） |
| **F84** | 花园 UI / 提示 | **一键操作空计划提示仍走底部 SnackBar 且停留久**（玄参 2026-10-07 截图实证） | 该分支走 `_snack()` 而非常驻居中浮层——C32 只改了「一键成功汇总」路径，「计划为空 / 阳光不足」两条**仍是底部 SnackBar**（「两条提示路径」又一次） | 空计划 / 阳光不足分支统一改走 `_showBatchHint(...)`（根 Overlay 居中浮层，节奏同 C32：120/1000/300ms）；`_RisingHint` 增 `showSunlight`（`sunlight=0` 不渲染 ☀ 段）；其它流程 SnackBar 不动。行为级用例 `test/m3/one_click_empty_hint_center_test.dart` | ✅ 待真机复测 |
| **F85** | 花园音频 | **ducking 低压从未生效**（A 项只兑现「背景音正常播放」那一半）；**关 BGM 停不掉**在播氛围音；**每次设置同步会把在播氛围音从头重启**（QA/Edward 独立反证用例实测复现） | `_ambientPlaying` 是 `_playGardenAmbient()` 的**加载窗口**标记（起播前置 true → finally false，**稳态恒 false**），却被当作「正在发声」用于**三处**前置判断：① ducking（`_duckAmbientForSfx` 恒判 false → 死代码）；② `applySettings` 关 BGM 分支（`!_bgmOn && _ambientPlaying` 稳态永假 → 停不掉）；③ `applySettings` 迟到补播分支（`!_ambientPlaying` 稳态恒真 → 每次同步重启）。正确稳态信号 = `player.playing` | 拆成两个语义判据：`_ambientAudible`（= `player.playing && _ambientShouldPlay && _bgmOn`，用于 **duck/恢复**）+ `_ambientRunning`（= `_ambientPlaying \|\| player.playing`，用于 **applySettings**）；新增幂等位 `_ambientDucked`（防堆叠压低）；**恢复侧与 duck 侧同判据**（防压低后永久卡 0.35）。⚠️ 判据成立**依赖 just_audio 保证**：`play()` 后 `playing` 保持 true 直到 `pause`/`stop`，曲目自然播完**不翻 false**（`just_audio-0.9.46/lib/just_audio.dart` `play()` 文档 ≈:927-933）；护栏 = QA 的 `A-核心` 用例（稳态播 SFX 必须见 `volume:0.35`），premise 一旦被破坏即红。文档禁令：`_ambientPlaying` **仅表示加载窗口、禁止用作稳态判据** | ✅ 已修复（QA 独立反证 8/8 + 恢复①/恢复②/同源①/同源②；`analyze` 0 error；待玄参真机复测） |
| **F86** | 花园音频 | **冷启动首次进花园完全没声音**，要等约 30s 后才响（玄参 2026-10-07 真机反馈） | **项目从未调用 `AudioSession.instance.configure(...)`**（全仓库 grep 该调用为空）→ Android 音频会话未声明 → 冷启动**首次** `play()` 的渲染管道不启动。真机日志铁证（`/tmp/amb_r5.log`）：卡死轮 `22:52:36.620 playing=true processingState=ready` → 之后 **29.5 秒零事件、永远无 completed**；正常轮 `22:53:06.219` → `22:53:16.536` completed（实播 10.32s）→ 症状正是「不响，等 30s 定时器才响」。之所以「之后会响」：一旦有 SFX 播过（SFX 播放器用 just_audio 默认 `handleInterruptions:true` 会自行激活会话），后续氛围音即正常 | `AudioService` 新增 `_ensureAudioSessionConfigured()`（幂等守卫 `_audioSessionConfigured`，**先置位再配置**，并发只真正配置一次、失败静默不反复重试），在 `_sfx` / `_bgm` / `_ambient` 三个 getter 的**任何播放器首次使用前**调用 `session.configure(const AudioSessionConfiguration.music())`。选 `music()` 的理由：iOS 用 `AVAudioSessionCategory.playback`，BGM 应在静音模式下仍可听见 | ✅ 已修复并**玄参 2026-10-07 真机复测通过**（第 6 轮反馈原文「直接进花园，直接响了，不用等了」） |
| **F87** | 花园音频 | **并发补播自我打断**：修复 F86 后真机仍偶发不响；护栏测试 `qa_independent_round2_shell_d_test.dart`「D 关键：设置迟到补播」报 `PlatformException(abort, Loading interrupted, null, null)` | **两个 `_playGardenAmbient()` 并发操作同一个 `_ambientPlayer`**。日志实证（`/tmp/shelld.log`）：`…380460` `applySettings` 第 1 次调用判定 `lateRepay=true` → 起播#1；`…380464` **仅隔 4ms** 第 2 次调用（外壳 `child_shell_page` initState 首调 + provider 变更监听）**又**判定 `lateRepay=true` → 起播#2；`…380713` 起播#2 的 `player.stop()`（`_setPlatformActive(false)`）**打断**起播#1 正在进行的 `setAsset`（`_setPlatformActive(true)`）→ just_audio 检测到 activation 序列被覆盖，`checkInterruption` 抛 `PlatformException(abort, Loading interrupted)`（`just_audio-0.9.46/lib/just_audio.dart:1331`）→ 首播彻底失败，只能等 30s 定时器。两次都判 `lateRepay=true` 的原因：第一次是 `unawaited`，`_ambientRunning` 尚未来得及翻 true。为什么此前没暴露：既有闸门 `_ambientPlaying` **只在拿到播放器之后才置位**（`_playGardenAmbient` 内），两个并发流程都能穿过 `playGardenAmbientAndWait` 的 `skip: _ambientPlaying` 检查；F86 新增的 `await _ensureAudioSessionConfigured()` 多插入一个异步间隙，把这个既有竞态从偶发变成必现 | 新增**重入闸门** `_ambientStarting`，在 `_playGardenAmbient()` 入口**同步**置位（不能等第一个 await 之后）、`finally` 复位、`dispose()` 也复位（防残留态卡死后续起播）；真正实现拆到新函数 `_playGardenAmbientGuarded()`。该竞态路径有 **5 个调用点**（30s 定时器 / 自愈监听 `_attachAmbientHeal` / `applySettings` 迟到补播 / `resumeFromBackground` 恢复 / 花园页首次进入），全部一并被守住 | ✅ 已修复（护栏 `test/m3/ambient_d1d2_guard_test.dart` D1-v3-①/② 各 1 条，**RED→GREEN 实证**：拆掉闸门 → `Expected: <1> Actual: <3>`；恢复 → 8/8 绿）+ 玄参真机复测通过 |
| **F88** | 花园音频 | **音频素材响度全线失控（背景音被音效完全盖死）**：① 种植音效一响背景音「消失」、等 30s 才回来；② 玄参指出除草/除虫**不**打断背景音，与种植/铲除听感不同（这个观察是对的）；③ 玄参最终要求「背景音有点大，需要调小」 | **素材层响度失控，不是播放逻辑**。ffmpeg EBU R128 实测（归一化前）跨度达 **19 dB**：`shovel.mp3`（铲除）**−14.8 LUFS**/peak −0.3；`cultivate.mp3`（种植）−16.8/−6.4；`care_pest.mp3`（除虫）−18.8/−10.2；`care_weed.mp3`（除草）−21.7/−3.3；`focus_loop.mp3`（专注 BGM）−25.5/−14.7；`care_fertilize.mp3` −31.0；`care_water.mp3` −32.1；`grow_*.mp3` ×3 约 −35~−40；**`background.mp3`（花园氛围音）仅 −38.6 LUFS / peak −24.1** → **背景音比铲除音效低 23.8 dB（峰值差 peak −0.3 −(−24.1)；综合响度差 LUFS −14.8 −(−38.6) 恰为同值 23.8）** → SFX 一响就把背景音完全盖死 → 听成「打断」；除草/除虫比铲除轻 3.6~7 dB → 盖不住那么彻底 → 听成「不打断」。**这精确解释了两次听感差异。** ⚠️ 另据第五轮真机日志：D3「种植/铲除真的 pause/stop 了背景音」这个旧结论**被推翻** —— 5 次 duck 全部正常（duck → `setVolume(0.8)` → 约 4s 后 restore → `setVolume(1.0)`），**无任何一次 pause/stop**。玄参听到的「打断」实际发生在首进那 30 秒哑起播窗口内（背景音本来就是哑的） | ① **纯增益归一化**（`volume=XdB`，非动态压缩，保持波形与时长）——BGM → −26 LUFS、SFX → −20 LUFS（6 dB 层级），受峰值上限 ≤ −1.0 dBFS 约束（4 个文件封顶未达目标）；② 玄参反馈「背景音有点大」后再降 **4.7 dB** → `background.mp3` 最终 **−31.3 LUFS**（mean −37.5 / peak −16.7），比 SFX 低 11 dB（垫底但可闻），时长 10.083s **分毫未变**；③ **duck 深度 0.35 → 0.80**（−9.1 dB → −1.9 dB）：氛围音已提到 −26 LUFS，若仍按 0.35 压等于把它**重新按回听不见** → 仍被听成打断。玄参原话「背景音正常播放，**或者**降低音量」→ 保留 duck 但改为轻微让位。QA 音频测试 14 处硬编码 `0.35` 改为引用常量（单点收口）。全部 20 个 mp3 重编码为 44.1kHz / 立体声 / 192kbps，**时长全部未变**（`sfx ≥3s` 红线安全）；原件全量备份 `/tmp/audio_backup_20261007/` | ✅ 已修复（玄参 2026-10-07 第 6 轮真机复测原文：「音量就先这样吧」「种植和铲除的音量和音效也正常了，修复好了」） |

> **2026-10-08 批次**（玄参小米 14 三轮真机反馈，当日 1–4 项与改名后口径已复测通过；本批 F89–F94 除注明外均待玄参复测确认）：

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F89** | 护眼·帧播放 | 护眼卡 5 组素材 7 槽位播放中，**每次槽位切换瞬间闪黑屏**（玄参 2026-10-08 反馈；原计划玄参自行合成单帧+单音频，后改为代码侧先试） | 护眼页给播放器挂 `key: ValueKey(_slot)` → 槽位切换 = 播放器**整体销毁重建**，新组首帧异步解码期间画面空白；且下一组帧从未预热，切换瞬间必现解码 | 三层保险（代码注释标记 **B34**）：① `FrameSequencePlayer` 支持 `didUpdateWidget` 换帧组重启（不再销毁重建，旧组末帧经 `gaplessPlayback` 挂到新组首帧就绪）；② 新增 `playToken` 播放令牌——段④⑤⑥是同一组 look 帧同时长，纯内容判重会漏掉重开导致卡死（widget 测试当场抓出），令牌变化即强制重播；③ 护眼页滚动预热：播第 N 组时预解码第 N+1 组 | ✅ 已修复，**玄参 2026-10-08 真机复测通过**（原话「护眼帧不闪黑屏了，可以」），素材合成免做 |
| **F90** | 专注·音频 | 专注中有收集阳光动画、**无收集音效**（勿扰开着；玄参 2026-10-08 反馈） | **勿扰档位用错**：`setInterruptionFilter(INTERRUPTION_FILTER_NONE)`（完全静音）在 Android 会把**媒体音量一起静音**；收集/结算音效都播在勿扰生效期间 → 有画面没声音 | 档位改 `INTERRUPTION_FILTER_PRIORITY`（仅屏蔽通知/铃声，媒体照常出声），「专注期屏蔽通知」原目标不变；Dart 侧注释同步（`dnd_controller.dart` / `MainActivity.kt`） | ✅ 已修复，**玄参 2026-10-08 真机复测通过**（原话「收集阳光有音效了」） |
| **F91** | 专注·方向判定 | 首次进专注需授权勿扰 → 跳设置授权返回后，**横屏条件下一直弹「结束」提示框**，杀 App 重进才恢复 | 退后台期间方向传感器残留竖屏值 → 回前台恢复监听后，残留值触发横→竖→横循环判定，反复弹框 | `PresenceDetector` 修（代码注释标记 **B33**）：`didChangeAppLifecycleState` 回前台时**忽略后台期间的方向事件**并清挂起状态；加 **2s 再同步宽限**（`kResumeResyncGraceSeconds`）+ 宽限期后主动重探一次物理方向再武装 | ✅ 已修复，**玄参 2026-10-08 真机复测通过**（不再循环弹框） |
| **F92** | 结算·演出 | 专注到时 → 护眼 → **直接进结算页**：看不到向日葵结算动画帧、听不到结算音效 | 两个根因叠加：① 结算动画/音效在护眼卡**背后播完**（被全屏护眼卡覆盖）；② 专注页 `dispose` 里释放音频服务，把刚起播的结算音效杀掉 | ① 到时结束新流程：**3s 过渡（横屏）→ 护眼卡（横屏）→ 护眼结束才转竖屏**进结算，结算演出不再被遮挡；② 移除专注页 dispose 中的 `audioServiceProvider.dispose()`（结算音效不被杀）；③ `SettleArgs` 新增 `eyeCareReward` 直达展示，护眼奖励数字不再依赖时序 | ✅ 已修复，**玄参 2026-10-08 真机复测通过**（原话「护眼结束后，有结算动画和结算音效」） |
| **F93** | 花园经济 | 第一株向日葵（pot 0）**一次蹦出 33 个产物图标**（早上 8 点自然晨露刷新触发，非调试直接产生） | **拉真机加密数据库实锤**：该株调试催熟 33 次开花（`bloom_count=33`），C30 晨露登记对「同株 + 同 8 点槽位」**无去重** → 每次催熟把未来 3 个槽位各登记一遍，10/8、10/9、10/10 各 33 条共 **99 条未领取**；今早 8 点 33 条同时到期 → 头顶堆 33 个图标。对照组 pot 1（自然开 1 次花）完全正常 | 双修：① **登记去重护栏**——`_enqueueBloomRewards` 对同株 + 同槽位 + 同档位的未领取行只登记一次（催熟多少次都不翻倍）；② **v16→v17 数据迁移**——首次启动自动清理存量重复（每槽位保留 1 条、金额不合并；已领取历史账与阳光账本一律不动），真机 99 条自动收敛回 3 条；配迁移测试 + 去重回归测试，既有 14 个迁移测试版本断言 16→17 | ✅ 已修复（代码侧 105 例迁移链测试全绿）；**✅ 玄参 2026-10-09 复测通过**（原话「花园也的bug现在看是暂时修复了」） |
| **F94** | 护眼·出口口径 | **没走完护眼流程手点「完成休息」直接发 +3 奖励**（玄参 2026-10-08 第三轮反馈：需二次确认、确认跳过无奖励、卡上明示 + 爱护眼睛提示） | 主按钮 `onPressed` 无条件按 completed 处理——未走完也发奖励，孩子可绕过护眼白拿阳光 | 新口径（玄参拍板）：① 主按钮**定名「跳过护眼休息」**（自然走完时系统自动收口，主按钮实际语义 = 提前结束 = 跳过）；② 未走完手点 = **视同跳过**：弹二次确认卡（`kEyeCareEarlyFinishTitle/ConfirmText`，明示无奖励 + 爱护眼睛提示），确认后按 skipped 退场（无奖励、不写账本）；③ 家长禁跳时点击无效弹「不可跳过，请爱护眼睛」；④ 只有末槽播放回调 / 兜底保险丝的自然收口才是 completed 发奖励；新文案常量 4 个单点 `prd_params`，eye_care_page_test 完成休息组重写 2 例 + 家长禁跳组补断言，settle_eye_care_test 3 处写死文案改常量引用 | ✅ 已修复（analyze 基线一致；**896 全绿**）；⚠️ 真机复测待玄参下班后确认 |
| **F95** | 结算·音频 | **短专注（如专注 7 秒手动退出）结算页只有动画帧、没有结算音效**（玄参 2026-10-08 反馈） | 历史口径残留：B32 让 settle 序列帧在有结算数据时**始终**播放（含 net==0 短专注），但 `initState` 的音效播放仍被旧条件 `settlement.net > 0` 门控 → 画面庆祝、声音静音，视听不一致 | 音效条件与动画对齐：`settlement != null` 即播 `focusSettle`（`_soundOn` 静音开关仍由 `playSfx` 内部统一拦截）；同步修正 B32 处注释口径 | ✅ 已修复（analyze 基线 110 一致）；⚠️ 待玄参真机复测 |
| **F96** | 专注·护眼触发 | **20 分钟专注走到「19 分多」向日葵就进入护眼休息**（玄参 2026-10-08 反馈，怀疑跨场计时累计） | **非缺陷（拉真机加密数据库实证）**：① 护眼场内触发＝本场独立计时（引擎每场 initState 新建、`_eyeCareBaselineFocusSeconds` 归零），且触发值（`actualFocusMin`）恒 ≤ 显示值（`elapsed`），「显示 19 分多就触发 20 分钟间隔」在代码层不可能；② 当日 19:13 场墙钟仅 5 分 29 秒、实际专注累计 20.01 分钟 = **中途按了 3 次 debug 快进（+5 分钟/次）**，显示从 ~19:32 爬到 20:00 约 28 秒 → 到时结束 → 3s 过渡 → 护眼，玄参在「19 分多」瞥了一眼、28 秒后护眼出现，感觉像提前；③ 19:30:00 `eye_care_break +3` 挂在 19:28 场（3s+63s 与 87s 墙钟分秒吻合）。**真解释：debug 快进让墙钟 ≪ 专注钟** | 无需改代码；向玄参还原时间线说明（快进跳变 + 场末护眼按 20:00 整点触发） | ✅ 关闭（非缺陷，数据实证） |
| **F97** | 专注·离席暂停 | **娃点「再坐一会」后抱着竖屏手机走开 → 确认卡不再弹、专注计时一直走**（玄参 2026-10-08 反馈；娃离座习惯把手机竖起来） | B31 旧口径「resume 后需先回横屏才能再次触发」的洞：点「再坐一会」→ `_resume()` 只 resume 引擎，`_portraitFired` 仍为 true → 手机一直竖着（无 landscape 事件）永不重武装；专注页常亮（Wakelock）连灭屏离席都不触发 → 引擎一直 running 计时。弹卡时暂停（`_engine.pause()`）/ 结束 / 再坐会恢复三个动作本身 9 月起就已实现 | `PresenceDetector` 新增 `rearmPortrait()`（仅复位 `_portraitFired`，不起定时器）：`_resume()` 时调用。点完「再坐一会」后：放回横放 → 无感；**抱着竖屏手机走开 → 移动产生 portrait 事件 → 1.5s 去抖后重新弹卡 + 暂停**；静止竖持（拿着看）不产生事件 → 不连环弹卡。测试 presence_detector_test 新增 C1（重武装后竖屏重触）/C2（未重武装维持 B31 不重触对照） | ✅ 已修复（analyze 基线 110 一致）；⚠️ 待玄参真机复测 |
| **F98** | 成长·任务奖励 | **成长页任务「去专注」完成后，结算页只有专注奖励和护眼奖励，没有任务奖励**（玄参 2026-10-08 晚反馈） | **拉真机库实证：后端链路完整走通**——19:28 场（session 253a0450）check_in 已创建且 `status=0(verified)`、账本 `task_checkin +6`、余额含此笔；联动项奖励按 2026-09-21 冻结口径 = 最少专注分钟 × 40%（15×0.4=**6**，非家长配置的 12）。**真问题 = 展示层级太弱**：任务奖励只是「拥有阳光」下方一行金色小字（需滚动且易漏看），被当成「没发」 | 「任务奖励」升级为与「护眼奖励」同级的正式数据行：verified → `+6 ☀️`（实发 granted）、rejected → `0 ☀️`；金色说明行（带任务名）保留。新增 settle_task_row_test 3 例（verified / rejected / 无联动项不渲染） | ✅ 已修复；⚠️ 待玄参真机复测（另请裁定：联动项 40% 口径是否改为足额发家长配置值） |
| **F99** | 防沉迷·单次限时 | **花园等娱乐页只有每日 30 分钟总时长，孩子单次可以连玩 30 分钟**（玄参 2026-10-08 晚拍板：加 10 分钟单次限时，玩 10 锁 10，每日总量仍 30） | 原设计只有日累计口径（`AppUsageService.isCapReached` 唯一判定），无单次连续使用约束 | 三层实现：① **纯函数** `AppUsageService.isSingleLimitReached`（唯一判定入口，防判定孪生）；② **控制器** `AppUsageController` 增 `singleSeconds` / `lockedUntilMs`——单次秒数仅在锁定触发时归零（离开 tab / 切后台**不**重置，防切一下 tab 绕过），到点即锁定：停表 + 弹卡 + `lockedUntil` 持久化 SharedPreferences（**杀 App 重启绕不过**）；到期惰性解锁；测试缝 = 构造注入 limit/lock 分钟数；③ **外壳** `child_shell_page`：点娱乐 tab 时锁定中拦截并弹 `AppCapDialog.sessionLock()`（「已经连续玩 10 分钟啦 / 10 分钟后解锁」）；`ref.listen` 状态变化——人**还停在**娱乐 tab 时到点即自动踢回「今日」+ 弹卡（日上限到顶中途命中的旧缺口一并补上）。debug 期沿用既有 bypass 口径。测试 app_usage_single_limit_test 4 例 | ✅ 已修复；⚠️ 待玄参真机复测（测试期记得开/关家长端调试限时开关） |
| **F100** | 专注·结束过渡 | **结束过渡倒计时 3s 太短 + 系统叮声太小声**（玄参 2026-10-08 晚拍板：改 5s 并交付正式音效） | `kFocusEndBufferSeconds=3` 为临时值，提示音用 ToneGenerator 系统音（`SystemTone.playDing`）占位 | ① `kFocusEndBufferSeconds` 3 → **5**；② 新增 `AudioCue.focusEndCountdown`（`assets/audio/sfx/5s_countdown.mp3`，玄参交付，实测 4.99s 过 ≥3s 红线），`_runEndingBuffer` 改走 SFX 通道（受 soundOn 保护、ducking 统一），`SystemTone` 调用与导入移除；音频资产护栏测试补该 cue | ✅ 已修复；⚠️ 待玄参真机复测 |
| **F101** | 专注·任务联动 | **荣耀平板 Release 包：任务行「去专注」完成计划时长后，任务不打勾、阳光获取记录无任务奖励**（玄参 2026-10-08 晚反馈；小米 debug 包同场景正常） | **离席窗口吞专注进度的口径缺陷**：引擎到时判定用墙钟（`_sessionElapsed`，含离席窗口），而 `actualFocusMin` 只累计 running 秒数；任务行跳转 `planned = task.minFocusMin`（15 分钟任务 = 计划 15 分钟），孩子中途任何一次短离席（灭屏/离开 < 300s 不打断）→ 到时结束时 `actualFocusMin < minFocusMin` → 联动任务静默 rejected（不打卡、不入账、不打勾）。小米 debug 包因快进按钮注水时长（+5min/次）掩盖；release 包自然使用必现 | **到时判定切「专注时长」口径**：`_advance` 到时条件改 `_focusSeconds >= _planned`（坐够 N 分钟才到时，离席时间顺延）；`remaining` / 正计时显示 / 额度轻提示同步切 `focusElapsed`（离席时停走，孩子直观看到「离席不算、回来坐满」）。离席产出停止（§4.1.5）、离席 300s 打断、手动提前结束 < 门槛 rejected 等既有口径不变。新增 focus_engine_f101_focus_time_test 4 例 | ✅ 已修复（analyze 110 一致）；⚠️ 待玄参真机/平板复测 |

> **2026-10-09 批次**（C44~C47 孩子端三 tab 视觉迭代 + F104 / F105 两项修复，玄参 iOS 模拟器逐轮验收；F93 当日复测通过已回写）：

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F93（补）** | 花园 UI | F93 数据去重后花园图标**仍可能挤爆**：晨露 1 条/天 + 开花瞬间奖励 = 单株 5~6 条 × 1~3 列 ≈ 18 个图标同屏排不下（玄参 2026-10-09 截图） | F93 只治了「历史重复脏行」这层数据根因；**合法场景**（多条独立奖励同时到期）展示层没有任何聚合 | 双层：① 展示聚合 `aggregateRewardIcons()`——按列合并（阳光 fold 求和「+N」/ 碎片「×N」/ 种子按物种去重 / 哨兵行合并礼包），点击=收下覆盖全部条目、批量结算单条失败跳过；② `BloomRewardIconsBar.onCollect` 签名升级为批量 `(List<PendingBloomReward>, spec)`；qa_b3 / garden_reward_icons_ui / p0_ui 测试同步 | ✅ 已修复；**✅ 玄参 2026-10-09 复测通过** |
| **F102** | 成长/商店 UI | 卡片左侧图标**显小**，图标下方还叠着一个马卡龙色块；改大占位后「左边距变大 + 挤压中间文字」（玄参 2026-10-09 三轮反馈） | 素材 v1 四周有 **~15% 透明留边**（内容 ~70%），56px 色块内图标实际只 ≈39px；90px 占位放大后留边叠在 14px 卡内边距上 → 视觉左距 ≈27px 且挤压文字 | 双管齐下：① **素材 v2**——玄参重交紧裁圆角卡 PNG（growth 9 + store 7），方形化 512² → WebP q90（母版归档 `assets/_originals/`）；② 代码 64px 满幅直出（无缩放补偿、无色块底），失败仍回退色块+状态图标 | ✅ 已修复；**✅ 玄参 2026-10-09 复测通过** |
| **F103** | 今日·气泡 | 「我的阳光」悬浮气泡**飘着飘着突然跳变**；再反馈「速度太快、幅度太小」（玄参 2026-10-09） | Lissajous 轨迹用了 **2.7×/1.3×/0.7× 非整数倍频**——t=2π 归零瞬间各分量不回原点（实测 dy 跳 ~12pt）；振幅名义 ±13 实际谐波互抵只剩 ±12.7 | 频率全改**整数倍谐波**（dx 1/3/5、dy 2/4/6 次，位置/速度边界差精确为 0，循环永无跳变）；系数数值反推达真实振幅 dx ±20 / dy ±16；周期 12s；Python 数值扫描验证轨迹不越界不碰花头 | ✅ 已修复；**✅ 玄参 2026-10-09 复测通过**（原话「可以了，就这样吧」） |
| **F104** | 花园经济 | 修复 F93 后花园**一次多给 165 阳光**（玄参 2026-10-09 反馈「上次修复后向日葵的阳光一下子给了 165 个，太不合理了」） | **直读模拟器库实锤**：向日葵 23 条遗留「旧口径 48h 第二段」未领取行（`due = 开花 + 48h`、时间非整点）合计 165 阳光 + 月光兰 18；因 F78 的「同轮」判定（`dueAt >= bloomedAt`）被误判为本轮可收集 → 头顶聚合 +165 | **v18→v19 数据迁移**：删除「盛开植物的未领取 normal/premium 行且 due 非本地 08:00:00 整」；growing 植物 / claimed / instant 一律不动（兼容旧库迁移测试的 growing 种子）。真库验证：165 / 18 全清、历史账分毫未动。防复发：新口径单株同屏 ≤ ~24 阳光 | ✅ 已修复（+6 例迁移测试）；**✅ 玄参 2026-10-10 复测通过**（C48 验收未再报） |
| **F105** | 商店·余额口径 | **同一余额两个数**：商店页显示 **390**，今日 / 花园 / 我的显示 **389**（玄参 2026-10-09 反馈「你核对下是咋回事」） | **取整方向不一致**。账本 `sum(net) = 389.913261`（专注按分钟计酬，净额天然带小数）；商店页 `(b - pendingTotal).round()` → **390**，其余三处 `.toInt()` → **389** | 新增 `core/utils/sunlight_display.dart` 的 `sunlightDisplayInt()`（**向下取整**、非正数钳 0）作为全端**唯一展示口径**，4 处调用（商店 / 花园胶囊 / 今日气泡 / 我的）统一；新增 `test/m4/sunlight_display_test.dart` 6 例回归（含「与 `.round()` 差异」锚点，改回 round 必红）。口径理由：孩子看到的可用阳光永不虚高；**只影响展示，不参与任何记账 / 比较 / 扣费**（§3.2 账本铁律） | ✅ 已修复（+6 例，全量 942 绿）；**✅ 玄参 2026-10-10 复测通过**（C48 验收未再报） |

> **2026-10-10 批次（C50~C54）**：同日多轮迭代 —— C50 护眼卡布局改版（方案 A：左右双栏）+ 按钮合并（主按钮为唯一出口）；C51 护眼触发与结算展示口径统一（场内 / 场末同口径累计，剩余 < 60s 不触发场末那次）；C52 成长 / 奖励内容分类追加（`habit` / `toys` / `books`）+ 编辑器下拉「图标 + 文字」+ 默认种子集合重写（成长任务 **9** 条 / 奖励 **6** 条）+ v21 迁移补播 9 条默认成长任务；C53 v21→v22 迁移按固定 id 清理换种子残留的重复内置条目；C54 见下表。**本批代码仍未提交，待玄参验收。**

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F106** | 家长端·成长页 UI | 家长天地「成长」页**右下角悬浮加号压住最后一张卡的「删除」按钮**，点不到删除（玄参 2026-10-10 截图反馈） | `Scaffold.floatingActionButton` 固定在右下角，与 `ListView` 末尾卡片必然重叠（列表越长越容易撞上末卡右侧操作区） | 移除 `floatingActionButton`；新增列表顶部工具条 `_headerBar()`（标题「成长任务」+ N 项 + `OutlinedButton.icon`「新增成长项」），版式与「奖励」页的「新增奖励」完全一致 → **任何卡片都不再被遮挡**；独立路由形态（`embedded=false`）改把「新增」放 AppBar 右上角。空态文案同步为「点右上角「新增成长项」创建一个吧」 | ✅ 已修复（analyze 基线 109 不变）；⚠️ 待玄参真机复测 |
| **F107** | 家长端·成长/奖励条目 | 家长天地「成长任务」出现**重复条目**（同一名称两条，其中一条无法删除或删除后仍留）（玄参 2026-10-10 截图反馈） | **换种子集合的历史残留**：C52 重写默认种子后，旧库里「旧种子 id 的行」与「新种子 id 的行」并存；C53（v21→v22）只按**固定 id 白名单**识别内置种子，**`is_custom = 1` 的同名行漏网**（旧种子的 `is_custom` 值不确定），得同名不同 id 的重复条目 | **双层收口**：① **外观收口**——内置集合强制定死为「成长任务 9 条 + 奖励 6 条」，`id` 前缀 `seed_` = 内置种子、UUID = 用户自建；② **v22→v23 迁移**（`schemaVersion` 22→23）三步清理：㈠ 成长任务**同名**重复行 → 先把 `check_ins.task_id` 重定向到内置 id，再删重复行；㈡ 奖励模板**同名**重复行 → 先把 `redemption_requests.template_id` 重定向到内置 id，再删重复行；㈢ 兜底删 `is_custom = 0` 且 id 不在 9 条白名单内的脏行。**只删不补**（家长主动删掉的内置项不复活）；迁移天然幂等（删除后不再匹配、UPDATE 命中 0 行无副作用）。SQL 字面量经 `String q(String s) => "'${s.replaceAll("'", "''")}'"` 转义，仅用编译期常量 | ✅ 已修复（新增 `test/m3/migration_v23_test.dart` **6/6**；19+1 个测试文件版本锚点 22→23 已同步；全量 **976 绿**）；⚠️ 真机复测待玄参确认 |
| **F108** | 家长端·今日页（debug 专用卡） | 调试包渲染「今日」页时报 Flutter 断言 **「ListTile background color or ink splashes may be invisible」**（C54 加测试时暴露；此前测试里该页一直走错误分支、从未渲染到） | `_DebugCapSwitchCard` 把 `SwitchListTile`（内部含 `ListTile`）直接挂在 `creamCardDecoration()`（**带白底的 `DecoratedBox`**）下；`ListTile` 要求**最近的 `Material` 祖先**承载背景与水波纹，Flutter 在满足 `onTap != null \|\| onLongPress != null \|\| 不透明底色` 时断言 | 在该卡内垫一层 `Material(type: MaterialType.transparency)`，让水波纹正确落在卡片内（**视觉零变化**）；仅 debug 可见卡受影响，release 不受影响 | ✅ 已修复（`nav_structure_test` 的假任务仓储改为同时实现 `CheckInAdminRepository`，测试得以渲染真实内容后不再报错）；⚠️ 无需真机验证（debug-only，且为断言级） |

**C54 附带新增功能（非缺陷）：家长端「记录」页**

- 需求（玄参 2026-10-10）：「孩子完成的任务和兑换的内容，需要有一个历史记录，**相同的内容可以统计次数**，方便家长查看。」
- 口径（AskUserQuestion 澄清确认）：**只做家长端**；入口为**新增底部「记录」tab**（家长端底部导航 4 → **5**：今日 / 奖励 / 成长 / 记录 / 设置）。
- 实现：
  - 新增 `lib/presentation/parent/pages/parent_history_page.dart` —— 顶部汇总卡（累计完成成长项 / 累计兑换奖励 / 累计消耗阳光）+ 两块历史（**成长任务完成记录** 按 `taskId` 聚合、**奖励兑换记录** 按 `templateId` 聚合），每行显示「次数徽章 + 首次 ～ 最近时间」（奖励行另附累计消耗阳光），支持下拉刷新与分区空态。
  - 数据源**只取已核销事实**：`TaskCheckInService.verifiedCheckIns()`（新增，走 `CheckInAdminRepository.checkInsByStatus(verified)`，联动项自动结算 + 家长核销通过都落 verified）+ `RewardRepository.verifiedRequests()`；**pending（待确认）与 rejected（已驳回）不计入**。
  - **不新增 DAO、不改表结构、不动既有仓储接口**（分组聚合在页内做，数据量为单孩子单机量级），避免牵动 v23 之后已收敛的 schema 与大批测试。
  - 缺口说明：已被家长删除的成长项 / 奖励，历史行只保留 `taskId` / `templateId`，名称回落占位「（已删除的成长项）/（已删除的奖励）」（与「今日」页同款口径）。
- 测试：新增 `test/m3/parent_history_page_test.dart` **3 例**（相同内容聚合计数 + 汇总；空态；只统计已核销——pending / rejected 不计入）；`test/nav/nav_structure_test.dart` 家长端断言 `4 项` → **`5 项`，顺序 今日/奖励/成长/记录/设置**。

> **2026-10-10 批次（C55）**：修 F107 的**数据丢失回归** —— v23「同名去重」在「同名内置行实际不存在」的设备上把用户条目清空（真机只剩 3 任务 + 4 奖励），v24 迁移补齐内置种子；同时「记录」页升级为**按天 / 按周 / 按月**统计。**本批代码仍未提交，待玄参验收。**

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F109** | 家长端·成长/奖励条目（**数据丢失**） | 更新后家长天地「成长」页**只剩 3 条**、「奖励」页**只剩 4 条**（玄参 2026-10-10 真机反馈） | **两条缺陷叠加**：① **C52 的 9+6 种子在该设备从未落库**（用硬编码口令 `sunfocus-planb-dev-passphrase-2026` **离线解密真机 `sunfocus.sqlite` 实证**：`tasks` 仅 3 行 = 早期 3 任务种子、`reward_templates` 仅 4 行，字段值（阳光 8/8/6、专注 20/15/15；单价 30/100/20/200）与新默认**一字不差、只是缺行**；`check_ins` 4 行只引用仍存在的任务、无断链）；② 玄参为凑齐**手动补了同名条目**（即 F107 的「重复」），而 **F107 的 v23 同名去重假设「同名内置行一定存在」** → 先把用户条目的历史重定向到内置 id、再删用户条目，而内置行根本不存在 → 净剩 3 + 4 | **v23→v24 迁移（`schemaVersion` 23→24）**：对 9 条成长任务 + 6 条奖励逐条 `INSERT OR IGNORE`（**只补不删、不覆盖、不复活**）——id 缺失才补一条默认行，已存在则整行跳过（家长对内置项改过的价 / 名 / 删一律尊重）；`from < 24` 单次触发、天然幂等（二次执行 0 行写入）。真机预期：3 → **9**、4 → **6**。**遗留口径（需玄参知悉）**：家长此前主动删除的内置项会被**一次性补回**（本次为「补种内置目录」语义）；补回之后再删不再复活（v24 不会重跑） | ✅ 已修复（新增 `test/m3/migration_v24_test.dart` **6/6**：真机态 3+4→9+6 / 既有行不被覆盖 / 自建项不动 / 幂等 / v20 端到端 / 版本号；全项目 56 处 `schemaVersion, 23` → **24** 同步；`flutter analyze` 基线 **109** 不变）；⚠️ 待玄参真机复测 |
| **F109（附）** | 家长端·「记录」页统计 | 记录页只有「累计」一种口径，内容一多就不便查看（玄参 2026-10-10 反馈：成长记录与奖励兑换都要**按天 / 按周 / 按月**统计） | 页面仅做全量聚合，**无期间概念** | 记录页升级：顶部 **`日 / 周 / 月` 切换**（周以**周一**为始、月为自然月，均取半开区间 `[start, end)`）+ **`◀ 期间 ▶` 导航**（下一期间起点晚于现在时禁用 ▶，不能翻到未来）；两块历史**同时**按所选期间过滤聚合；汇总卡改「本期」口径（本期完成成长项 / 本期兑换奖励 / 本期消耗阳光）；原始已核销数据**一次拉取、页内重聚合**（切粒度不重复查库）。页面新增可注入 `now`（仅测试用） | ✅ 已修复（`test/m3/parent_history_page_test.dart` 重写为 **4 例**：三粒度切换与期间标题 / 期间导航（◀ 回看、▶ 未来禁用）/ 空态 / 只统计已核销）；⚠️ 待玄参真机复测 |
| **F110** | 花园·干扰物浮标 | 画布加宽后（10-09 批）真机发现**杂草跑到花盆外左上角、且比盆还大**（玄参 2026-10-11 反馈「花盆大小改变之后杂草的位置就变了」） | 根因 = 2026-10-09 画布 1200→1720 加宽后盆在画布内占比 0.667→0.465，而杂草仍是**旧画布比例锚点（left 0.17）+ 定长 60px**——盆变小了、杂草没跟着变 | 尺寸与横向锚点全部改**盆身相对**表达（`kWeedSizeToPotRatio` 0.83 / `kPestSizeToPotRatio` 0.72 / 杂草左缘=盆左缘 / 害虫探出盆右缘 164px 语义不变），常量收口 `prd_params.dart`；纵向 0.47/0.53 沿用（新旧画布同高）；新增回归测试 `garden_interference_anchor_test` 锁「随盆等比 + 盆相对锚点」；此后画布 1720→1440（C56）公式自动跟随 | ✅ 已修复（2026-10-11 真机验收通过） |
| **F111** | 花园·开花植物 | 已开花植物显示「有点口渴，该浇水啦」，但浇水 / 施肥按钮是灰的（提示「仅成长中/枯萎植物可养护」）——玄参 2026-10-12 真机反馈 | ① 心情判定（`_deriveMood`）对 bloomed 照常走「>1 天未浇 → thirsty」；② 养护准入（`careQuota.actionable`）却只认 `growing / wilting` → 两口径打架；③ **更严重**：枯萎状态机（`_applyWiltAndDeath`）对 `growing / bloomed` 一视同仁（≥ `kPlantWiltDays`=3 天不浇水同样枯萎），禁养护 = 「看着它枯却救不了」的玩法死锁 | 盛开态**放行养护**（不加成长进度：进度已 1.0），意义 = 重置枯萎计时 + 保住次日晨露满额；**不延长花期**（玄参：延长=多给奖励，花园是消耗阳光的场景）；未养护 → 次日晨露阳光 × 0.5 向上取整、保底 1（**变少不归零**）；只折阳光不折碎片/种子，开花瞬间奖励不折；账本即事实源不加列；展示与发放同源。常量 `kBloomDewCarePerDayRequired` / `kBloomDewNeglectFactor` / `kBloomDewMinSunlight`；回归 `bloom_care_dew_test`（8 条）；文案与产品文档同步（C58） | ✅ 已修复（2026-10-12，待真机验收） |
| **F112** | 平板（iPad）·**全页面空白** | iPad 上**所有页面主体全部空白**，只见底部导航（且导航浮在屏幕**中间**而非贴底），整屏呈米色 —— 玄参 2026-10-13 iPad Pro 11″ 模拟器实测（截图：仅底部 5 tab 可见） | `AdaptiveNavBarHost`（C61 平板限宽外壳）用 `ColoredBox > Center`，而 `Scaffold` 的 `bottomNavigationBar` 槽位给的是「宽有界、**高也有界**（max = 屏高）」的 loose 约束 —— `Center` **只在高度无界时**才 shrink-wrap，高度有界时它会**撑满 maxHeight = 整屏高** → ① 底栏外壳占满全屏高、`Scaffold.body` 被挤成 **0 高** → 页面全空白；② `Center` 把导航**垂直居中** → 浮在 53% 处；③ `ColoredBox` 用 `surfaceContainer`（米色）铺满全屏。原测试只断言**宽度**、从未断言高度（且注释里写错了前提「槽位高度无界」）→ 漏网 | 给 `Center` 显式 **`heightFactor: 1`** 强制纵向 shrink-wrap（宽度仍撑满槽位）；订正注释与设计文档 §5.16 里「高无界」的错误表述；`tablet_adaptation_test` 补**外壳高度 = 导航高度**断言 + 新增「**底栏不得挤掉 body**」（`body + 底栏 = 屏高`）回归用例（6 → **7 条**） | ✅ 已修复（analyze 0 error / 全量 **1056** 全绿；已装入 iPad Pro 11″(M5)，待玄参目视） |
| **F113** | 花园·铲除返还 | 铲除植物**不返还阳光**（弹窗写「本次铲除不返还阳光」），但番茄 / 草莓（普通档，应返还 **150**）也如此 —— 玄参 2026-10-13 实测 | `PlantGrowthService._maybeRecover`（枯萎靠养护复活）为清空 `wiltedAt` 而**用构造器重建** `Plant`，却**漏列 4 个字段** → `plants.shovel_refund` 被静默重置为 **0**（另 `weedAt` / `pestAt` / `weedPestRollDay` 一并被清）。同处已有前科（DEF-1 曾漏 `bloomCount`）→ 属「构造器重建漏字段」的高复发点。**注**：另有两条**设计性 0**（向日葵免费首株、v16 迁移前的历史行）属既有 C29 口径，非本缺陷 | 重建时补全 4 个字段（`shovelRefund` / `weedAt` / `pestAt` / `weedPestRollDay`），并加醒目警告注释「**新增 Plant 字段必须同步此处**」；回归 `plant_wilt_recover_boundary_test` 新增 **G1/G2**（浇活后字段全保留 + 浇活后铲除仍返还 150 并写 `plant_shovel_refund` 账本行） | ✅ 已修复（待真机复测） |
| **F115** | 专注·结算页 | 手动结束且本段注视 ≥ 10 min 时：**结算庆祝动画不播，只看到一张静态图**（玄参 2026-10-13 真机反馈：设定 15 min，专注到 14 min 把平板竖过来 → 弹「确定结束吗？」→ 点「结束」→ 护眼流程播完 → 进结算页无动画） | 手动结束走 `eyeCarePending: true` 路径：结算页先 build，**护眼卡随后压在其上**（`addPostFrameCallback` 内 push）。而**被覆盖路由的 Ticker 仍在跑** → 结算页 `initState` 即起的三样东西——`_anim.forward()`（2.4s 数字上涨）、`FrameSequencePlayer`（6.087s 庆祝序列帧，`holdLastFrame` 定格末帧）、`focus_settle` 音效——**在护眼卡背后全部播完**；孩子等 60s 护眼结束回来只剩**定格末帧**（静态图）+ 已滚完的数字。⚠️ **同缺陷 2026-10-08 已被记录并修复过**，但当时**只改了「到时结束」路径**（改由专注页横屏先播护眼），本页插卡路径（手动结束 / 离席打断）**漏修** | 结算页庆祝改为**可延后启动**：新增 `_celebrationStarted` 幂等闸门 + `_startCelebration()`（数字上涨动画 + 音效）。`eyeCarePending: false` → `initState` 立即起（**行为与既往逐位一致**）；`eyeCarePending: true` → 由 `_openEyeCareIfPending` 在**护眼卡收口后**调用，**此刻才起**庆祝。build 侧条件由 `settlement != null` 收紧为 `settlement != null && !_eyeCareBlocking`（护眼未收口时回退静态呼吸花）→ 卡收口后本处重建为播放器，**新 State 从第 1 帧起播**。回归 `settle_eye_care_test` 新增 **2 条**（护眼期间不得挂庆祝序列帧 + 反向护栏「无卡时立即挂」） | ✅ 已修复（analyze **105/0/0**；全量 **1069** 全绿；待真机验收） |
| **F114** | 花园·成长演出 | 珊瑚岭兰「成株→开花」时，**开花动画帧播放了两次**（玄参 2026-10-13 实测；事后尝试复现未成功） | 演出**无 in-flight 去重闸门**：`_playGrowthFx` 不检查是否已有演出在飞/在屏；而同一阶段跃迁可能被**多条刷新路径各观测一次**（一次养护动作会触发 ≥2 次 `_reload`）。且 `_suppressReload` 原为**单个 bool** —— 两次清除动画（先除虫、未等淡出完就除草）的计时器重叠时，**前一次的收尾会把闸门提前打开**，放行本应被抑制的 `_reload` → 多余结算。已自证：检测层 `_lastPhases` 快照去重（同步读写）与演出层 `FrameSequencePlayer`（`frames` 内容不变则不重启）**均不会自播两次**，故根因在**上游重复触发** | ① `_playGrowthFx` 加去重闸门 `_growthFxInFlight`（入口**同步**置位、演出 `onComplete` 复位、异常路径也复位），口径「一帧只播一场演出」；② `_suppressReload` 由 `bool` 改**票据制**（`Set<int> _suppressTickets` + `_suppressTicketSeq`，每个清除动作持自己的票据、收尾按**自己的**票据释放），消除「重叠计时器提前开闸」 | ✅ 已修复（防御性收口；因难以确定性复现，待玄参复核） |
| **F116** | 专注·手动结束 → 护眼卡（**F115 同源**） | 专注中**手动结束** → 点确认卡「结束」→ 护眼卡**只有动画、没有声音**（孩子真机反馈，**出现 3 次**） | SFX 全局只有**一个**共享播放器（`_sfxPlayer`），而 `_playSfxPaths` 起播前先 `await player.stop()` —— **既无并发闸门、也无代际校验**。手动结束路径上两路 SFX 相距极近发起：「结算页 `focus_settle`」**先**发起但**卡在首次 `_sfx` 初始化**（配音频会话 / 建播放器 / 清资产缓存，数百 ms 级），「护眼卡 `eyecare`」**后**发起却因 `_audioSessionConfigured` **布尔守卫已置位**而**绕过慢路径、抢先起播**；前者醒来后照旧 `stop()` → **掐断护眼配音**。护眼动画由 `FrameSequencePlayer` 的 Ticker 独立驱动（另一条链路）→ 孩子看到「**有动画、没声音**」。**只在手动结束路径**：到时结束走 `eyeCareFirst`（`focus_page.dart` `_handleOutcome`），护眼卡由**专注页** push、结算页**不插卡** → 两路不同时存在。胜负取决于 A 的首次初始化耗时 vs B 的起步耗时（两者都是首次平台操作）→ **概率性偶发（约一半）**。⚠️ 与 **F115 同源**：F115 把 `focus_settle` 推迟到护眼卡收口后**无意中绕开了本竞态，但根因未除** | 玄参拍板 **A + C**（见口径裁定表 **C66**、软件设计文档 §5.20）：**A · 代际闸门** `_sfxGeneration`（`playSfxPaths` 起手同步 `++`；每个 `await` 间隙比对，过期即让位、**绝不回头 stop 别人**）→ 口径「**后发起者赢**」；**C① · 会话配置** 改「成功置位 + 在途共享 / 失败可重试」；**C② · 资产缓存清理** 同款幂等；**C③ · SFX 起播** 改「`unawaited(play())` + 有限轮询确认起播」（复用 `_pollPlaybackStarted`）。**同批修掉一个既有「假绿」**（本轮实测发现，属改动前既存）：`one_click_care_sfx_choice_test` / `qa_independent_p0_care_sfx_behavior_test` 的第 2+ 用例经单例跨 FakeAsync Zone 复用 `AudioPlayer` → `setAsset` 永等 `ready`（`play` 从未发生），但 `load:` 已**同步**记录 → 断言侥幸通过；修法 = 新增 `AudioService.@visibleForTesting resetForTest()`（同步、不 await 旧 Zone）+ 两文件每用例调用，并把收尾判据由「等到 `load:`」改为「`load:` **且** `play`」+ 新增「真的起播恰好一次」断言（已做先红后绿） | ✅ 已修复（`flutter analyze` **103 info / 0 error / 0 warning**；全量 **1084** 全绿（1081 → +3）；新增护栏 `test/m3/sfx_concurrency_guard_test.dart` **3 条** 并已做「**先红后绿**」实证；无 schemaVersion 变更）；⚠️ 待玄参真机复测 |
| **F117** | 孩子端 5 个 tab（花园 / 今日 / 成长 / 商店 / 我的） | 花园里盛开的「珊瑚岭兰」**没有产生阳光**；随手点开一个花盆 → 弹出卡片 → 退出卡片后**才看到**阳光（玄参 2026-10-14 iPad 模拟器实测） | 孩子端 5 个 tab 由外壳 `IndexedStack` **保活**（`_tabs` 预先构建 → 各页 `initState` 只在**外壳首次构建**时跑一次），刷新只有三类触发：① 首次挂载（**切 tab 不重跑**）② `economyRevisionProvider` 自增（**副作用**）③ 页面内动作（如养护卡片关闭）→ **缺**「切回本 tab」「App 回前台」「停在页面上跨过 08:00 / 跨天」三类**时间性**触发。⚠️ **08:00 不是刷新时刻、只是「晨露行到期」的数据时刻**（行在开花那一刻就预登记好，见 `_enqueueBloomRewards`），而「可收集集合」只在页面 `_reload` 里重算 → **页面不重读，到期了也看不见头顶气泡**。**奖励一直没丢，只是界面不知道要更新**（正好解释玄参观察：点开花盆再关掉触发了「页面内动作」这条） | **方案 A + B（玄参拍板；范围 = 5 个孩子端 tab 一起修）**：新增 `lib/presentation/child/state/child_tab_refresh.dart` —— 纯函数 `shouldRefreshForTimeBoundary(last, now)`（跨天 / 同一天内跨过 08:00 → true；时钟回拨 false）+ mixin `ChildTabAutoRefresh`（`ref.listenManual(childShellTabIndexProvider)` 判可见 → **切回本 tab 即刷**；自带 `WidgetsBindingObserver` → **回前台且可见即刷**；可见期间每 `kChildTabBoundaryCheckSeconds`=60s 兜底检查，**跨边界才真刷**、不跨不碰库；在途去重；不可见即停定时器）。5 页各 `with ChildTabAutoRefresh<X>` + 两个成员（今日/成长 `_reload` 补 `silent` 防闪加载圈；商店页 = `ref.invalidate` 两个 `FutureProvider`）；花园页仅 `embedded` 时按下标，路由直推传 `null`。新增护栏 `test/m3/child_tab_refresh_test.dart` **15 条** + `test/m2/store_page_test.dart` 端到端 **1 条** | ✅ 已修复（`flutter analyze` **103 info / 0 error / 0 warning**；全量 **1102** 全绿（1086 → +16）；已做「**先红后绿**」实证：临时掐死刷新入口 → **7 条精确报红**（含商店页「仍显示旧快照：待核销 60」），`cp` 完整恢复、`diff` 无差异；无 schemaVersion 变更）；⚠️ 待玄参真机复测 |

> **2026-10-15 批次（C78 前置）**：今日页专注等级徽章「Lv.40」显示截断 Bug（**纯显示缺陷**，数值 / 经济 / 称号逻辑零改动）；随后同日落地 C78 称号奖励改版（见口径裁定表 C78）。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F118** | 今日页·专注等级徽章 | 满级玩家今日页徽章显示 **「Lv.4」而非「Lv.40」**——摘要态胶囊与详情卡大圆徽**两处均截断**（玄参 2026-10-15 真机反馈；C75 上线后首位满级玩家暴露） | `Lv.40` 是**无空格单词**：`Text('Lv.$level')` 在固定直径圆内按 `maxLines:1` 布局时，水平方向**不换行、直接被裁掉超出圆内宽度的部分**——末位「0」被裁 → 视觉上变「Lv.4」。一位数（Lv.1~9）宽内装得下从不触发，两位数才暴露；iPhone 宽度档位与 `textScaler` 放大只是改变触发概率，根因是**缺自适应缩放** | 两处 `Lv.N` 文本各包一层 **`FittedBox(fit: BoxFit.scaleDown)`**（`focus_level_badge.dart` 摘要胶囊 + 详情卡大圆徽；C75 iPad 红线遵守：文字只走 `textScaler`，装饰性素材才乘 `uiScaleOf`，FittedBox 只在**内容超宽时**等比缩小、不放大）；数值 / 经济 / 称号逻辑零改动。新增护栏 `test/m3/level_badge_two_digit_fit_test.dart` **5 例**（真实字体度量：两位数不溢出圆内、一位数不被无故缩小、两档徽章一致性等） | ✅ 已修复（`flutter analyze` 基线 **103 info / 0 error / 0 warning** 保持；相关 **109** 测试全绿；待玄参真机复测） |
| **F119** | 花园·成长演出 | 枯萎的「已盛开成株」浇水救活后**盛开演出帧播了两次**（玄参 2026-10-16 小米真机反馈） | 根 Stack 两处条件浮层（`CareEffectOverlay` / `GrowthFxOverlay`）**均无 Key**：养护动效结束把 `CareEffectOverlay` 从 children 移除 → `GrowthFxOverlay` 落到前一 index → 两个 `Positioned` 同 `runtimeType` + key 均 `null` → `Widget.canUpdate` 误命中 → 原地复用该元素、仅换 child → child 类型 `CareEffectOverlay → GrowthFxOverlay` 不匹配 → 旧 `GrowthFxOverlay` 元素被卸载、**新建 State** → 动画**从第 0 帧重放**。日志实证 `initState` ×2 / `play requested` ×1 ⇒ **remount**（**非**「同一跃迁被发起两次」） | 两处浮层各加**稳定 Key**（`_kCareEffectOverlayKey` / `_kGrowthFxOverlayKey`）；实测**任一把 Key 即断链**（QA 复核 B：**M1** 只删成长 Key / **M1b** 只删养护 Key 均仍绿，**M1c** 两把全删才红）→ 两把都留作**双保险**；注释归因同步修订。回归 `test/m3/garden_care_repro_test.dart` 用例①（`Set` 收集 State 实例数 == 1） | ✅ **已修复并已提交**（2026-11-04 复核：`garden_page.dart:109` 的 `_kGrowthFxOverlayKey` 在册，两处浮层 Key 双保险；原文「未提交」已过期）｜⏳ 真机复测顺延（玄参出差） |
| **F120** | 花园·音频 | 浇水 / 施肥 / 除草 / 除虫**四种养护动作全部没有音效**（切 tab 回来仍无效）（玄参 2026-10-16 小米真机反馈） | SFX 全局只有**一个**共享播放器 + F116「**后发起者赢**」代际闸门：浇水 / 施肥把枯萎的盛开成株**救活**时会顺带触发 `adultToBloomed` 演出（域层 `wilting → growing → bloomed` 两跳）→ **后发起的成长音效**把**先发起的养护音效**静默作废（日志 `[sfx] abandon gen=1` 实测）。↳ 除草 / 除虫真机无声**未能复现**（无成长跃迁 → 无 cue 竞争）→ 如实登记为**未定论** | 同一动作**不发起成长 cue**、保留该动作本来的养护音效：命中判据 = `recoveryReEntry || _activeEffect?.plant?.id == p.id` → `_playGrowthFx(..., playGrowthSfx: false)`，跳过成长音效；**真正的成长升级照常发声**（种子→幼苗 / 幼苗→成株 / 首次开花 / 自然复开花）。被否决备选「串行两首都播」= 音画错位 ~3s。回归 `test/m3/garden_care_repro_test.dart` 用例②~⑤ + QA `test/m3/garden_growth_sfx_no_care_test.dart`（反向护栏，防误杀自然成长音效） | ✅ **已修复并已提交**（2026-11-04 复核：`garden_page.dart:1963/1965` 已接 `AudioService.playSfx(AudioCue.careWater / careFertilize)`；原文「未提交」已过期）｜⏳ 真机复测顺延（玄参出差） |
| **F121** | 购买页·布局（英雄卡） | `320×568` 真实视口下英雄卡出现 **1 个 18px 横向溢出**（`A RenderFlex overflowed by 18 pixels on the right.`），**首帧（未滚动）即现**（C83 吸底独立验收时发现，玄参 2026-10-17 批次） | `parent_premium_page.dart:309` 英雄卡内「未解锁 / 已解锁」胶囊 `pillLabel` + 「一次买断 · 永久」`_GoldPill` 那一行 `Row`（两枚胶囊均为**不换行**的 `Container + Text`）：320pt 宽时英雄卡 `Expanded` 内可用宽仅 **177pt**、两胶囊需要 **195pt** → **右溢 18px**。窄于此的设备（SE1 级 320pt）必现 | **C84 已修**：`parent_premium_page.dart` 英雄卡两胶囊 `Row` → `Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center)` —— 宽屏仍同行（视觉不变），窄屏自动折行；否决 `Flexible`（压字）与「窄屏只留一枚」（丢信息）。新增回归 `test/qa/premium_a11y_narrow_test.dart`（**4 条**：320×568 / 375×667 / 320×568@1.3× 三视口零 `takeException` + 可滚到说明卡 + ≥44pt 可点范围） | ✅ 已修复（C84，2026-10-17；`flutter analyze` 103 info / 0 / 0 保持，全量 **1447 passed / 0 failed**；变异 M1 `Wrap`→`Row` 三视口双红取证）｜真机验收 = 待玄参复测。**既存缺陷、非 C83 回归**（QA 用 `git show HEAD` 复现，该 `Row` 及父布局 C83 一行未动） |

| **F122** | 专注·护眼转场 | 专注完成后进入护眼模式，护眼那一分钟**整页竖屏**（玄参 2026-10-18 荣耀平板真机反馈）；口径 = **仅结算页竖屏，专注 / 护眼横屏** | 转场链上**两条方向指令竞速**（Android 平台通道「后发覆盖先发」）：① `focus_page` `go('/settle')` 替换路由后，旧页 **dispose 迟到**（等路由退场过渡结束才销毁），其无条件兜底 `_restoreSystemChrome()` 的 portrait 落在**结算页插的护眼卡 initState landscape 之后** → 护眼整整 1 分钟被压回竖屏；② 护眼卡自身横屏指令 `unawaited` 裸奔（无 await、无串行化保障），与任何后到 portrait 均可竞速。模拟器时序凑巧不触发 → 仅真机复现 | ① `focus_page` `_handleOutcome` 复位后置 `_chromeRestoreHandled`，dispose 仅在未复位（直接 pop / 异常 / 进程被杀）时才兜底——**同一转场链只留一条竖屏指令且在插卡之前**；② 护眼卡横屏改 `OrientationBridge.lockLandscape()` 并在 `_finish` 退场前 **await**（200ms 有界等待兜底，沿 Q-E `kChildProfileReadTimeout` 先例；方向锁失败静默不阻塞流程）；③ 守卫 `test/m3/eye_care_orientation_guard_test.dart`：TestDefaultBinaryMessenger 录 `setPreferredOrientations` 实参序列**行为级**断言——②③④ 序列契约（专注横屏 → 复位竖屏 → 结算竖屏 → 护眼横屏，其后不得再有任何指令）+ 护眼卡自身纪律 + **全链路 dispose 用例**（真实 focus→settle→插卡→退场过渡→dispose，迟到 portrait 即红；变异实证：803 行改回无条件 dispose 后新用例**必红** +2 −1） | ✅ 已修复（主理人独立验收：全量 **1549 / 0**、analyze **89 / 0 / 0** 均亲跑；变异两轮亲验：竞速重现 → 守卫红、预算/过滤无涉）；荣耀平板 release 包已出（FORCE_UNLOCK_ALL），待玄参真机复测 |
| **F123** | 兑换·多孩子隔离（**数据串孩子**） | 孩子 A 申请 3 笔兑换 → 家长把当前孩子切到 B → 家长端「今日」tab **待核销列表出现 A 的申请**；核销后 A、B 视图**同时变已核销**（同一行被两个视图重复展示）；兑换记录 / 「我的申请」同理跨孩子可见（玄参平板真机反馈，2026-10-19） | `redemption_requests` 的**全部读路径**（DAO `pendingAndQueued` / `verified` / `rejected` / `queuedOfWeek`）**均无 childId 过滤** —— v26 加列后只写了 childId、没管读；C90-C-1 又只在「记录」段内做了页面层裁剪（C91 已下线），家长今日 tab / 孩子端商店「我的申请」/ 拒绝对称通知全走无过滤读路径 | **双层收口（接口签名零改动）**：① **仓储级单点过滤**——`RewardLocalRepository` 四个读路径一律传 `_childId`（沿 C90 `_childId` 单点可选注入模式，`AccountService` 可选、null → 恒按 `kChildIdDefault`，既有单测零改动）；DAO 四方法加可选 `childId` 参数（null = 不过滤，兼容迁移/老调用点）；② **编排层双保险**——`RedemptionOrchestrationService.verify / reject / forceRelease` 加 `_guardCurrentChild`：目标申请 childId ≠ 当前孩子 → 抛 `StateError`，不写账本 / 不扣池 / 不改状态 / 不回退冷却计数。回归 `test/c91/` 新增 2 文件 **6 用例**（A 申请 → B 待核销空；B 视图核销 A 的 id 被拒且状态账本零改动；核销记录各归各；无 account 仓储兼容语义）+ 记录页全局跟随 2 用例。**变异实证**（/tmp 私有副本）：仓储过滤钉死放行（`childId: _childId` → `null`）→ 隔离用例 **+1 −3 必红**（② 因编排层防护仍拦 = 双保险生效）；共享树零污染 | ✅ 已修复（待玄参真机复测） |

| **F124** | 商店·周池卡 | 高年级「不限」下方的**进度横条持续闪烁**（玄参 2026-10-19 iOS 模拟器实测截图） | C91 预算改即时派生后，不限额分支渲染 `LinearProgressIndicator(value: null)` —— value=null = **不确定态无限循环动画**（AnimationController.repeat 逐帧重绘永不收敛）。无重建风暴 / 无 NaN / 无自激循环 | 不限额时进度条**整块不渲染**（无分母无进度可言）；限额时保持确定性进度条（value=used/budget）。守卫 `test/c91/pool_card_unlimited_static_test.dart` 2 条（不渲染 + 连续 pump 后 hasScheduledFrame==false 行为级断言；限额对照组无排帧）。变异 M2：恢复不确定态 → 必红 ✅ | ✅ 已修复（主理人独立变异亲验红；待玄参复测） |
| **F125** | 孩子端·核销确认卡 | 家长核销孩子 A 的兑换 → 切当前孩子到 B → 返回 B 端，**B 也弹「家长已确认你的兑换」确认卡**；且 B 点「知道啦」会把 A 的通知 id 写进 B 的已读键（**双向泄漏**：A 的通知被吃）（玄参 2026-10-19 iOS 模拟器实测） | `_checkVerifiedNotices` 的 diff 链「repo.verifiedRequests() ✕ childId 快照键」两边的孩子归属**只靠数据源单一保证**：SP 快照键已分键（C90-B）、F123 仓储过滤完好、净数据流下不复现——泄漏条件 = 任何未过滤源（旧版本库 / 未过滤调用点 / 切孩子瞬间旧快照）把 A 的行 diff 进 B 的空快照键 | `child_shell_page.dart` 两类通知检查各加**第二层防线**：拉到的列表按本次检查捕获的 childId 再过滤一次（`mine = verified.where((r) => r.childId == childId)`），待展示列表与快照键强制同属一个孩子。守卫 `test/c91/verify_notice_child_isolation_test.dart` 3 条（未过滤源回归模拟 / 拒绝对称 / 真仓储端到端口径自洽）。变异 M3：拆第二层过滤 → 必红 ✅ | ✅ 已修复（主理人独立变异亲验红；待玄参复测） |

| **F126** | 孩子端·通知（成长任务审批） | 家长端「今日」核销孩子的**成长任务打卡**后，返回孩子端**没有任何确认提示**，只有家长端自己一条黑色 SnackBar；而核销**商店兑换**后孩子端会弹金色确认卡 —— 同一台设备、两种核销，孩子端只对兑换有感知（玄参 2026-10-19 截图反馈：「缺少了一个感知环节」） | 孩子端「进入即检查未读通知」的机制只注册了**两条**：兑换 `verified`（金色卡）与兑换 `rejected`（对称卡）。打卡审批**根本没有孩子端通知链路** —— 家长端 `_PendingCheckInTile._confirm()` 只调 `_snack('已确认发放，+N 阳光')`（**家长自己屏幕**）+ `economyRevisionProvider.state++`，孩子端只看到阳光数字变了，不知道「任务被确认」这件事 | 新增**第三条** `_checkTaskVerifiedNotices()`（排在兑换核销 → 兑换拒绝之后）：① 数据源 `checkInsByStatus(verified)` **必须再按 `resolvedAt != null` 过滤** —— 联动项自动结算同样是 verified 但绝不该弹（否则专注自动打卡也弹卡）；② 只取 `resolvedAt` 最近 **24h** 内、倒序最多 **3 条**（打卡量远大于兑换，不加窗首次打开会一次弹几十条历史）；③ 已读键按孩子分键 `acked_task_checkin_ids_read_$childId`，且**先剔已读再 take(3)**（反之「最新 3 条已读」会永久挡住后面未读）；④ 金额**一律取实发 `sunlightGranted`**、删除「granted 为 0 就退回 gross」的回退 —— capped 时落库是 `granted=0 + gross=12`，回退会让卡片**虚报 +12 阳光**；⑤ **封顶判据与显示取整解耦**：`isCapped(c) => c.sunlightGranted <= 0`（原始 double），显示才用 `sunlightDisplayInt`，否则 `granted=0.4` 会被误判成「额度已满」；⑥ 合计三档：全实发 → `共获得 N 阳光` / 部分封顶 → `共获得 N 阳光（X 项今日额度已满，未发放）` / 全封顶 → `今日成长奖励已达上限，本次没有新增阳光`；⑦ 金色卡抽为**共享组件** `gold_notice_dialog.dart`（既有兑换卡 136 行内联改为调用，46 项颜色/尺寸/文案逐值等价，`nav_structure_test` 钉死字面量不动）；⑧ 顺手修小屏大字号溢出：卡片内容套 `ConstrainedBox(maxHeight: 屏高×0.7) + SingleChildScrollView`（内容不超高时高度逐像素不变，实测 3 组 rect 与改前完全相同） | ✅ 已实现（主理人亲跑 `flutter analyze` **88 issues / 0 error / 0 warning**、全量 **1571 全绿**；QA 两轮复核，8 个变异全部实测变红：去 resolvedAt 过滤 / 窗口放宽 / 先 take 再剔已读 / 条数改 10 / 判据改回取整 / 已读写到弹窗前 / 任务名回退改空 / 去掉高度约束）｜⚠️ **待玄参真机复测**（视觉：深金 w500「今日额度已满」观感 + 最长合计文案在 1.3× 下折行） |

| **F127** | 孩子端·外壳布局（小屏 + 大字号） | `320×568` 逻辑像素 + `textScaler 1.3` 下，孩子端外壳**横向溢出 14px**（`A RenderFlex overflowed by 14 pixels on the right.`）—— **不放任何卡片也复现**（库中 0 条打卡时依然报错）（F126 排查中意外发现） | **已定位**：`lib/presentation/child/pages/child_today_page.dart:640` —— `_StatCard.build` 里「主数值 + 次要单位」的基线 Row。可用宽 198（320 − 页 padding 32 − 卡内 padding 32 − 头像 42 − 间距 14 − 描边 2），子项 `0 分钟`(119.6) + 间距 6 + `· 0 次`(84.5) = 210.1 → 溢出 14。三张卡中只有「今日专注」带非空 unit 且最宽，全树仅此 1 处 | 两个 `Text` 各自套 `Flexible`（默认 flex 1 / loose）+ `maxLines: 1` + `ellipsis`：空间不够时收缩而非撑破父级。**刻意不用** `FittedBox` / `AutoSizeText` / 压 `fontSize`（大字号是无障碍设置，压字＝对抗用户选择）。等分 1:1 而非按比例倾斜，是为了宽屏/常规字号下两者都拿到自然宽度 → **零像素回归** | ✅ 已修复（`test/child/shell_narrow_large_text_test.dart` 3 例：修复前真红 14px / 修复后 5 个 tab overflows=0；全量 1574 全绿；待玄参模拟器复测） |

| **F129** | 平板·响应式缩放 | 同一份代码在 **iPad Pro 11″ 正常、iPad Pro 13″ 字体与内容明显偏小**（玄参 2026-10-19 模拟器实测，商店页/我的页截图对比）；换更大平板会更小，「换一台平板就得重新配一次」 | 平板 UI 放大倍率是**固定常量** `kTabletUiScale = 1.3`，而「是否平板」只二分（`shortestSide ≥ 600`），**与设备实际尺寸无关**。iPad 11″(834pt) 与 13″(1032pt) 拿到**相同绝对字号**，13″ 物理屏更大 → 相对更小 | 新增纯函数 `tabletUiScaleFor(shortestSide)`：以 **834（iPad 11″）为锚点**线性外推 `1.3 × s/834`，`max(1.3, …)` **只放不缩**（mini 744 不会反变小）、`min(…, 1.6)` 封顶；`uiScaleOf` 与 `tabletTextScaler` 都改走该函数（文字与素材**同源同一值**，防双重缩放）。`app.dart` 注入方式不变 | ✅ 已修复（真值表实测 390→1.0 / 600→1.3 / 744→1.3 / **834→1.3 零回归** / 1024→1.596 / **1032→1.6** / 1200→1.6；iPad 13 视口 `1032×1376` + `textScaler 1.6` 下孩子端 5 tab + 家长端 5 tab + 结算页**逐页 overflows=0**，未压字号/未用 FittedBox；全量 **1589 全绿**；待玄参实机确认 1.6 观感是否过冲） |

| **F130** | 平板·卡片（iPad 13 / 1.6×） | F129 放大后暴露：① 家长端「奖励」页价格胶囊里**阳光图标明显偏小**；② 孩子端「商店」卡片右侧 `RIGHT OVERFLOWED BY 2.5 PIXELS` / `4.5 PIXELS`，且按钮内「20 ☀」**图标偏小**（玄参 2026-10-19 iPad 13 截图实测） | F129 只放大了**文字**（`textScaler`），卡片内的图标/按钮尺寸仍是写死常量：胶囊图标 16pt、商店图标 17pt、**兑换按钮 `SizedBox(64×64)` 死宽** → 文字放大到 22–24pt 后装不下就横向溢出 | 卡片内所有定尺寸元素乘 `uiScaleOf(context)`（圆角 / padding / 横向间距 / 图标块 / 阳光图标）；🔴 兑换按钮 `SizedBox` → **`ConstrainedBox(minWidth/minHeight: 64*s)`**，宽度随内容自然增长（实测 1.6 倍下「200 ☀」内容需 **104.3pt > 旧死宽 64**，四位数价格也容得下）；标题**仅平板**限 `maxLines: 2 + ellipsis`、手机保持 `maxLines: null`（🔴 二轮修正：一轮一刀切 `maxLines: 2` 在手机把长名字截断了）；emoji 回退字号**不乘 s**（文字已走 textScaler，乘了会双重放大）；顺带修同款「家长·成长项」卡 | ✅ 已修复（`test/m3/tablet_card_scale_ipad13_test.dart` **10 例**，三档视口实测：1032→图标 **27.2/25.6**、834→**22.1**、390→**17.0/16.0**，均零溢出；变异回退 `tightFor(64,64)` **必红**（溢出 40px / 5.2px）；全量 **1599 全绿**、analyze **88/0/0**。🔴 附带发现：**手机端三位数「200 ☀」在旧 64 死宽下本已隐性溢出 1.3px**，本次一并消除）。**二轮收口**（QA 三轮独立复核 PASS，7 个变异全红）：① 一轮加的 `maxLines: 2` 在手机**截断长名字**（23 字夹具实测 `exceeded=true / 高 48pt`，修前无 maxLines 可折 3 行 72pt）→ 改 `maxLines: tablet ? 2 : null`，手机恢复修前口径（`git show HEAD` 已验证修前确无 `maxLines`，属**恢复**非新改）；② 两处同款图标补乘倍率：阳光来源记录页 24→`24*s`（**38.4**）、专注报告 hero 卡 18→`18*s`（**28.8**，含 `errorBuilder` 的 size），四档视口（390/834/1032/1366）实测严格 `基准×s`、零异常；③ 家长「任务」页补测（上轮**零覆盖**，变异改回全常量必红）：胶囊 **20.8** / 图标块 **89.6**；④ 补卡片内层几何守卫 `12*s + 1` —— **那 1pt 是 `Border.all` 描边内缩**，经「删描边→19.2 / 描边加粗 2pt→21.2 / padding 回退→13.0」三重证伪确认，非把 bug 写进期望值。**已知取舍**：① 手机恢复自由折行后，超长奖励名会让卡高破 C47 的「≈88pt」（**修前既有行为**，本轮只是恢复，C47 的 88pt 本就是典型值非硬约束）；② `child_task_page.dart` 的 `SizedBox(width: 12/10)` 及整卡 padding/圆角仍未乘 s（1032 实测间距停在 12/10，应 19.2/16；因**整卡间距一致偏紧**故是「密度略高」而非布局错乱，零溢出零异常，本轮不扩大范围，后续票据一次性收口） |
| **F131** | 平板·护眼休息（横屏） | 荣耀平板进护眼模式**已横屏**，但画面**只占上半屏**：左上角一张向日葵方图 + 右侧文案/进度条/「跳过护眼休息」按钮挤在上半部分，下方大片空白；同一功能在手机上「看着是满的」（玄参 2026-10-19 荣耀平板拍照反馈） | `eye_care_page.dart` 横屏边长 `min(360.0, max(160.0, maxHeight*0.85))` —— **360 是绝对值上限且只读高度**：手机横屏 844×390 算 331.5 未触顶（所以满），平板 1280×800 算 680 被截到 360 → 内容块高 384 = **屏高 48%**。第二处：`Scaffold.body` 宽松约束 + 顶对齐，横屏内容块没包 `Center` → 即使图卡变大也贴顶。第三处：`:439-443` 的 `mainAxisAlignment.center` 配 `mainAxisSize.min` 是**无效居中**（Row 的 Expanded 只对主轴 tight、交叉轴 loose → free space = 0），且注释「交叉轴是 tight、Column 占满全高」与 SDK 行为相反 | 边长改**双约束派生** `max(200, min(maxHeight*0.85, maxWidth*0.58))`（去掉 360 硬顶）；横屏内容块外包 `Center` 做真正垂直居中（并删掉无效 `center` + 订正错注释）；竖屏兜底同步改 `max(200, min(maxWidth*0.86, maxHeight*0.45))`（旧写死 340 → 平板竖屏只占屏宽 42%）；圆角按 `28 * (frameSide/360)` 等比派生 | ✅ 已修复（`test/m3/eye_care_landscape_tablet_test.dart` 8 例。实测：1280×800 → 图卡 **680**、占屏高 85%、上下边距 60/60（差 0）；1366×1024 → **792.3**；844×390 → **331.5 零回归**（红线，与改前逐位一致）；800×1280 竖屏 → **576**（派生公式钉死）。变异：恢复 `min(360,…)` **4 例红**、去掉 `Center` **1 例红**、竖屏改回 340 **必红**（QA 曾发现该档无守卫，已补）。⚠️ **已知取舍**：图卡从 360 放大到 680，720×720 素材被上采样 ≈1.89 倍，可能略软（用户明确要求铺满）；解码尺寸不受影响，仍是源图 720×720） |
| **F132** | 孩子端·花园成长演出 | 专注约 25 分钟，专注前最后看到的是**种子**，专注结束回到花园**直接是幼芽**，中间成长过渡序列帧**一次都没播**（玄参 2026-10-19 荣耀平板实测：「到了过渡期的时候，如果孩子没有看到，应该播放一次才对」） | 「上次看到哪个阶段」只有**内存快照** `_GardenPageState._lastPhases`。专注结束 `context.go('/')` 会**销毁整个外壳**（go_router 替换路由栈）→ 旧 State 连同快照消失 → 新外壳 `IndexedStack` 立刻构建 5 个 tab（孩子还在「今日」）→ 花园页 `initState._reload()` 正是补结算那一次 `tickAll`（seed→sprout）→ 快照为空 → 旧代码 `if (prev.isEmpty) return` **把唯一一次升级吞掉**（且先写了快照再 return）。孩子点花园时快照已是 sprout，永远无 diff。放大器：新外壳在「今日」tab 就建好花园页，演出即便触发也播在**隐藏页**（`TickerMode(false)`）上 | ① 「上次看到的阶段」**持久化到 SP**（`last_seen_plant_phases_$childId`，C90 多孩子分键，脏数据/非 JSON 一律返回空表不抛）；② 删掉 `prev.isEmpty` 早退，改逐株判定：**prev 无该 plantId → 不播**（首次安装/新种植物保住「进花园不该满屏动画」）；③ **不可见时不播、只入队且不推进快照**（保持「孩子还没看过」，App 被杀下次仍能补播），可见时才消费；④ 队列存**基线**而非算好的段落，消费时用 `_transitionOf` 现算 → 隐藏期继续跨级也能播「最新那一段」；⑤ 跨级只播**最接近当前状态的最后一段**（避免连等 2~3 段 4s+ 演出）；⑥ 枯萎/死亡不播（与检测口径一致）；⑦ 演出在飞时**保留队列 + 不推进快照**等下次重试（`_playGrowthFx` 改返回 bool 表示是否真起播） | ✅ 已修复（`test/child/garden_growth_backfill_test.dart` **8 例**（含枚举顺序守卫 1 例）。核心用例改前必红已双向验证：把数据源改回内存快照 → 6 例全红、还原 → 全绿。另实测「隐藏期跨级 → 播长大啦！🌿 而非发芽啦」、多孩子隔离、不可见不播/切到花园播一次、重复 reload 不重播。QC 变异：数据源回退必红。⚠️ **已知取舍**：多株同时升级只播第一株；SP 读写异常静默降级为内存快照（等价修复前行为，无日志） |

| **F133** | 音频·花园页（iPad 13） | iPad Pro 13″ 模拟器上花园页**所有声音全哑**——背景音、浇水、施肥、除草、收集阳光产物全都没有；同版本 iPad Pro 11″ 与 iPhone 17 **完全正常**，杀 App 重开短暂恢复（玄参 2026-10-19 反馈）。日志里 `[sfx] loaded` 全部成功，说明音效素材加载没问题 | 🔴 just_audio 的 `setAsset` 返回的 Future **只在拿到 `ready` 时完成**；「加载途中被 `stop()` 打断」时平台侧的等待被**丢弃**——既不完成也不抛错，`await` **永不返回**。而 `_playGardenAmbientGuarded` 把 `setAsset` 裸 await 在 `try` 内 → 协程永久挂起 → `finally` 永不执行 → 重入闸门 `_ambientStarting` **永久 true**（`stopGardenAmbient` 只清 `_ambientPlaying`、**不清闸门**）→ 此后每次补播都被自己的闸门挡掉，只能杀 App。触发窗口 = 加载中（平板 0.5~1s）退出花园/切 tab。放大器：卡在 `loading` 的播放器一直占着**共享音频会话** → SFX 也一并被堵（= 「所有操作都没声音」）。真机日志铁证：`19:06:58.333 attempt #1: stop→setAsset→seek…` → `19:06:58.344 processingState=loading`（此后 90 分钟再未离开 loading）→ `19:06:59.320 reason=leave`（加载未完即退出）→ `19:07:00` 起每 30s 一条 `skip: _ambientStarting` | ① `setAsset` 改走 `loadAssetBounded` **有界加载**（`kAmbientSetAssetTimeoutMs=5000`）：超时即当本次失败，并**丢弃该播放器**（解引用 + 取消状态订阅 + fire-and-forget 释放），下一轮 `await _ambient` 重建——卡住的实例不再占着音频会话；② 起播闸门加**僵尸兜底**（`_ambientStartingSince` + `kAmbientStartGateStuckMs=20000`）：持有越界即强制复位并**递增代际**作废僵死在途流程（绝不与新流程抢播放器），把「只能杀 App」降级为「等一轮」；③ `start()` 每次尝试**重新取**播放器、`onAbort` 取**当前**实例（原实现闭包捕获首个实例，重建后会去 stop 一个已释放的播放器）；④ SFX 侧同款有界加载（超时试下一候选）——同一缺陷、同一个共享播放器；⑤ 常量余量守卫：单次起播最坏耗时 3×5s+2×400ms=**15.8s** < 僵尸门 20s，调参越界测试即红 | ✅ 已修复（`test/m3/audio_ambient_zombie_gate_test.dart` **6 例**：永不完成的加载→有界返回 false / 正常加载→true / 抛错原样上抛 / 僵尸门越界→强制复位且代际+1 且不清「应播」意图 / 未越界→仍 skip 且代际不变 / 常量余量守卫。🔴 变异 **6 个全红**：去掉 `.timeout`（挂死 30s 判红）、阈值抬到 365 天、无条件复位、复位不递增代际、超时当成功、超时调到 20s。全量 **1621 全绿**、analyze 零新增。⚠️ **已知取舍**：若平台**持续**卡死，每次起播最坏耗 15.8s 才放弃（期间 `_ambientPlaying` 加载窗口开着，后续补播被挡）；根治靠系统侧恢复，本轮只保证「不再永久哑」。⚠️ **第二轮实测（2026-10-19 21:25，玄参「杀 App 重进、等 1 分钟仍无声」）把两件事彻底分开了**：该次日志显示氛围音**每次都在 300~600ms 内正常起播**（`ready` → `playing=true` → `poll→started=true`，**全程无 `skip: _ambientStarting`**），即 App 侧音频管线健康；同一瞬间平台上打出 **3 轮 `Failed to allocate AVSystemController`**（起播时刻 21:25:05.256 → 报错 21:25:05.371，逐次对齐）。30 分钟计数：**iPad 13 = 82 行 / iPad 11 = 1 行 / iPhone 17 = 1 行** → **该模拟器实例的 CoreMedia 音量路由已楔死**（每次起播都在重试分配音量控制单例，全部失败 → 无可用的输出路由）。处理：`simctl shutdown` + `boot` 重启该实例后复测（重启整机模拟器而非只杀 App —— 玄参已试过杀 App，无效）。🔴 **验收判据 = 日志**（`zombie gate` / `丢弃卡死的氛围音播放器` / `poll→started`），**不是「有没有声音」**；模拟器听不到声时先数 `AVSystemController` 报错行数，不要回头怀疑代码） |

| **F134** | 孩子端·花园·种植确认卡（体验优化） | 种植二次确认卡直接用了 `AlertDialog` 默认样式（白底 Material 卡 + 两行纯文字 + 右下角系统按钮），与 App 通篇「奶油底 + 阳光金 + 圆角卡」脱节，且看不出「种下后还剩多少」（玄参 2026-10-19 截图反馈：「可以帮我优化的漂亮一些吗？」） | 不是 bug，是**样式欠账**：M3 阶段为了「防误操作」临时用默认弹窗，后续没跟 App 视觉体系对齐；两张相邻卡片（金色确认卡 vs 种植确认卡）风格不一致 | 抽出 `lib/presentation/child/widgets/plant_confirm_dialog.dart`：复用 [GoldNoticeStyle] **同一套配色常量**（米色卡底 / 阳光金 / 深金文字 / 投影，不新造色值）；结构 = 物种预览图（`SpeciesPreviewArt`，96 圆角浅金底）→ 标题 → 明细面板（图标 + 名称 + 金额，本次动作用金色加粗、当前值为弱化灰）→ 「种下后剩余 x」高亮小结 → 取消 / 确定种植。四种支付方式（免费 / 种子 / 阳光 / 碎片）各自两行明细；小屏限高 0.7 + 卡内滚动 | ✅ 已完成（`test/m3/plant_confirm_dialog_test.dart` **3 例**：文案红线逐字一致 / 确认→true 取消→false / `320×568 + 1.3×` 零 overflow。⚠️ 标题 `要种下{物种}吗？` 与按钮 `取消`/`确定种植` 是**回归红线**——`plant_species_pricing_test`、`qa_independent_p0_care_sfx_behavior_test` 用 `find.text` 钉死；返回语义不变，取消仍分毫不扣） |

| **F135** | 孩子端·花园·干扰物 | 「种下新的植物的时候，杂草和虫子总会一起跟着出现」（玄参 2026-10-19），且新株当天直接不成长 | `plant()` 建株时**没写** `weed_pest_roll_day` → 留空。种下后页面立刻 `_reload → tickAll`，新株被当成「今天还没掷过」的普通株**当场掷一次**：**55%** 至少中一个（`1 − 0.60×0.70`）、10% 草+虫齐出；中招当天 `_advanceGrowth` 因 `hasPestOrWeed` 直接返回 → 新株当天零成长。本质是「每天一次」被误用在「建株那一刻」 | `plant()` 建株时写入 `weedPestRollDay = DateTime(now.year, now.month, now.day)` → **新株种下当天免疫**，次日才参与掷骰（口径 C100-1）。同时按玄参拍板把害虫概率 25% → **30%**（杂草保持 40%，C100-2；不放大素材、不加待机动画） | ✅ 已修复（`test/m3/garden_weed_pest_test.dart` 新增 1 例：`weedPestRollDay` 已写 / 同日 tick 不长草不长虫 / 次日恢复掷骰；常量护栏 0.25→0.30。变异 **2 个全红**：去掉 `weedPestRollDay`、概率改回 0.25。全量 **1625 全绿**。⚠️ 已知取舍：**老株**当天已掷过骰的不会追溯（不回填历史），仅对**新种下**的生效） |
| **F136** | 孩子端·确认卡（三张统一改版 + 宽度收敛） | ① 「添加新的花盆」二次确认卡（`要给花园腾一个花盆吗？`）与 ② 「铲除植物」二次确认卡（`要铲除「草莓」吗？`）仍是 `AlertDialog` 默认样式，与 F134 已改版的种植卡风格不统一；③ 种植卡改版后**在 iPad 13 上太宽**——实测卡宽 **968pt**（屏宽 1032 的 94%），横向拉满、两侧几乎没有留白（玄参 2026-10-19 iPad 13 截图反馈：「优化的挺好，但是也太宽了……变窄一些」） | 不是 bug，是**视觉体系收口欠账 + 宽度缺约束**：三张卡各写一份样式（种植卡一份、扩容卡/一键卡各一份内联 `AlertDialog`），改版只能一张张改；且改版后只有**高度**兜底（限高 0.7），**没有宽度上限** → `Dialog` 在平板上随屏宽铺开 | 抽出共享卡壳 `lib/presentation/child/widgets/child_confirm_card.dart`：`ChildConfirmCard` + `ChildConfirmStyle` + `ConfirmCardTone{gold, danger}` + `ConfirmCardRow` + `showChildConfirmCard`。六槽位：`hero`（徽标）/ 标题 / `warning`（红字讲后果）/ `rows`（明细）/ `note`（强调色小结讲数字）/ 按钮对。🔴 **宽度收敛单点**：`maxWidth: ChildConfirmStyle.maxWidth(340) × uiScaleOf(context)` → 手机 390 实测 **326**（=390−insetPadding 64，**零回归**）、iPad 13 实测 **544**（收窄 44%）。四张卡（扩容 / 种植 / 铲除 / 一键浇水）全部接卡壳；`plant_confirm_dialog.dart` 改为**薄适配层**（`typedef PlantConfirmRow = ConfirmCardRow`，保留 `_SpeciesHero` 96×s）。铲除卡用 `danger` 红档（`0xFFE5544B` 底 + 白字 + 深红标题 `0xFFB3261E`），仅此一例。🔴 **标题 / 按钮字面量逐字未变**（回归红线：`要给花园腾一个花盆吗？` / `确定，扣除` / `花园容量：N 盆 → N+1 盆` / `要铲除「X」吗？` / `确定铲除` / `确定种植` / `取消`），`note` 与 `warning` 语义分离（note 讲数字、warning 讲后果） | ✅ 已完成（`test/m3/child_confirm_card_test.dart` **6 例**：手机 326 / iPad13 **544 且 <968** / `320×568+1.3×` 零 overflow / 红档按钮底色 + 白字（含金档对照）/ 返回 true-false / 六槽位齐全；`test/m3/plant_confirm_dialog_test.dart` 3 例、`test/m3/garden_layout_v3_test.dart` +1 例扩容卡文案红线、`test/m3/plant_care_sheet_perk_test.dart` 改为 `contains` 分段断言。🔴 **变异 4 个全红**：M1 删 `maxWidth` → 实测 `Actual: 968.0`（反证「改前 = 968」为真）/ M2 `repeat` → `value = 0` / M3 铲除卡 `danger` → `gold`（**工程师用例逃逸，QA 补 1 例接线守后变红**）/ M4 文案改 1 字符 / M4b `→` 改 `->`。全量 **1636 全绿**、analyze **88/0/0**） |
| **F137** | 孩子端·花园·害虫待机动画 | 花园里的害虫（蝗虫）是**完全静止**的一张贴图，与木牌的呼吸动画对比明显「像个贴纸」（玄参 2026-10-19：「你说的给蝗虫做一个动画，你做一下，我看看效果」） | 不是 bug，是**演出缺失**：害虫分支只渲染静态浮标 + 清除按钮，没有待机态动态 | `garden_pot.dart` 新增 `_PestIdleWobble`（StatefulWidget + `SingleTickerProviderStateMixin`）：`AnimationController(1400ms)..repeat(reverse: true)` + `Curves.easeInOut`；浮动总行程 = span × **5%**（span = max(命中区 48, 视觉高)；实测真实浮标外接高 54.46 → 实测最大浮动 **1.362 = 2.5% 单侧**）、摆动 **±4°**；`Transform.translate`（外）+ `Transform.rotate`（内）叠加；`const Key kPestIdleAnimKey` 供测试取矩阵。**只包 `plant.hasPest` 分支，杂草不加**（草保持静态，避免满屏乱动） | ✅ 已完成（`test/m3/garden_pest_idle_animation_test.dart` 3 例：700ms 矩阵变化 + 2800ms 回起点 / `TickerMode(false)` 完全不动 / 只有杂草不挂动画。QA 独立探针复核：15 帧不同姿态 / 最大浮动 1.362 = 54.46×2.5% / 最大摆动 4.000° / 半周期回中 / 极值位置 `tap` 仍命中 `onClearPest`（Transform 反变换有效，孩子点得掉虫子）/ 布局矩形 `Rect(398.0, 409.9, 492.4, 464.4)` 全程逐像素不变（`Transform` 只改绘制与命中变换，不改 layout，与 `garden_interference_anchor_test` 零回归一致）。变异 M2（`repeat` → `value=0`）**双红**。🔴 **新坑位**：花园页现有**第二个无限动画**（原只有木牌呼吸）→ 任何挂载含害虫花盆的用例**禁用 `pumpAndSettle`**（已写入 `garden_pot.dart` 文件头禁令，C101-3） |

| **F138** | 孩子端·外壳 tab / 花园氛围音 | ① 在**花园** tab 进「家长天地」→ 设置完 → 退出家长天地 → 孩子端**直接落到「今日」tab**（不是回花园）；② 人停在今日 tab 不动，**能一直听见花园背景音乐**，且循环不停（玄参 2026-10-19 实测反馈，并追问「是故意这样设计的吗？可以回到花园页面吗？」） | **同一根因的两面**：家长天地入口是 `context.go('/parent')`（`parent_entry_action.dart:34`）—— `go` **替换整条路由栈** → 整个 `ChildShellPage` 连同局部状态 `_index` 被销毁；而全局 `childShellTabIndexProvider`（`shell_tab.dart`）**外壳销毁时无人清理**，残留 2（花园）。① 新外壳 `_index` 初值 0 → 回今日；② `IndexedStack` 会把 5 个子页全部 build，重建出来的花园页读 provider 判自己「可见」（`garden_page.dart:2182`）→ `_syncAmbientTimer()` 起播 + 每 `kGardenAmbientIntervalSeconds` 秒补播 → **今日 tab 上无限循环**。根因是**语义混用**：一个变量同时承担「记忆（上次/当前选中 tab）」与「可见性判据（这一刻有没有人在看）」—— 前者要跨外壳卸载存活（口径 A 要回原 tab），后者必须随外壳上下台变化。⚠️ 外壳销毁那一刻 `dispose` 确实调了 `stopGardenAmbient`，音乐是**新外壳里的花园页重新起播**的 —— 别修错方向 | **拆成两个 provider（语义各司其职）**：① `childShellTabIndexProvider` 改为**记忆**（跨卸载存活，`initState` 用它恢复上次 tab，越界回落今日）；② 新增 `childShellOnStageProvider`（bool，初值 false）= 外壳是否在台前；③ **可见性统一判据 = `onStage && tabIndex == 本页下标`**，三处消费者全改（花园氛围音 / 今日页升级演出 / `ChildTabAutoRefresh._isVisibleNow`，后者同时 `listenManual` 两个 provider 并由 `_recomputeVisibility()` 单点重算）；④ `_publishOnStage(true/false)` **延后一微任务**（Riverpod 的 `debugCanModifyProviders` 在 `initState`/`dispose` 直接改 provider 会抛「while the widget tree was building」），`dispose` 用 `initState` 抓的 notifier 字段（`ref` 已不可用），并加 **`_mountSeq` 挂载序号守卫**（路由转场时旧外壳 dispose 可能晚于新外壳 initState，无条件写下台会把新外壳打回「不在台前」→ 音乐永远不响）；⑤ 结算页两条返回合并 `_backToToday()`：**先写记忆 0 再 `go('/')`**（口径 B：专注结束仍回今日）；⑥ 🔴 **P1 防沉迷漏洞**：恢复 tab 等于绕过 `_onSelectTab` 的三道拦截（单次锁定 / 日总量到顶 / debug 绕过）→ 抽出 `_guardEntertainmentTab(int)` **与点 tab 共用**，恢复路径改为 `_index` 恒从今日起步 → await `_debugCapBypass` + await usage hydrate → 过闸门才切；被拦则**记忆同步归 0**（否则又是「看今日、听花园」的翻版）；⑦ **P2-a 竞态**：异步恢复窗口内孩子自己点了别的 tab → `ref.read(childShellTabIndexProvider) != target` 即**放弃恢复**（记忆是「最后一次主动选择」的真源） | ✅ 已修复（主理人亲跑全量 **1661 全绿**、`flutter analyze` **88 / 0 / 0**）。QA 独立复核：原始 bug 用**真实入口**独立探针复现（真实外壳 → 点花园 → 真销毁 → 重挂今日 → 推进 3×30s **起播 0 次**）；口径 A/B 均成立；P1 闸门与改前 `_onSelectTab` **逐字等价**、全仓排查**无新增绕过口**；变异 **M1~M7 + M6a/b/c/d 共 11 个全红**。🔴 本次最有价值的发现：三条**防御性代码**（`_mountSeq` 守卫 / 记忆越界回落 / await hydrate 探针）删掉后**全量 1646 仍全绿**（零覆盖）→ 已由 QA 探针 Q9/Q7/Q10 收编为正式护栏，现在删任一条必红。**观感实测**：正常设备恢复只有**首帧 1 帧（≈16ms，肉眼不可见，且该帧内不播音乐）**停在今日；刻意拖慢 SP 读到 200ms 才 13 帧（≈208ms）—— 属安全侧等待，**不**改成同步快路径（那会把 P1 漏洞开回来）。⚠️ 已知取舍：`/garden`、`/store` 独立路由是**死路由**（lib 内无调用点，仅深链可达），`embedded:false` → 可见性恒 true → 不过防沉迷闸门，已在代码注释登记，将来加入口必须补闸门 |
| **F139** | 孩子端·商店兑换确认卡 / 截图版调试 UI | ① 商店页点「兑换」弹出的二次确认卡仍是**裸 `AlertDialog`**（白底 Material 默认样式），与花园四张确认卡（种植/扩容/铲除/一键护理）的奶油金卡壳完全不同 —— 同一个 App 里点不同按钮弹出两种截然不同的卡片（玄参 2026-10-20 截图反馈「商店页面兑换确认卡片也需要美化一下」）；② 截商店图时两处调试入口会入镜：**花园页右上角「花期调试」入口**、**专注页右上角护眼调试角标**（`--dart-define=HIDE_DEBUG_UI=true` 的截图开关 `kHideDebugUi` 此前只接了「我的」页 / 家长今日页 / 家长设置页三处，漏了这两处） | ① 商店兑换卡直接 `showDialog` + `AlertDialog`，未接入 F136 的统一卡壳 `ChildConfirmCard`；② 截图开关是「逐个调用点接入」的枚举式设计，**新增页面不会自动继承** —— `kDebugMode` 全仓 16 处命中里，5 处是 UI 入口、其余是日志/诊断/业务闸门，前一批 C95 只接了其中 3 处 | **① 兑换卡接卡壳**（六槽位）：`hero=ConfirmCardBadge(Icons.redeem)` 金徽 / `title='确认兑换？'` / `rows=[兑换物品「小零食」、消耗阳光 −30 ☀、可用阳光 742 ☀(muted)]` / `warning='提交后需家长核销，核销通过才会扣除阳光。'` / `confirmLabel='确认兑换'` / `cancelLabel='再想想'`；`_onRedeem` 新增第 4 参数 `availableSunlight`（直接取 `_StoreLoad.availableSunlight`，与外壳金色数字 `StoreBalancePill` 同源 = `sunlightDisplayInt(余额 − 待核销)`，**不二次格式化**）。原正文首句「确定要用 30 阳光兑换「X」吗？」拆成三行明细（物品/消耗/可用），疑问语气由标题承担，**净增「换完还剩多少」这一信息**。<br>**② 两处调试入口接单点判据** `shouldShowDebugUi(debugMode: kDebugMode, hideForScreenshots: kHideDebugUi)`（花园页 / 专注页）。🔴 **只藏按钮不藏函数**：`focus_page.dart:481` 的 `if (!kDebugMode \|\| _finished) return;`（快进处理函数的领域闸门）**保留不动**；`child_shell_page.dart` 的防沉迷 bypass（366/394）**必须保持裸 `kDebugMode`** —— 截图开关是「UI 显示」语义，绝不能顺手拿来放开限时（已加反向红线用例钉死） | ✅ 已修复（主理人亲跑全量 **1694 全绿**、`flutter analyze` **88 / 0 / 0**）。测试：新增 `store_redeem_confirm_card_test.dart` 8 例（**全部从真实入口走**：挂真实 `StorePage` → 点 `RewardCard` 的「兑换」→ 才量弹窗）+ `screenshot_debug_ui_test.dart` 11 例（源码守卫 + 5 条守卫自检）+ QA 独立探针 `f139_qa_probe_test.dart` 14 例（宽度三档独立推导 / 同源双断言 / `warning`·`note` 槽位 / 320 系列按钮真实命中矩阵 / **改前 AlertDialog 对照** / 既有扩容卡对照）。宽度实测 390→**326** / 320→**256** / 1032@1.6→**544**（期望值由 `min(屏宽−64, 340×uiScaleOf)` 独立推导，未引用被测常量）。变异 **8 个全红**：M1a 删消耗阳光 / M1b 删可用阳光 / M2 「确认兑换」改一字 / M3 花园页改回裸 kDebugMode / M4 专注页改回裸 kDebugMode / M5 可用阳光换成不含待核销的裸余额 / M6a 删 cancelLabel / **M6b warning→note（C101 混用）**。🔴 **两处「改完仍全绿」的危险信号**（与 F136 的 M3 逃逸同型，已全部补守）：<br>· **M6b**：把「提交后需家长核销…」从 `warning` 挪到 `note`（文字一模一样只有槽位变）→ 交付用例 **8/8 全绿**，只有 QA 探针抓住 → 已补 3 条精确断言（`note` 必须 isNull / `warning` 逐字等值 / 三行 `muted` 分布 `[false,false,true]`）。<br>· **M8**：在同一文件**追加**第二个纯裸 `if (kDebugMode)` 入口 → 守卫 **11 例全绿**（根因：`indexOf` 只看第一处 + 反查正则要求必须有 `&&`）→ 已改 `_allIndexOf` 逐处过审 + 反查放宽为 `if \(\s*kDebugMode\b`（不误伤 `!kDebugMode` 形态），并自查出第三个假阴（第二处连 `if` 都没有时 `lastIndexOf` 会跨段拿到上一条合法守卫冒充 → 加片段长度上限 400 + 片段内不得再出现 anchor）。<br>⚠️ 已知取舍：守卫**禁止「谓词抽取」重构**（抽成 `bool get _x => shouldShowDebugUi(...)` 会判红）—— 静态文本守卫无法判定任意谓词等价，宁可误红让人来解释，已在文件头登记。⚠️ **小屏 + 特大字号**（320×568 @1.3）下卡内容超高限高（0.7×屏高）→ 按钮初始在视口外，走卡内滚动（属 F136 卡壳设计内行为，既有扩容卡同样如此；390@1.3 与 320@1.0 均正常，不影响截图）。下批若修：把 action 行移出滚动区（`Column(min, [Flexible(SingleChildScrollView), Padding(actions)])`），代价是改卡壳 ~15 行 + 回归 5 张卡 |

| **F140** | 平板·中央插图（结算页 / 专注页） | iPad Pro 13″ 上**结算页中央向日葵明显偏小**：文字很大、花很小，整页像「小图贴在大屏中央」（玄参 2026-10-20 截图反馈：「这个向日葵你看看是不是有点偏小了，是不是应该跟随平板等比例放大一些呢？」）。截图实测：花可见区 **170.6 × 215.7 pt**，只占屏宽 **16.5%**；同一朵花在手机 390 上占 **43.7%** —— 平板上只剩手机的 **38%** | 与 F129/F130 同源的**定尺寸元素漏乘倍率**，但这两处比卡片更难发现，因为「容器尺寸写死在代码里、看起来像素材本身就这么大」：<br>① `settle_page.dart` 中央向日葵容器 `260×260`、柔光晕 `300×300`、夸奖卡图标 `20`，**全页一次没调 `uiScaleOf`**；而文字走 `textScaler`（iPad 13″ 已放大到 1.6×）→ 文字放大 1.6 倍、花纹丝不动，视觉占比直接失衡；<br>② `focus_page.dart`（打盹屏）的花按可用高度自适应 `clamp(110, 230)`，**上限死写 230** → 平板 Expanded 再高也撑不过 230，与手机**同尺寸**（相对占比同样坍缩）。<br>两处都是「F129 把倍率从固定 1.3 改成随屏短边派生（iPad 13 = 1.6）」之后被放大的欠账 —— 分母变大、分子没变 | ① 结算页：`final double uiS = uiScaleOf(context)`，容器 `260 * uiS`、光晕 `300 * uiS`、图标 `20 * uiScaleOf(context)`；外层包 `FittedBox(fit: scaleDown)` —— **放得下时恒等变换（手机零像素变化）**，放不下时（手机横屏瞬间 / 未来更高倍率）等比收缩而非 `RenderFlex overflow` 报错；② 专注页：`clamp(110.0, 230.0 * uiScaleOf(ctx))` —— **上限随平板放开、下限 110 不乘**（下限是「极小屏地板」，平板永远触不到；手机倍率 1.0 → 行为逐位不变）；③ 两处承载容器各加稳定 `ValueKey`（`settle-sunflower` / `settle-sunflower-fx` / `focus-sunflower-stage`）供测试直接量真实渲染矩形。**手机侧全部 `× 1.0`，逐位等于改前值** | ✅ 已修复（新增 `test/m3/f140_tablet_sunflower_scale_test.dart` **9 例**，全部**从真实页面入口**量 `getRect()`，不自己传尺寸 —— C101-5 接线守）：结算静态花 手机 **260** / iPad 11″ **338** / iPad 13″ **416**（占屏宽 25.2% → **40.3%**）；庆祝帧容器与静态花**同值**（防两条分支只改一条）；夸奖卡图标 手机 **20** → iPad 13″ **32**；专注页打盹花 手机 **230** / iPad 13″ **368**；两页 iPad 13″ `takeException() == null` 零溢出。主理人亲跑全量 **1703 全绿**、`flutter analyze` **88 / 0 / 0**。🔴 **变异 5 个全红**（/tmp 私有副本，做完已删）：M1 静态花去掉倍率（+7 −2）/ M2 庆祝帧去掉倍率（+8 −1）/ M3 夸奖卡图标去掉倍率（+8 −1）/ M4 专注页上限退回死值 230（+8 −1）/ M5 专注页倍率退回死常量 1.3（+8 −1，验证的是「随屏派生」而非死倍率）。⚠️ **已知取舍**：按 C97 口径严格 `× uiScaleOf` 后，平板花占屏宽 40.3% vs 手机 43.7%（≈ 手机的 92%）—— 之所以能接近，是因为光晕 + 容器同乘；若玄参仍觉偏小，可给「结算页中央插图」单开一档专属加权（需新增口径条目，不在本批范围） |

| **F141** | 孩子端·弹窗体系（6 处裸系统弹窗 + 金色卡宽度） | 玄参 2026-10-20 反馈两件事：①「6 处同类裸系统弹窗没统一，其中专注页「确定结束吗？」最值得改，把这 6 个一起修改了」；② 截图「家长已确认你的成长任务」这张金色卡**太宽**——iPad 13 上几乎铺满整屏。**6 处清单**：专注页退出确认「确定结束吗？」/ 兑换被拒通知「🚫 兑换未被通过」/ 完美日「🌻 今日成长项全部完成！」/ 护眼提前结束「还没休息完就结束吗？」/ 等级锁标「请升级到完整版本功能」/ 付费引导「升级解锁」—— 全是 `AlertDialog` 默认白底 Material 卡，与 F134/F136/F139 已收口的奶油金卡壳**两套视觉并存** | **① 收口不彻底**：F136 抽 `child_confirm_card.dart` 时只接了三张「确认卡」，其余 6 处仍裸 `AlertDialog`（同一 App 点不同按钮弹两种卡）；**② 金色卡缺宽度约束**：`gold_notice_dialog.dart` 只有 `insetPadding`（左右 40）、**没有 maxWidth** → 卡片宽度 = 屏宽 − 80，iPad 13（1032）实测 **952**，而 `ChildConfirmStyle` 早在 F136 就收到了 544。**③ 顺带发现一个既有边界缺陷**：专注页退出确认原实现是 `showDialog<void>` + 两按钮各自 `pop()`，`barrierDismissible: false` 只挡「点卡外」**挡不住系统返回键** → 返回键 pop 出 `null` 时两个 onPressed 都不执行，专注永久停在 `_paused = true`（全屏黑遮罩「已暂停」，且 `_requestExit` 首行 `if (_paused) return` → 再也弹不出卡也退不出去）= **只能杀进程** | **① 两个卡壳各司其职**：确认类（①④⑥）走 `ChildConfirmCard`，通知类（②③⑤）走 `GoldNoticeDialog`。**② 给 `GoldNoticeDialog` 扩 5 项能力**：`title`/`footerText` 改可选（⑤ 原文案无标题）、新增 `confirmLabel`（③ 用「太棒啦」）、新增 `NoticeTone{gold,warn}`（②「被拒绝」用红色系，金色奖杯庆祝「被拒」是反语义；色值与 `ChildConfirmStyle.danger/dangerDeep` 同值、注释互指防漂移）、新增 `surfaceKey` 供测试量真实卡宽、`showGoldNoticeDialog` 加 `dialogKey` 让 ⑤ 的 `perkLockedHintKey` 仍可 `find.byKey`（🔴 `super.key` **只挂一层**，下传到内部 `Dialog` 会变 findsNWidgets(2)）。**③ 宽度收敛**：`ConstrainedBox(maxWidth: 340 × uiScaleOf)` 包在 `insetPadding` **外层**（手机 390 → 上限不生效仍 310 **逐像素零回归**；iPad 11 → 442；iPad 13 → **544**，收窄 43%）。**④ `ChildConfirmCard` 新增 `message`**（中性正文，插在 title 与 warning 之间——原文案是陈述句，塞 `warning` 会变红字警告、塞 `note` 违反 C103「warning 讲后果 / note 讲数字」）+ `showChildConfirmCard` 加 `barrierDismissible`（①④ 保留 false 原语义）。**⑤ ① 的 null 死锁顺带修掉**：判定改为「只有 `ok == false` 才算结束」，`true`/`null` 一律 `_resume()`。🔴 **⑥ 按钮权重由主理人拍板反转**：原两枚 `TextButton` 同权重，接卡壳后「结束」一度成为金色实心主按钮 → 孩子手滑即中断专注；改为 `confirmLabel: '再坐一会'`（主）/ `cancelLabel: '结束'`（次），文案逐字不变 | ✅ 已实现（主理人亲跑全量 **1748 全绿**、`flutter analyze` **88 / 0 / 0**）。**六处文案逐字零变更**由 QA 用「渲染层 `Text.data` 集合」逐处比对 `git show HEAD` 的删除行确认（6/6 通过）。新增 `test/m3/f141_confirm_card_unified_test.dart` **20 例** + QA 独立探针 `test/m3/f141_qa_probe_test.dart` **25 例**（转正护栏）。**两轮 QA**：一轮判 `Engineer` 打回——抓出 ② 的明细行回归（`amountText` 是 `Row` 非 flex 子节点 → 拿无界主轴约束，320×568@1.0 溢出 **6.5px** / @1.3 **55px** / 390+24字备注 **213px** / 3条+320@1.3 **328px**）；修法 = 名称 `Expanded(flex:3)` + 金额 `Expanded(flex:2)` 两列皆 flex（结构上不可能再溢出）+ 新增 `GoldNoticeItem.subtitle` 让「说明」不再借位金额槽。二轮判 `NoOne` 通过，并翻出 **NEW-F141-01**：「今日额度已满」6 汉字 = 96px ＞ 金额列 87.2px → 断成「今日额度已」/「满」，改走 `subtitle` 后 390 与 320@1.3 两档实测均 **1 行**。变异：QA 6 个全红（M1 ③退回裸弹窗 / M2 maxWidth 失效 / M3 去掉 barrierDismissible / M4 null 分支退回 / M5 去掉 dialogKey / **M6 ② 去掉 tone → 只有 QA 探针抓到，工程师 13 例全绿 = 覆盖漏洞已补**）。⚠️ **已知取舍（QA 定量登记，均不阻断）**：① 60/40 分割让名称列真机收窄 32~41px（−19%~−24%），长任务名「1分钟跳绳170个以上」由 1 行 → 2 行、单条卡高 +23px（这是「永不再溢出」的代价，玄参未抱怨前不调 `flex`）；② `GoldNoticeStyle.maxWidth/warnBadge/warnDeep` 与 `ChildConfirmStyle` **同值双份**（避免 import 环，注释互指，改一边会漂移）；③ `premium_gate.dart` 跨层 import `child/widgets/`（Dart 无环、analyze 干净，文件头已注理由）；④ 家长端仍有 ~10 处裸 `AlertDialog`（本批口径只覆盖孩子端 + premium_gate）。🔴 **方法论坑（新增）**：`flutter test` 默认字体是**等宽**，会把数字/空格算得比真机宽 ≈33px → **名称列收窄、行数变化在测试里量不出来**，判卡内行数须按中文字宽（汉字恒 1em）换算；要真机口径需在 `flutter_test_config.dart` 用 `FontLoader` 载入比例字体。⚠️ 环境坑：本机 `HTTP_PROXY/HTTPS_PROXY` 会把 `flutter_tester` 的 WebSocket 握手也代理走（报 `Invalid WebSocket upgrade request`、194 例全 load 失败）→ 跑测试**必须摘代理**；且**不要并发跑两个 `flutter test`**（残留 `flutter_tester` 进程会让后续 run 全红） |

| **F142** | 家长端·会员调试开关失效（权益双源）+ 平板今日/成长页布局 + C82 日志收口 | 三件事：① 玄参打开「模拟已解锁（仅调试）」开关后去花园扩容花盆，**仍弹「需要升级解锁」**（「你查查这是咋回事」）；② iPad 上今日/成长页内容比手机偏上、底部 5 个 tab 文字太小（玄参截图反馈：「5 个 tab 栏的文字显得太小了……背景图片和中间的内容卡片，以及漂浮的阳光，都往下移动 40px……平板的布局要跟手机的布局尽量保持一致」）；②-b（三轮）玄参 21:39 质问「同样是往下修改了 100px，为什么 iPad 11 和 13 看起来往下移动的距离不一样」——11″ 成长页「成长」胶囊↔向日葵头顶孔隙已很好，13″ 仍那么近；③ C82「盛开演出只播一次」小米真机复测**通过**，诊断日志待收口 | ① **权益态双源**：`debugSetPremiumUnlock` 只写 `debugPremiumUnlockProvider` + `entitlementProvider`（**UI 源**），没写 `MatrixEntitlementService._current`（**领域源**）；花园扩容最终闸门在领域层 `plant_growth_service.dart:1269` 的 `ent.quotaOf(FeatureKey.gardenPotCapacity)` → 仍按 free=4 拒绝。UI 侧 `garden_page.dart:1419` 读 provider 拿到 premium（按钮亮着）→ 表现为「看着是会员、一按就被打回」。原 `debug_unlock_switch_test` 只断言 provider 态 → **全绿逃逸**（「接线守」铁律再现）。② C67 冻结常量（今日卡 0.40 / 底图 0.37、成长 0.34）是手机与平板**共同基线**，平板整体偏上 ≈40pt；`NavigationBar` 走 M3 默认 label 12sp 不随平板倍率 | **① 双源收口**：新增独立接口 `DebugEntitlementOverride { debugOverrideCurrent(e) }`（**不改 `EntitlementService` 签名**，保 `_FixedTierEntitlementService` Fake 编译），`MatrixEntitlementService implements` 两个接口，实现 = `_current = e`（**不调 `_repository.write`**，不落库）；`debugSetPremiumUnlock` 内 `is` 判断后**显式 down-cast** 调用（Dart 类型提升不跨平级 interface）。开关改名「**会员模式（仅调试）**」+ subtitle「打开即解锁全部付费功能；重启 App 后失效」。**② 平板下移（两轮拍板，总量 100）**：一轮 40pt（18 时）落地后玄参实测「感知不到变化」（40/1194≈3.3% 屏高，截图实测卡顶 43.3% 与机器量测逐位吻合=生效但不可见）→ 二轮（20 时）**总量 100pt**。⚠️ 方法论：给「下移 N」拍板必须换算屏高百分比讲清幅度。新增 `kTabletContentDownshift`；今日 `sceneGap = max(0.40H+d, panelLine+0.03H)`、底图锚点 `0.37+d/屏高`、气泡/徽章 top +d；成长 `0.34H+d` + 底图同源（4 处传参统一抽局部变量）。🔴 **d 只加在 max 第一条**——两支都线性含 d，任意增量下都不会出现 +2×。**三轮（随屏宽比例化）**：底图 cover 铺满宽度 → scale ∝ 屏宽（成长图 1408×3104：11″=0.592 / 13″=0.733），向日葵头顶屏上位置 = 分界线 −（头顶→分界线图内距离）× scale —— 同量 100pt 下移在 13″ 被稀释 ≈78pt，净效果 13″ 头顶反而比 11″ 高 ≈16pt。修法 = 实际下移量改为 `kTabletContentDownshift × 屏宽 / 834`（单点纯函数 `responsive.tabletContentDownshiftOf`，两页 `_contentDownshift` getter 消费；基准常量 `kTabletDownshiftReferenceWidth = 834`）。**③ tab 栏放大**：平板 `NavigationBarTheme` 覆盖 label `12×uiScaleOf` / icon `24×uiScaleOf` / height `80×uiScaleOf`，选中 onSurface / 未选中 onSurfaceVariant（`WidgetStateProperty.resolveWith` 保 M3 语义），**手机裸 NavigationBar 零覆盖**。**④ T3 收口**：删 GARDENFX / GROWTHFX-UI / AMBDIAG 三套埋点（garden 17 处 + overlay 2 处 + audio 55 处）+ 三块「只为日志存在」的死代码（`_attachSessionDiagnostics`+3 字段、`abandon` 局部函数、2 个日志专用变量） | ✅ 已实现（新增 `f142_premium_mode_switch_test` **5 例**——含**真实入口 E2E**：开开关→真实 GardenPage→点扩容格→确认卡→**DB 容量 6→7**、零 tier 参数；不落库断言 `writeCount==0`；变异 M1 `is` 短路 / M2 不赋值**双红**。`f142_tablet_layout_shift_test` **13 例**：手机零回归 4（含 `cardTop−panelTop==3%H` 与「不含+40」反向断言、手机 tab 栏 `NavigationBarTheme` 三字段全 null + 实测栏高 80）+ 平板下移 4 + tab 栏 4 + 常量自检 1；iPad11 卡顶 484→**584** / 呼吸带 36.3 不变 / label **15.6**，iPad13 **650.4** / label **19.2** / 高 **128**。主理人独立复核 Q2：`_attachSessionDiagnostics` 纯日志订阅零业务副作用、全仓 `AudioInterruptionEvent` **0 消费点**，删除安全；C82 稳定 `ValueKey` / in-flight 闸门 / 票据刷新一行未动，盛开演出守卫全绿。主理人亲跑全量 **1766 全绿**（+18）、`flutter analyze` **88/0/0**。**QA 独立轮次**（轻量模型绕过平台限流）：路由判定 **NoOne 通过**、全量 **1783 全绿**（QA 独立探针 +17：`f142_qa_probe_test` 4 例 + `f142_qa_layout_probe_test` 11 例 + print 探针 2 例）、变异 **5 条全红**（M4c 如实报：今日页 sceneGap 首支 +40 在平板上是冗余保险——max 第二支恰好相等，改 0.37/0.40 基线时需重评）。**双源全量枚举**揪出第二个双源功能：`titlePerks`（`plant_growth_service.dart:251` 的 `can(FeatureKey.titlePerks)` 域层防线）——随本次修复一并痊愈（探针实测开关切换 false→true→false），其余 `FeatureKey`（oneClickCare / taskTemplateCount / rewardTemplateCount / deepReport / multiChildProfile）全部单源无漏网；音频删除证据链复核通过（真实中断路径 = `child_shell_page:293` 生命周期 → `suspendForBackground()`，与被删订阅零交集）；布局 A/B 实测手机逐位 0 / 平板精确 +40 / 呼吸带恒 3%H；tab 栏 label 不裁字有 SDK 级证据（M3 `NavigationBar` 内部 `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`）。**三轮（随屏宽比例化）**：受影响 5 文件 **70 例全绿**、analyze **88/0/0**。iPad11（834 宽 = 基准档）全部断言**逐位不变**；iPad13 实测卡顶 **674.14**、分界线 **632.86**、成长页起点 **591.58**（= 基线 + 100×1032/834 ≈ 123.741）；QA 探针期望改「`100 × 屏宽/834` 字面算式」保持独立性（不引用被测常量）。**四轮（当晚目检通过后追加两项，玄参拍板）**：① 平板称号徽章弃 v4 右对齐、回左上角「贴花头上方」（left = 0.04W；top = 花头立绘顶 − 8 + 上移自身高；v4 两常量废弃零消费点仅存档。cover 放大拉散手机「0.11H vs 花头」相对关系，0.11H+100 ≈ 231 会压进花脸 140~505，必须跟花头几何走）；② 平板漂浮阳光改为「中心 ≈ 花脸中心 y」（0.21875 归一化，经 `bgScreenYFromPanelLine` 从分界线实测值反算；iPad11 top 402.5→≈197、iPad13 467.7→≈202.5），**手机保持 cv2 蓝框定稿 0.25H 零回归**。受影响 4 文件 57 例全绿（badge_bounds 平板档新增「底边=花头顶−8」「∩立绘=∅」断言、QA 探针 Q3-③ 改齐平字面算式）。已知遗留：徽章 top+增量无专项断言（低风险，同模式 E2E 全绿，后续补）） |

| **F148** | 孩子端·花园·花期调试面板→「预览首启欢迎页」→「查看完整隐私政策」按钮 | 预览欢迎页上点「查看完整隐私政策 ›」**毫无反应**（玄参 2026-10-23 目验 C110 批时反馈） | 首启告知 2.0 实现时写成了 `onPressed: preview ? null : () => context.push(...)`——预览模式下按钮被**禁用**（null = 置灰不可点），设计意图本是「预览不写状态」，误伤了条款入口 | `consent_page.dart` 统一为 `onPressed: () => context.push('/privacy-policy')`（政策页守卫本就免同意放行，预览跳转零状态写入）；新增接线守用例（mini GoRouter 真实入口：预览态点入口 → 政策全文页出现 + `consentedPolicyVersion()==0`）。🔴 附带坑：该用例 `pumpAndSettle` 超时——GoRouter 异步守卫（读 SP 的 Future）在 FakeAsync 下每帧重触发 rebuild，固定 pump 两帧替代；🔴 tap 前必须 `ensureVisible`（按钮在测试视口外，Offset(400,778) 越界落空） | ✅ 已修复（`6c0250f`），定向 12 例全绿 + 全量 3162 全绿、analyze 77 持平，待玄参模拟器复验 |

| **F150** | 家长端（PIN 门内 设置 → 阳光赠予）→ 孩子端 | 家长赠予阳光成功后，孩子端**毫无感知**——没有金色提示卡弹出，只有余额数字静默变了（玄参 2026-10-23 晚反馈） | 赠予实现只做两件事：写 `sunlight_ledger`（refType=`parent_gift`）+ 自增 `economyRevision` 让孩子端各页**静默刷新余额**——从设计起就没有「到账提醒」逻辑；且孩子端 shell 在家长天地 pop 回来时也没有任何检查钩子（路由回来无信号） | 三层修复：① `SunlightRepository` 新增 `latestByRefType`（DAO/接口/实现三点，childId 过滤在实现内）；② `SettingsStore` 新增按孩子分键的 `ackedParentGiftId`（单值 id：只弹最新一条，余额对得上即可）；③ shell 新增 `_checkParentGiftNotice`，触发时机**只有两处**：外壳首帧后 + RouteAware `didPopNext`（家长天地 pop 回孩子端）——**刻意不挂 economyRevision 监听**（家长还在家长端操作时弹卡会挡住家长）。配套基建：全局 `childShellRouteObserver` 注册进 `GoRouter(observers:)`（14.8.1 支持），shell `with RouteAware`。金色卡走 `showGoldNoticeDialog` 统一壳（C105 槽位纪律：amountText 只放 `+N`） | ✅ 已实现待玄参验收（全量测试跑批中）；新增 `parent_gift_notice_test.dart` 4 例（首帧弹卡/去重/revision 路径绝不弹/didPopNext 弹卡）+ c90 隔离 2 断言 |

| **F160** | 上架流程·iOS 二进制上传 | build **2100** 上传到 App Store Connect 后收到苹果拒收邮件：`ITMS-90683: Missing purpose string in Info.plist` —— `Runner.app` 缺少 `NSMicrophoneUsageDescription`；**本项目从不录音**，若不是这次拒收根本不会想到要声明麦克风 | **不是自研代码，是传递依赖**：`just_audio`（BGM/SFX 播放）依赖 `audio_session`，其 iOS 源码 `Sources/audio_session/DarwinAudioSession.m` 内置了 `recordPermission` / `requestRecordPermission:`（供录音场景使用）。Apple 的静态检查器**只看二进制里有没有这些符号**，与运行时是否真的调用无关，因此要求配套 purpose string（苹果邮件原文：「While your app might not use these APIs, a purpose string is still required.」）。同理**本地模拟器/真机 debug 包完全测不出来**，只有上传后的服务器端扫描会拦 | ① `ios/Runner/Info.plist` 新增 `NSMicrophoneUsageDescription`（英文基串，含注释说明来由）；② `ios/Runner/en.lproj/InfoPlist.strings` 同键英文串；③ `ios/Runner/zh-Hans.lproj/InfoPlist.strings` 同键中文串（文案：只播放音乐和音效、不录音、也不请求麦克风权限，此说明为系统音频播放组件所要求）；④ `pubspec.yaml` 版本 `1.0.0+2101` → **`1.0.0+2102`**（2101 归档带同一缺陷，重编前先换号，避免在 Organizer 里误传旧包）。**未采用**「Podfile `post_install` 给 audio_session 加 `GCC_PREPROCESSOR_DEFINITIONS = AUDIO_SESSION_MICROPHONE=0` 编译期剔除」方案——改第三方 pod 编译设置有构建失败风险，而每次失败都要重走「编译→上传→等 15–30 分钟→收邮件」循环，苹果已明示加串即可，故取确定路径（留作后续可选优化） | ✅ 已修复待上传复验。取证：`grep -rl "requestRecordPermission" Frameworks/*/* Runner` 仅命中 `Frameworks/audio_session.framework/audio_session`；附带体检另扫 10 类敏感 API（AVCaptureDevice / PHPhotoLibrary / CLLocationManager / CNContactStore / CBCentralManager / ASIdentifierManager / CMMotionActivityManager / SFSpeechRecognizer / MPMediaLibrary / HKHealthStore）**全部 0 命中**，不会二次同类拒收。用户侧零感知：因从不调用 `requestRecordPermission`，**系统永不弹麦克风授权框**，App 隐私标签仍为「不收集数据」。🔴 方法论：**「模拟器跑通 / 真机装得上」不等于「苹果收得下」**——上传后的静态扫描是独立的第三道关，任何新增插件都要按「是否引用敏感 API」复核一遍 |

| **F161** | 孩子端·成长页任务卡（**仅英文 + 仅手机**） | 点「我做到了」后卡片**高度暴涨**（256pt）、任务标题被挤成**逐字母竖排**（`R e a d f o r 2 0 m i n u t e s` 竖成 13 行），右侧多出一个橙色 `Waiting for approval` 胶囊（玄参 2026-10-29 英文状态截图反馈） | 三层东西抢同一行宽度：① 橙色状态胶囊 `_statusCapsule` **无宽度上限**、19 个字母不换行，按内容撑到 ≈219pt；② 同一行的 `Daily` 徽章再占 ≈70pt；③ 标题是**唯一的 `Expanded`**，只剩 **26.6pt** → 英文只能逐字母折行。中文「等家长确认」6 字 ≈126pt 挤不动标题，平板屏宽怎么分都够 —— 所以只有「英文 + 手机」这一组合暴露 | ① 胶囊加 `maxWidth` 上限 = 屏宽 **32%**（手机 ≈125pt），超长在胶囊内折两行（`flexible` 参数 + `ConstrainedBox`）；② 标题行由「`Daily` + `Expanded(标题)` 硬挤一行」改为 **`Wrap`**（放不下就让标题整行下移，`Daily` 不再与标题争宽）。🔴 **只修①无效**：第一版只限胶囊宽，测试立刻报标题仍 26.6pt，才发现 `Daily` 徽章也在同一行争宽，最终两处一起修。实测标题宽 26.6 → **103.6pt**，卡高 256 → **64pt**。新增 `test/m3/f161_child_card_long_status_test.dart` 3 例（英/中/平板宽屏） | ✅ 已修复（全量 **3288 全绿**、analyze **77/0/0**）。变异验证：去掉胶囊 `maxWidth` → 英文用例立刻红（确认测试真能抓） |
| **F162** | 孩子端·商店「确认兑换」卡（**仅英文**） | 弹窗右侧 **`RIGHT OVERFLOWED BY 22 PIXELS`**（黄黑斜纹条），左侧 `Item` 被压成单字竖排 `I t e m`（玄参 2026-10-29 英文状态截图反馈） | **与 F161 同一病根、另一个文件**：`child_confirm_card.dart` 的 `_RowLine` 是 `[图标][8][Expanded(名称)][8][裸 Text(取值)]` —— 取值**无任何约束**。中文取值是金额 `−100 ☀`（≈60pt）所以从没暴露；英文这一行取值是**奖励名** `「Watch one cartoon episode」`（≈240pt），直接顶穿面板右边界，并把名称挤到 ≈12pt | 两列**都** `Expanded`（`_kNameFlex=2` / `_kValueFlex=3`，取值 `textAlign: right`）。🔴 **必须 tight 不能 loose**：loose 下短取值会缩到内容宽 → 金额贴不住卡边、「浮空」。新增 `test/m3/f162_confirm_card_long_value_test.dart` 4 例（英文长值零溢出+名称不竖排 / 取值贴右 / 中文短值单行 / iPad13 双口径） | ✅ 已修复（全量 **3292 全绿**、analyze **77/0/0**）。变异验证：取值退回裸 `Text` → ①②④ 红（`overflowed by 215 pixels`，测试等宽字体放大比例所致），③ 中文仍绿（符合预期）。⚠️ 已知影响：全仓只有商店这一处取值是长文本，其余确认卡取值均为金额 |
| **F163** | 孩子端·花园「养护卡」（**英文 + 手机**） | ① 右上角垃圾桶下方红字 `Remove` 折成两行、**末行只剩一个孤字母 `e`**；② 并排按钮里 `Fertilize +0.8%` 被截成 `Fertilize +...`，**施肥增幅百分比正好被吃掉**（玄参 2026-10-29 小米 14 Pro 截图反馈，两处都用红框标出） | **与 F161/F162 同一族：容器给了死宽度、文字却不许收**。① 铲除列是 `SizedBox(width: 44)`（命中区硬要求），11px 文字只有 ~40pt 可用，真实字体在字号 1.0 下正好卡线，系统字号一大就折行；② 两个按钮各占一半（小米 14 Pro 档 ≈139pt），扣内边距与图标后文字区只剩 ~101pt，英文标签需 ~104pt → `maxLines:1 + ellipsis` 直接吐省略号。中文「施肥 +3%」7 个字符，所以从未暴露 | 两处都改「**单行 + `FittedBox(scaleDown)`**」：宁可整词等比缩小，绝不折行、绝不吐省略号（中文缩放比 = 1.0，视觉零回归）。新增 `test/m3/f163_plant_card_long_label_test.dart` 4 例（en 1.0 / en 1.3 / zh 1.3 / iPad13 1.3）。⚠️ 卡宽不是拍脑袋：`392（小米 14 Pro 逻辑宽）− 24×2（Dialog insetPadding）− 12×2（容器内边距）= 320`，与真机截图实测一致；断行数用 `RenderParagraph.getBoxesForSelection`（不按像素断行），断截断用 `didExceedMaxLines`，另加「标签矩形必须落在自己那颗按钮内」的几何断言 | ✅ 已修复（全量 **3296 全绿**、analyze **77/0/0**）。变异验证：两处退回裸 `Text` → 4 个用例全红（`Remove` 实测 2 行、肥料标签 `didExceedMaxLines=true`）。**玄参 2026-10-29 iOS 模拟器（默认字号）验收通过**——他原先报的「Remove 掉单个 e」「施肥进度看不见」两处均已正常；提交 `897d0f3` |
| **F164** | 全仓英文挤压/溢出**排查批**（孩子端成长页 + 家长端成长任务页 + 任务编辑弹窗 + 花园花盆标签） | 玄参 2026-10-29 要求「把同类问题一次排查完」。静态扫描全仓 `Row` 内「裸 `Text` 与 `Expanded/Flexible` 混排」共 **13 处**候选，挑高危页实测：① 孩子端成长页进度头行溢出（392 宽 **428px** / 320 宽 **500px**）；② 家长端成长任务页标题行（392 **354px** / 320 **426px**）；③ 任务编辑弹窗（320 档：滑块行 **20px**、内容分类下拉 **24px**）；④ 花盆标签**不抛异常但静默截断** —— `Need 120☀ more` 在格宽 96 与 118 下 `didExceedMaxLines` 均为 true，**被吃掉的是价格** | 与 F161/F162/F163 **同一族**（容器给死宽度 / 裸 `Text` 无约束抢宽）。修法按场景分两种：①② 把「可换行的文字组」收进 `Expanded(Wrap)`，行尾定长元素（百分比 / 按钮）留在外面恒贴边；③ 窄屏（<360pt）收窄弹窗 `insetPadding` 40→16（内容 +48pt），主流档传 null 保持默认；④ 两处花盆标签改「单行 + `FittedBox(scaleDown)`」（宁可整词缩小，绝不吃金额） | ✅ 已修（全量 **3314 全绿**、analyze **77 info / 0 error / 0 warning**）。新增 `test/i18n/f164_overflow_probe_test.dart` **18 例**（8 个页面/入口 × 320/392 两档 + 加盆格 2 档）；探针用 `FlutterError.onError` 抓**完整出错 widget 行号**，非只取一句 overflow 文案。变异：④ 退回裸 `Text` → 两例立刻红（`exceeded=true`）。⚠️ 实测**通过、不需改**的页面：孩子端今日/商店/我的/阳光明细、家长端今日/购买/奖励/设置/报表段。⚠️ 已知未修：选种卡**背面**标题行（植物名 + Spacer + `Tap to flip back`）在 320 档 + 1.3 字号下理论溢出 ≈7px（392 档实测安全），需点开选种弹窗再翻牌才能复现，留待后续。**玄参 2026-10-29 iOS 模拟器（默认字号）验收通过**——成长页「I did」确认卡、成长页进度头行、商店确认兑换卡、花园养护卡 + 花盆标签、家长端任务页 + 编辑弹窗五处全部正常；提交 `897d0f3` |
| **F165** | 家长端·成长项 / 奖励「新增」达免费上限时的提示条（**免费用户**） | 黑色提示条**永久驻留**：不点「Unlock All」就永远挡在屏幕底部；切到孩子端还在、进会员页也不消失，只能杀 App；且深色底与本 App 暖米白风格冲突（玄参 2026-10-29 截图反馈，原话「这个很严重，影响免费用户的体验」「黑色的弹窗也太丑了」） | 原实现是**带 action 的 SnackBar**，`duration: 1000ms` 形同虚设，三条框架侧缺陷叠加：① Flutter 的 SnackBar 计时逻辑里，`snackBar.action != null && mediaQuery.accessibleNavigation` 时**直接 return 不关闭**（本提示恰好带按钮）；② 同一处 `build` 还要求 `route == null || route.isCurrent` 才建 Timer → 用户点「解锁全部功能」跳页、或切 tab 之后计时器**根本不启动**；③ `ScaffoldMessenger` 挂在 MaterialApp 层 → 提示**跨路由存活**。另：M3 浅色主题 SnackBar 走 `inverseSurface`（深灰近黑）→ 就是那条「黑条」 | 新增 `presentation/shared/quota_notice.dart`：**自绘卡片浮层**（居中偏下、配色全部由 `ColorScheme` 派生 → 明暗/两套皮肤自动适配、圆角 20 + 柔和阴影 + 描边、锁形图标 + 主题色按钮），**独立 `Timer` 自清**（2.8s + 0.4s 兜底，完全不依赖路由状态）、点按钮**先撤浮层再跳转**（不留残影）、重复触发**只保留最新一条**（连点不堆叠）、浮层外区域不拦截点击。`PremiumQuotaGate.onTap` 改走它（**签名不变，3 处调用点零改动**）。附带：`theme.dart` 补 4 套 `SnackBarThemeData`（暖棕 / 青灰 × 明暗），把其余 27 处「成功/失败」提示从默认深灰黑换成品牌色系（不改 behavior，零布局风险） | ✅ 已修复（全量 **3320 全绿**、analyze **77 info / 0 error / 0 warning**）。新增 `test/m3/quota_notice_test.dart` **6 例**：出现 + 断言**非 SnackBar** / 到时自清 / **🔴 跳页不残留** / 点按钮先撤后跳 / 连点不堆叠 / **accessibleNavigation 下仍消失**。变异：去掉自清定时器 → T2/T3/T6 三例全红（正是「常驻」三条守卫）。既有 3 处测试（`en_switch_guard` / `phase4_gating`×2 / `premium_unlock_table`）补 pending-timer 排空，**断言强度未放宽** | ✅ 玄参 2026-10-29 在 iOS 模拟器验收通过（原话「已经测试过了，修复好了」）；提交 `469f33f` |
| **F166** | 家长端·设置页「关于与反馈」+ 孩子端·花园「锁定加盆格」 | 两件事（玄参 2026-10-29 提出）：① **用户联系不上开发者** —— 全 App 零联系方式（设置页只有隐私政策 / 删除数据），有 bug 想反馈也无处可说，原话「没有这个说明的话，用户是不是很难联系到开发者提供有价值的信息？」；② **免费档只有 4 个花盆、到顶后什么提示都没有**，给孩子「花园就这么大、不能多种」的印象，白丢一个向父母提诉求的驱动，原话「少了一个多种花盆的驱动力」「应该是得展现可扩展花盆的图标，但是这个图标仅用于提示、展示使用，不用于孩子操作」 | ① **零反馈通道**：设置页「数据与隐私」分区只有隐私政策 + 删除入口，从设计起就没有联系方式（也缺 App Store 审核期待的「可联系到的开发者」）；② **口径过严**：阶段 4 的 D4 口径规定「free 档直接不渲染扩容格」，`ExpandPotSlot.unlockable=false` 早已为此预留却无人调用 —— 本意是防销售，实际连「花园可扩展」这个事实一起藏了 | ① 新增「关于与反馈」三分区：**版本号**（纯展示，`onTap: null` 不画 chevron）/ **联系开发者**（`mailto:` 预填主题含版本名、正文含版本名+构建号+平台）/ **官方网站**（`sunfocused.cn`，系统浏览器）；抽 `core/utils/external_link.dart` 作**唯一跳转入口**（可覆写 opener → 单测能断言「点了哪个 URL」，且不引 `url_launcher_platform_interface` 依赖）；打开失败回落「打不开，请手动用 xxx」，绝不静默。版本号走 `kAppVersionName/kAppBuildNumber` 常量并与 `pubspec.yaml` 做**同源断言**（漂移即测试红）。② 花园页改判：`_capacity >= capLimit && capLimit < kPremiumGardenPotQuota` → 渲染 `ExpandPotSlot(unlockable: false)`（锁图标 + 「需解锁」），点击走 `showQuotaNotice` 居中浮层「这里还能再种更多花！跟爸爸妈妈说说…」**不传 action** → 无价格 / 无付费墙 / 无扣费路径（不读不改阳光、不弹确认卡）；买断档满 12 仍不渲染。同步把 `_potCapLimit` 提到局部 `capLimit`（一次读取，build/回调一致）。新增 `test/m3/f166_about_section_test.dart`（11 例）+ `garden_layout_v3_test.dart` F166 组（4 例）；D4 改判后更新三处旧断言（`findsNothing` → 「渲染但 `unlockable=false`」，门控本体不变） | ✅ 3348 全绿 / analyze 77 info·0 error·0 warning；**玄参 2026-10-29 验收通过**（原话「两个功能测试都 OK」，含锁定加盆格只提示不扣费、关于与反馈三行）；变异验证：`onTap` 接回扩容流程 → 「只提示」用例红；删锁定分支 → 三处档位守卫红；提交 `e2cc5ec` |

| **F167** | 开发环境·Xcode ⌘R → iPad Pro 13 模拟器（**非 App 缺陷**） | 从 Xcode 启动后 App **卡在纯白空白页**，反复杀进程重进、连试 3 次都进不去（玄参 2026-10-29 报两次，两次机理不同）。①② 白屏时进程**其实还活着**，业务代码一行没跑或主线程死锁 | **两次两种机理，共同点是「调试器把进程扣住」**：<br>**第一次**（⌘R 后点 ⏹ 停止按钮 → 再启动）：3s 采样 2513 个样本全停在 `FlutterViewController dealloc → FlutterEngine destroyContext → Dart isolate shutdown（清 finalizer）→ interposed_sqlite3_finalize → isBulkReadStatement → __assert_rtn → abort`。即「销毁界面时 Flutter 引擎走 isolate 关闭流程，Dart 去 finalize SQLite 语句，SQLite 层触发断言 abort，主线程卡在 abort 路径不返回」，而 `Parent Process: debugserver` 不回收 aborted 子进程 → 僵尸体占着窗口 → 新实例起不来。<br>**第二次**（本次验收中，卸载重装后 ⌘R）：采样显示进程**占 8 MB、卡在 `dyld4::prepare → notifyDebuggerLoad → lldb_image_notifier`** —— 连动态库都没加载完，一行 Dart 都没跑。系统里同时挂着**两个 debugserver**（本次的 12761 + 上次白屏残留的 99699），新进程被僵尸调试器堵在镜像通知回调上 | **不是代码问题，不修业务代码。**处置与规避：<br>① 一旦白屏，标准三步：`xcrun simctl spawn <udid> launchctl list \| grep sunflower` 取 PID → `sample <pid> 3` 看主线程停在 dyld 还是 sqlite_finalize → 杀 App + `pgrep -fl debugserver` 杀掉**所有** debugserver（含残留）→ `simctl shutdown/boot` 重启模拟器。<br>② 日常规避：**不要按 Xcode 的 ⏹ 停止按钮**（那是强杀，最容易留僵尸）；要退出用 `flutter run` 的 **q**，或在模拟器里上划关掉。<br>③ 第二次白屏后实测：杀掉两个 debugserver + 重启模拟器 → `simctl launch`（无调试器）**正常进首启同意页**，业务代码与数据全好。<br>④ **真机不会遇到**：用户从后台划掉 App 是 SIGKILL，根本不走 dealloc / debugger 这条路径，**不影响上架** | ✅ 已定位，**非 App 缺陷**（环境层面，用户侧零影响）。验收其余 6 项均通过，内购 7 项全绿（见上架手册 §15）｜✅ 已提交 `5cf1e6e` |

| **F168** | 孩子端·花园「收集幽灵」动效（**晨露多槽位累积后**） | 点花盆头顶的收取图标时，屏幕右侧弹出 **`RIGHT OVERFLOWED BY 4.0 PIXELS`** 黄黑斜纹条（玄参 2026-11-01 截图反馈，原话「在花朵晨露的时候，如果累积的多了，点击的时候会在右侧出现一个溢出的问题」）。提示条文案本身很短（`盛开的礼物：+1 植物碎片`），与文案长度无关 | **`CollectGhost`（收集幽灵）是裸 `Row(mainAxisSize:min)`**，而调用方 `_showCollectGhost` 用 `Positioned.fromRect(花盆格矩形)` 把它**锁死在格子内**：C45 聚合后一株最多 4 个图标（阳光 + 碎片 + 种子 + 礼包），单个命中区 `42 × uiScaleOf`，**3 个 ≈126pt > 手机格宽 ≈108pt** → 必然溢出。常驻的 `BloomRewardIconsBar` 早就包了 `FittedBox(scaleDown)` 兜底，**只有飞走的幽灵漏了这一层**（代码注释里甚至已写「原按条收集会把图标排挤爆」，但当年只补了常驻条）。靠右的花盆格右缘贴近屏幕右缘 → 视觉上就是「在屏幕右侧溢出」 | `CollectGhost.build` 的 `child: Row(...)` 外包 `FittedBox(fit: BoxFit.scaleDown)`，与常驻条**同一口径**：图标多 → 整体等比缩小，**绝不横向溢出、绝不裁切**。新增 `test/m3/garden_collect_ghost_overflow_test.dart` **2 例**（手机 360 屏 + 平板 768×1024 走 `uiScaleOf`），构造「4 盆 × 每盆 4 条到期晨露」的高密度真实场景，点收取后断言 `takeException() == null` 且幽灵仍正常渲染；**修复前该用例实测 `A RenderFlex overflowed by 18 pixels on the right`**（真机截图 4px，尺寸不同） | ✅ 已修复（变异：还原裸 Row 即变红）｜✅ 已提交 `a0eff53` |

| **F171** | 孩子端·花园晨露（**长期不收集**） | 玄参 2026-11-01 提问：「晨露如果上一次没收集，第二天是自动收集还是就在这儿叠着等玩家收集？」——查证发现是**无限叠着等收集**，同一株可并排堆多份晨露图标（F168 只兜住了视觉溢出，数量本身无上限） | 晨露在**开花瞬间**就把整个花期的每个 08:00 **预登记**进库（`_enqueueBloomRewards`），到点即「可收集」；`pendingBloomRewardsDue` 只按 `dueAt <= now` 过滤，**没有任何数量上限**，也**不会自动收集**（唯一自动入账的是「花谢/枯萎/植物消失」→ `_autoSettleUncollectibleRewards` 兜底）。⚠️ 实际影响面经核算**小于初判**：普通花期 3 天 → 单花期最多 3 条、精品 4.5 天 → 最多 4 条，且花谢时全部兜底清空，**「无限累积」在现有机制下不会发生**（此前口头判断「出门一周挂 7 条」有误，已更正） | 新增 `kBloomDewPendingMax = 3` + `PlantGrowthService._autoSettleOverflowDews`（`tickAll` 内、排在花谢兜底**之后**）：按株分组、按 `dueAt` 升序、**保留最早 3 份**给孩子点，其余当场结算入账并置 claimed（奖励不丢、界面有天花板）；**只算每日晨露、不含开花瞬间奖励**；双保险再判 `_isRewardCollectible` 防重复入账。提示走**独立通道** `tickAll(dewOverflowSettled:)` + 新文案 `garden_dew_overflow_settled`（zh/en），与花谢兜底 `autoSettled` 分开（两者互斥）。**零 schema 变更** | ✅ 已实现（全量 **3370 全绿**、analyze **77 info / 0 error / 0 warning**、源码指纹跑前跑后一致）。新增 `bloom_care_dew_test.dart` 4 例：5 份 → 保留最早 3 份 + 后 2 份入账 / 正好 3 份零结算 / 瞬间奖励不占额度 / 连续两次 tick 幂等。变异验证：`kBloomDewPendingMax` 改 99 → 2 例立刻红｜✅ 已提交 `a0eff53` |

| **F172** | 孩子端·花园「一键采集」收集提示（**一次收多条时**） | 新增「一键采集晨露」后，一次收 4 株晨露时提示条写成「+6 ☀ 阳光 · +6 ☀ 阳光 · +6 ☀ 阳光 · +6 ☀ 阳光」——**同一句复读 N 遍**，孩子读不完、也看不出「一共收到多少」（本批自查发现，玄参尚未实机看到） | `_collectRewards` 的合并提示是**逐条正文用 `·` 拼接**（`outcomes.map(_outcomeParts).join(' · ')`）。这条设计在「点单个图标只收 1 条」时没问题，但 C45 聚合后「点一株头顶多个图标」就已开始复读，一键采集把它放大到 4~12 条 | 新增 `GardenPage._batchRewardBody`：**单条仍走 `_outcomeParts`（逐字不变）**；多条则按类目合并——阳光求和、碎片求和、**分解行单列**（`decomposedSeedSpeciesId` 的碎片已记在 `fragments` 上，混进总碎片会重复计）、种子按物种**去重** → 「+24 ☀ 阳光」。纯展示改动，**不碰发放与账本** | ✅ 已修复（变异：提示退回逐条拼接 → 2 例红）。测试 `test/m3/one_click_collect_dew_test.dart` 断言 4 条合并成「+24 ☀ 阳光」、2 条合并成「+12 ☀ 阳光」 |

| **F174** | 孩子端·花园「杂草 / 害虫」干扰物的**惩罚范围**（`plant_growth_service.dart`） | 不是界面问题，是**成长时间被多算损失**：① 有虫/草时，从「上次结算点」到「本次 tick」的**整段时长**被直接丢弃，孩子即使立刻拔草也不返还；② 更关键——因为 `tickAll` 是**先抛骰子、后推进成长**，**当场刚冒出来的干扰物，能反过来吃掉它出现之前那一整段**（孩子什么都没做错，打开 App 就发现昨天白长了）。该风险在天气系统 v6.1 核算时由产品经理报出，我在代码侧复核确认 | `lib/domain/services/plant_growth_service.dart`：<br>`:785` `_advanceGrowth(_rollWeedPest(p, now), sp, now, wfdDays)` —— **roll 在前、advance 在后**；<br>`:861-866` `if (p.hasPestOrWeed) return p.copyWith(stageStartedAt: now.isAfter(p.stageStartedAt) ? now : p.stageStartedAt)` —— 整段丢弃、**不倒补**。<br>后者是**有意设计**（C26 注释原文：「否则攒着暂停时长、清完一次补回来 → 净损失为零，惩罚彻底归零，孩子不除草照样一点不亏」），但前者让惩罚**回溯生效**，两个合起来就超出了设计意图。<br>**量化**（零养护基准周期 31.5 天，单日命中率 `1 − 0.6×0.7 = 58%`）：每小时 tick 损 **2.4%** / 每 4 小时 **9.7%** / **每天只开一次 58% → 周期被拖到 ~75 天**。损失量随 tick 密度变化，不是常数 | 🔴 **玄参 2026-11-02 拍板：先记录，等天气系统开发完成后单独修复。本批不动代码。**<br>修复方向（待定，需先拍板惩罚口径）：<br>① **把 roll 挪到 advance 之后**（或让 advance 用「本次 tick 之前」的干扰物状态）→ 「刚冒出来的虫」不再追罚过去，这是纯顺序修正、不改变惩罚强度；<br>② 若还要保留「倒了霉就得认」，则按**干扰物实际存在时长**计损 —— `weed_at` / `pest_at` **已有字段**（存的就是当日零点），可拿它跟 `cursor` 求交，代价是一次减一行的边界判断；<br>③ 完全不动（接受现在的口径）。<br>⚠️ 三个方向对周期影响差别很大（① 近乎零经济变化、② 介于两者之间、③ 现状），**必须先跟玄参确认要哪种**再动代码，且要和天气系统的 `g` 乘数一起重算周期，否则两个惩罚叠加会把周期算漏 | ✅ 已修复（2026-11-04，玄参拍板选项① 顺序修正：只暂停今天、不回溯出现前；全量 3510 绿 / analyze 0e0w75i；已提交·未上真机）。🔴 **2026-11-06 玄参裁定继续搁置、等真机**（需「多天不打开」场景，模拟器造不出；原话「先搁置，不影响现在体验」） |
| **F173** | 孩子端·花园·养护卡复开花增幅（**比例 / 性价比**） | 玄参 2026-11-02 实机反馈：精品花开后进入循环培养，浇水显示 **+0.5%**（花 5☀）、施肥 **+0.8%**（花 10☀）——原话「这个进度不太成比例啊」 | 数值本身是 Batch 1 拍板值（普通 0.008 / 0.012，精品 ÷1.5 → 0.5% / 0.8%），**但两个常量的相对关系反了**：施肥贵一倍，收益只多 50% → 性价比 0.120%/☀ 反而**比浇水的 0.160%/☀ 低 25%**，「贵一点应该更值」的直觉被打破，孩子会学到「施肥不划算」 | 玄参拍板**保持每天总进度不变、只掰正比例**：`kRebloomWaterProgressGain` 0.008 → **0.007**、`kRebloomFertilizeProgressGain` 0.012 → **0.015**。日合计 `3×0.007 + 0.015 = 0.036 = 3×0.008 + 0.012` → 🔴 **复开花周期严格不变**（普通 14 / 满养护 7 天，精品自动 ÷1.5），只有单次显示值变（精品 0.5% / 1.0%）；性价比 0.140 vs 0.150%/☀（施肥仍略优 7%）。新增**守恒守卫**断言 `kPlantWaterMaxPerDay × 水增量 + 肥增量 == 0.036`（改任一常量即红），防将来只改一半把周期带偏 | ✅ 已修复（全量 **3375 全绿**、analyze **77 info / 0 error / 0 warning**）。变异：施肥增量改回 0.012 → 常量钉死 + `careProgressGain` 两例立刻红；`plant_growth_v2_test` 的 `closeTo(0.012)` 同步改 0.015（reason 文本同步更新为 59% → 60.5%） |

| **F175** | 孩子端·专注模式**屏幕方向**（iPad 真机，荣耀未复现） | iPad 上进入专注模式后**跟随设备方向**：竖放就竖屏显示、横放才横屏，与「专注模式强制横屏」的设计不符（玄参 2026-11-02 iPad Air 11 M4 真机反馈） | ① `ios/Runner/Info.plist` 的 `UISupportedInterfaceOrientations~ipad` 声明了 **4 个方向**（含 Portrait / PortraitUpsideDown），系统因此允许任意方向；② 运行时未在进入专注页时调用 `SystemChrome.setPreferredOrientations([landscapeLeft, landscapeRight])`。🔴 **关键约束**：**iPad 上 `setPreferredOrientations` 在分屏/非全屏状态下会被系统忽略**，要真锁横屏必须同时把 `UIRequiresFullScreen` 设为 `true` —— 代价是**放弃 iPad 的 Split View / Slide Over 多任务**，属产品取舍，动手前需玄参拍板 | ✅ 已修复（2026-11-04，Info.plist 加 UIRequiresFullScreen；运行时横屏锁本已存在；全量 3510 绿；已提交·未上真机）。⏳ **2026-11-06 待真机**：模拟器转屏不能代表真机，玄参回家用 iPad 真机测（含「放弃分屏可接受」确认） |
| **F176** | 孩子端·花园卡片**配色**（iPad vs 安卓不一致） | 花园页「养护卡」及其他卡片的**颜色与安卓手机对不上**（玄参 2026-11-02 iPad 真机反馈）。荣耀平板/小米 14 Pro 上未发现 | 未定位，候选方向：① 安卓 12+ **动态取色（Material You / dynamicColor）**在安卓侧生效，iOS 侧退回 seed 色；② iPad 触发了与手机不同的尺寸分支（`shortestSide ≥ 600` → uiScaleOf 1.3/1.6），分支内若有硬编码色值就会偏；③ iOS **Display P3 vs sRGB** 色彩空间差异 + iPad 广色域屏，肉眼偏差；④ 设备「原彩显示 / 夜览 / 降低白点值」干扰。排查步骤：同屏截图对比 → 查 `ThemeData` 是否用 `colorSchemeSeed` / `dynamicSchemeVariant` → 查平板分支有无独立色值 | 🔵 待排查（玄参 2026-11-04 裁决**暂时搁置**）。<br>**本轮预检（主理人 2026-11-04）已排除三条候选、收窄到显示层**：① 全仓**未接 `dynamic_color` 包**，`lib/shared/theme.dart` 两端同为 `colorSchemeSeed: sunlightYellow` 固定种子 → **安卓动态取色不成立**；② `Platform.isIOS/isAndroid/defaultTargetPlatform` 全仓仅 4 处功能判断（免打扰 / 邮件平台标签 / 外链），**无一处按平台改色值**；③ `plant_care_sheet.dart` 卡片色全是写死常量（底 `0xFFFBF4E4` / 描边 `0xFFFFE3B0` / 阴影 `0xFF8A5A00`），**平板分支无独立色值**。⇒ 代码层面两端**应当同色**，剩余差异只可能来自显示层：iPad 广色域（P3）+ **原彩显示**让白色偏暖、饱和色更艳，叠加 iOS 苹方 / 安卓思源黑体的字重差，肉眼极易读成「颜色不一样」。**下一步（需玄参配合）**：关掉 iPad「设置 → 显示与亮度 → 原彩显示」后与安卓同屏比对；差异消失即结案为显示层，**不改代码**。🔴 **2026-11-06 玄参新假设（继续搁置）**：其 iPad Air 8 屏幕贴了**防蓝光钢化膜**，疑膜致色偏；同包（2106）在 **iOS 模拟器上色彩一致**这一点支持「显示层/贴膜」方向。玄参后续自行观察，不改代码 |
| **F177** | 孩子端·成长页任务卡**误触保护**（iOS + 安卓都要加） | 在成长卡片上点「20 分钟」会**直接进入专注**，没有二次确认，容易误碰（玄参 2026-11-02 提出，双端一致要求） | 成长页任务卡点击直达专注；而花园页「一键操作」是有确认卡的。修法：复用 `showChildConfirmCard`（C105 口径），**禁止内联 AlertDialog**；宽度 340 × `uiScaleOf`；卡内 `Row` 里 `Text` 必须包 `Expanded`；须补「组件层从真实入口走进去」的接线测试，并断言确认卡与取消路径都不断流 | ✅ 已修复（2026-11-04，复用 showChildConfirmCard 二次确认 + 接线测试；全量 3510 绿；已提交·未上真机）。✅ **2026-11-06 模拟器回归通过**（英文界面，确认/取消两路正常） |
| **F178** | 家长端·成长任务 / 奖励**编辑卡片视觉** | 家长端的任务编辑卡、奖励编辑卡**观感太素**，需要美化（玄参 2026-11-02 提出） | 纯视觉项，非缺陷。动手前需要先定方向（列表卡统一成什么样式、是否加图标区/分区标题/描边与阴影），改完必须回头过 F161 / F164 的**英文挤压与溢出**守卫（这两个文件历史上英文态出过 `RIGHT OVERFLOWED`）。玄参 2026-11-04 选定方向 = **分区卡片化**（任务卡：基本信息 / 专注与奖励 / 重复；奖励卡：基本信息 / 兑换规则） | ✅ 已修复（2026-11-04，分区卡片化落地；全量 **3525 绿** / analyze **0e0w75i**；已提交 `49c6500`）。✅ **2026-11-06 模拟器回归通过**（iPad Pro 13″ M5 + 英文界面）。<br>新增共享组件 `lib/presentation/parent/widgets/editor_section_card.dart`：圆角 16 / 1px 冷调描边（亮 `0xFFDCE7EC`、深 `outlineVariant`）/ 亮白底·深 `surfaceContainerHigh` / 6% `parentSeed` 柔阴影 / `Icon(17, primary) + 标题(labelLarge w600 primary)`；卡内垫一层 `MaterialType.transparency`（`SwitchListTile` 的 ink 要落在卡底色之上的最近 Material，否则 debug 期抛「ink 可能不可见」断言）。两处 `SingleChildScrollView` 的 Column 外包 `ConstrainedBox(maxWidth: 380 × uiScaleOf)` —— 手机可用宽（≈312 / 288）恒小于 380 故**逐像素零变化**，iPad 13″(1.6) 收到 608，治掉「弹窗铺成一条横带」。卡内横向内距取 **10**（非 14：14 时 320+EN+1.3 档任务卡分类下拉溢出 6.0px、分钟滑块溢出 1.8px，F164 硬门直接红）<br>🔴 **本轮抓到并修掉一条自己引入的回归（归档防复发）**：平板收窄上线后，EN + 1.3 字号下 **768 / 1032 档从「零溢出」变成 `RIGHT OVERFLOWED BY 164 PIXELS`**。改前实测 320: 434/129/99、390: 59/29、430: 19、768/1032: 无；改后 320: 456/151/121、390: 81/51、430: 41/11、768/1032: 164。根因 = `DropdownButtonFormField` 默认 `isExpanded: false` → **按钮宽取「最宽菜单项」的内在宽、不随可用宽收缩**，可用宽一收窄就撑爆；手机档每卡多吃 22px 恰为「左右内距 10+10 + 两条 1px 描边」，与常量严丝合缝。**修法**：家长端 6 个下拉（科目/分类/重复 + 奖励类型/内容分类/冷却）全部补 `isExpanded: true`（修根因，**不是**回头去调宽度常量或再压内距），带 22pt 图标的两个菜单项构造器改 `Row + Expanded(Text(maxLines:1, ellipsis))` 并移除抢内在宽的 `mainAxisSize: MainAxisSize.min`。修后 5 宽 × 2 弹窗 **10 格全 `null`**，连**改前就存在的 ≤430 档溢出也一并治好**（同一个内在宽根因）。**教训：收窄容器之前必须先量「子元素能不能收缩」** |
| **F179** | 家长端·成长任务 / 奖励**编辑卡片文案**（英文模式） | 英文模式下，编辑卡片里**任务名称仍显示中文**（玄参 2026-11-02 iPad 真机截图反馈） | 与 **F154 / F155-A 同源**：预制任务/奖励的显示名要靠 `seed_l10n.dart` 的 `taskDisplayName` / `rewardDisplayName` 换算，**凡是直接读 DB 里的中文原名就会漏**。F155-A 修过花园页 `speciesNameOr` 一处，编辑卡是**同一类漏点的另一处**。排查：grep 编辑卡取 `name` 的位置，确认全部走 `taskDisplayName(...)` / `rewardDisplayName(...)`；补一条「英文态下卡片标题不含 CJK」的断言 | ✅ 已修复（2026-11-04，编辑卡走 taskDisplayName/rewardDisplayName；全量 3510 绿；已提交·未上真机）。✅ **2026-11-06 模拟器回归通过**（英文界面，名称显示英文） |
| **F180** | 双端·**首次启动授权差异**（疑问，非缺陷） | 荣耀平板首次使用会弹授权（方向 / 免打扰之类），**iPad 上完全没有任何授权提示**，玄参问「是它不需要吗？」（2026-11-02） | **属正常现象，不是漏做**：① **屏幕方向**在 iOS 不是权限项，方向由 `Info.plist` 声明 + 运行时 API 控制，本来就不弹框；安卓侧 `setRequestedOrientation` 同样不需要权限，荣耀弹的更可能是其他项。② **免打扰**：安卓需声明 `ACCESS_NOTIFICATION_POLICY`（已在本仓 `AndroidManifest.xml:2`）并引导用户去系统设置授予「勿扰访问权限」；**iOS 没有任何公开 API 能让第三方 App 开关「专注模式 / 勿扰」**，所以 iOS 侧既无权限也无功能。③ 结论：**iOS 无需补，不可补**；但若审核回复稿里提到「免打扰」，需注明该能力仅安卓提供 | ✅ 已澄清（无需修复） |

| **F181** | 孩子端·专注中的**护眼模式**（iPad 真机，横竖屏切换后） | 专注 15 分钟后自动进入护眼模式，此时**横竖屏来回切了两次**，随后：① 向日葵序列帧**卡在「上下左右看」那一段反复循环**，始终播不到后面的「远眺」段；② **配音是正常的**（一直播完整的 63s 音频）；③ 专注时间到后**没有自动进入结算页**，要手动退出（玄参 2026-11-02 iPad Air 11 M4 真机反馈，荣耀未复现） | 🔴 **根因链（已看代码，与 F175 同源）**：① iPad 上 `SystemChrome.setPreferredOrientations` 在非全屏时被系统忽略（见 **F175**），所以 `eye_care_page` `initState` 里 `OrientationBridge.lockLandscape()` **在 iPad 上等于没锁**，页面跟着设备转；② `eye_care_page.dart:387` 按 `c.maxWidth >= c.maxHeight` 分横/竖两套布局 —— **横屏是 `Row([player, Expanded(Column(...))])`，竖屏是 `Column([...player...])`**（`:480` 起），两种结构里 `player` 的父级类型与层级都不同；③ 于是每次转屏，Flutter 元素复用失败 → **`FrameSequencePlayer`（`:426`，且没有 `key`）被销毁重建 → 动画从第 0 帧重播**，旧 controller 的 `onComplete` 永不触发；④ 结果就是「转一次从头播一次，永远停在前面那几秒的动作循环里」，而**音频是 initState 一次性 `playSfx` 起的、不随转屏重启**，所以听起来完全正常。**「不自动结算」属同一根因的下游**（`_onSlotComplete` 走不到，`_flowPlayedOut` 不置位），但 `_tick()` 的兜底保险丝（`durationMs + 10s`）理论上仍应在 74s 放行 —— 玄参将再测确认是否真被卡死 | ✅ 已修复（2026-11-04，GlobalKey 稳定挂载跨横竖分支 + UIRequiresFullScreen；全量 3510 绿；已提交·未上真机）。⏳ **2026-11-06 待真机**（同 F175，玄参回家用 iPad 真机测横竖切屏）。原计划：① 给 `FrameSequencePlayer` 加**稳定 `ValueKey`**，横竖屏两分支**用同一个 key**，避免 State 重建；② 更彻底的做法是把 `player` 提到 `LayoutBuilder` 分支**之外**（先建变量、两套布局只负责摆放），让元素树位置稳定；③ 根治方向锁仍要回到 F175 的 `UIRequiresFullScreen` 取舍 |

| **F182** | 孩子端·花园卡片「**已死亡**植物仍显示『还需约 N 天长成』」 | 植物已枯死（`PlantStatus.dead`）时，卡片底部仍显示「还需约 N 天长成」这类成长预期文案 —— 孩子会以为它还活着、浇水能救（A5 期盘点发现，玄参尚未实机看到） | `lib/presentation/child/widgets/plant_card.dart:143-163` 的 `_nextStageHint` **只判 `bloomed` 一个分支**（`:144` 命中即返回「已盛开」），`dead` 一路落到 `:148-162` 按 `remaining / perDay` 正常算天数；`isDead` 的守卫只加在**动作区**（`:469`），没管文案区。⇒ 死亡态与成长态共用同一段天数计算，没有出口 | 让 `_nextStageHint` 返回 `String?`：`dead` 直接返回 `null`（不显示天数），并核对 `:432` 调用点与 `:469` 的 `isDead` 分支**不会同时命中、显示两句**。随 **A5-a** 一并修。**落地（2026-11-05，A5-a）**：`_nextStageHint` 已改 `String?`，首行即 `if (plant.status == PlantStatus.dead) return null;`；渲染处不再是「空串」，而是 `if (nextHint != null)` —— **整行 Widget 连同上方 6px 间距都不存在**。🔴 另按主理人追加裁定**把整块成长分区一起折叠**（`if (!isDead) ...`，含进度条 / 百分比 / 天数文案 / 花期剩余）：进度条是「还会继续长」的暗示，与「已死亡」直接矛盾；死亡卡只剩「成株 · 已死亡」徽章 + 清除按钮 | ✅ 已修复（A5-a，代码 + 测试双落地）。守卫 = `test/m3/weather_a5_eta_test.dart` 的 **④**：断言文案里**没有**「还需约 / 天长成 / 本阶段成长 / 即将进入下一阶段」任一字样、`LinearProgressIndicator` **一个都不存在**，同时正向断言徽章「成株 · 已死亡」与清除按钮仍在（防「顺手把整张卡删了」）。变异实测：单删 `dead` 分支 → 0 红（被折叠挡住，双保险）；**连折叠一起拆 → ④ 立刻红** |

## 2026-11-04 本轮修复批次 · 已提交（⚠️ 未上真机，待回归验证）

> 自动化测试（全量 3510 绿 / analyze 0e/0w/75i）已过，但**均未上真机、未人工验收**。以下 5 项按纪律登记为「待回归」，回归前不得视为已验证。

| 项 | 自动化已覆盖 | 真机回归要点 |
|---|---|---|
| **F174** 惩罚回溯（选项① 顺序修正） | 单测：离开 5 天+当天冒虫 → 前段照常结算、只暂停今天；无虫对照更少 | 真机：多天（≥2 天）不打开后当天冒虫，确认离开那几天进度**未被回溯吞掉**；周期不被异常拖长 |
| **F177** 成长卡二次确认 | 组件：点卡 → 确认卡 → 确认进专注 / 取消断流 | iOS + 安卓真机各点一次，确认「确认/取消」两路都正常、无误触 |
| **F179** 编辑卡英文 | 组件：英文态标题无 CJK | 英文模式真机打开任务/奖励编辑卡，确认名称显示英文、保存后不改原值 |
| **F175** iPad 锁横屏 | （Info.plist 静态） | iPad 真机进专注/护眼，确认锁定横屏；确认**放弃分屏 / Slide Over** 可接受 |
| **F181** 护眼转屏 | widget：转屏后 player Element 不重建（**测试环境对图片做了 drain，非真实渲染**） | iPad 真机：护眼期间横竖切 ≥2 次，确认序列帧不卡循环、到点**自动进结算** |

⚠️ 测试质量备注（回归时重点看）：
- `plant_care_sheet_iphone_test` 存在 flaky（全量下偶发找不到「向日葵」，疑似时序/加载竞态）。
- F181 widget 测试对测试环境图片加载做了 `takeException` 吞掉（生产侧 `Image` 有 errorBuilder 兜底，但**未在真机验证真实帧解码**）。
- F174 的 `garden_weed_pest_test` ③ 组按「选项① 新语义」重写，非旧断言；`weather_growth_integration` V10 同步改为 F174 新断言。
- 本轮改动**未改** `schemaVersion`（31）与 `version`（1.0.0+2106）。

## 2026-11-04 历史条目状态复核（6 条 · 主理人实测，非追认）

> 起因：玄参问「之前记录的 bug 是不是都修复一遍了」。全表扫出 6 条**状态标记已过期**的历史条目（10-07 / 10-16 批次），逐条按**代码与资源实体**复核后更新。复核原则：只有能贴出文件路径或行号证据的才改成 ✅，拿不到证据的一律维持挂起。

| 条目 | 复核前 | 复核依据（可复查） | 复核后 |
|---|---|---|---|
| **F58** 奖励图标显示成矢量 | ⬜ 待确认图标位 | `assets/rewards/` 四张图（sunlight / fragment / seed_common / seed_premium）均在；`bloom_reward_icons.dart:482` 走 `Image.asset` 优先、缺失才回退；礼包 `Icons.card_giftcard`（`:246`）为设计内恒定矢量 | ✅ 结案 |
| **F59** 非向日葵物种缺状态图 | ⬜ 待拍板出图范围 | `assets/plants/` 8 个物种目录**每个 7 张**（sprout / sprout_dead / sprout_wilting / adult / adult_bloomed / adult_dead / adult_wilting）+ `shared/` 3 张通用种子图 | ✅ 结案 |
| **F119** 盛开演出播两次 | 🚧 代码已改**未提交** | `garden_page.dart:109` `_kGrowthFxOverlayKey` 在册（两处浮层 Key 双保险）；「未提交」字样过期 | ✅ 已修并已提交｜✅ 真机验证通过（玄参 2026-11-06 确认此前版本 OK） |
| **F120** 养护动作没音效 | 🚧 代码已改**未提交** | `garden_page.dart:1963/1965` 已接 `AudioService.playSfx(AudioCue.careWater / careFertilize)` | ✅ 已修并已提交｜✅ 真机验证通过（玄参 2026-11-06 确认此前版本 OK） |
| **F82（补）** 首次进花园背景音不响 | ⚠️ 待真机复测 | 代码侧已修（`garden_ambient_settings_late_test.dart` 3 条覆盖） | ✅ 真机验证通过（玄参 2026-11-06 确认此前版本 OK，见文末 11-06 回归节） |
| **F83** 音效打断背景音 | ⚠️ 待真机复测 | 代码侧已修（ducking `kSfxDuckAmbientVolume=0.35` + `kSfxDuckMaxMs=5000` 兜底） | ✅ 真机验证通过（玄参 2026-11-06 确认此前版本 OK，见文末 11-06 回归节） |

⚠️ 复核备注：
- **F176（iPad vs 安卓配色）是当前唯一「 🔵 待排查」条目**，玄参 2026-11-04 裁决**暂时搁置**（预检已排除动态取色/平台色值分支，疑显示层 P3 + 原彩）。
- ~~玄参 **2026-11-04 起出差**，无法真机验收；F82（补）/ F83 / F119 / F120 四项的「真机复测」一律**顺延**~~ → **已于 2026-11-06 结案**：玄参确认四项在此前版本真机验证 OK（见文末「2026-11-06 iOS 模拟器回归」节）。
- 本轮复核**只改状态与依据，未改任何代码**。

## 2026-11-04 F178 批次 · 已提交 `49c6500`（⚠️ 未上真机，待回归验证）

> 全量 **3525 绿** / analyze **0e / 0w / 75i**（皆为存量基线）已过，但**未上真机、未人工验收**；玄参 2026-11-04 批准提交并推送（`7ecc4ca..49c6500`）。

| 项 | 自动化已覆盖 | 真机回归要点 |
|---|---|---|
| **F178** 家长端编辑卡分区卡片化 | **11 例**：任务卡 3 分区 + 标题逐字 / 奖励卡 2 分区 + 标题（走真实入口点「新增奖励」）/ 名称框祖先链确含 `EditorSectionCard` / **两弹窗 × 320·390·768 + EN + 1.3 溢出矩阵（6 格独立用例）** / 平板收窄实测（`getSize` 取真实宽，倍率走真实 `context`，未写死）/ 反向非恒绿 | ① iPad 13″ 打开两个编辑弹窗，确认不再铺成一条横带、卡片描边与阴影观感可接受；② **英文 + 大字号**下确认下拉选中态省略号收尾的位置可接受（`isExpanded: true` 后的预期形态，属口径变化）；③ 深色主题下卡片底/描边/阴影对比度；④ 拨「联动」开关、改分钟数、保存后数值与原逻辑完全一致（纯视觉改动不得改变行为） |
| **F181 附**：下拉「内在宽」溢出（**改前既有**，同根因一并修） | 溢出矩阵 10 格全 `null`（改前 320 档实测 434/129/99、390 档 59/29、430 档 19） | 英文 + 大字号真机，确认奖励卡三个下拉选中项不再溢出、菜单展开项渲染正常 |

⚠️ 备注：
- 「卡内横向内距 14 → **10**」是 F164 硬门倒逼的**实测**结论（14 时 320 + EN + 1.3 档分类下拉溢出 6.0px、分钟滑块溢出 1.8px），非随意缩水。
- 变异自检三条均真跑：去奖励卡内容分类 `isExpanded` → 矩阵奖励 3 格红；去任务卡分类 `isExpanded` → 矩阵任务 3 格红；`maxWidth` 取消上限 → **仅平板收窄用例红**（证明该用例精确守一件事）。
- 未改 `schemaVersion`（31）/ `version`（1.0.0+2106）。

## 2026-11-04 天气系统 A4 期 · 已实现（⚠️ 未上真机，待回归验证）

> **不是 bug，是功能开发**，记在这里是因为它改动了「浇水/施肥能不能点」这类孩子直接感知的行为。设计见 `docs/天气系统_A4_增量设计.md`（含主理人 §12.1-Q1~Q4 裁定）。

| 件 | 落地内容 | 自动化证据 |
|---|---|---|
| ① 暴雨「雨水代劳」+1pp | `plant_growth_service.dart:1276-1294`，**放在 `!dayEnd.isAfter(now)` 按日守卫内**（紧跟惩罚项）。🔴 原 TODO 字面写法在守卫外，同一天多 tick 会重复累加 ⇒ 暴雨日被浇成 +2pp/+3pp 且不报错 | V1（按算式出期望值 ±1e-9）、**V2（日内 tick 4 次 ≡ 一口气跨日，逐位相等）**；变异 M-A4-2（挪到守卫外）必红 |
| ② 浇水额度 `min(3, day.waterQuota)` | 小雨 1 / 暴雨 0 / 其余 3；`PlantCareQuota` 增 `waterQuota` 字段、`waterRemaining` 按有效上限 clamp；`card_quota_left` 改传有效上限（不再恒传 3） | V3/V4；变异 M-A4-3（不 `min`）、M-A4-4（判据顺序把「额度」排在「暴雨」前）必红 |
| ③ 浇水/施肥禁用态 | 纯判据 `resolveWaterGate` / `resolveFertilizeGate` / `isPlantCareActionable`；卡片灰态 + **常驻原因**（不弹卡、零扣费）；一键 plan 空且暴雨 → 雨天专属文案 | V6（`onPressed == null` + 点了零回调零弹卡）；变异 M-A4-6 必红 |
| ④ 枚举与 i18n | `PlantOperationError` **17 → 19**（`waterRainstorm` / `waterLightRain`）；新增 **5 个 ARB 键** zh/en + generated | `error_l10n_test` 33→37 全绿；变异 M-A4-7 必红 |

**总数核对（本批专门核过，防止「多出来的用例」藏事）**：改前 **3532** → 改后 **3568**，差 **+36** 已逐项对平 = 新文件 `weather_a4_quota_test.dart` **+27** ＋ `error_l10n_test` **+4**（17→19 的逐码循环 +2、显式 +2）＋ `arb_placeholder_guard_test` **自动 +5**（该文件**按 ARB 键逐个生成用例**，1170 → 1175，正好等于本批新增 5 个键）。**无删测、无重复，差额可解释。**

**两条已裁定事项**：
- `精品首花·零养护·B` 描述包络 **65~77 → 64~77**（730 里 2 个起点探到 64）。裁定 = **只补记描述、不改代码不改常量**：该行**无断言载体**，G1d 护栏断的是连续均值 `[52,68]`（未变）。已在《最终方案》§5.4.1 该行补记 A4 实测。
- `plant_care_sheet_iphone_test` **既有 flaky**（A4 前就红；**2026-11-04 已修复**）：A4 连跑 8 次 **4 过 4 红**；`git show HEAD:` 覆盖回 A3 全量 lib 后连跑 8 次**同样 4 过 4 红** ⇒ **非 A4 引入**，不另开 bug 号。
  🔴 **真根因（诊断实测，推翻了此前登记的错误线索）**：`_host()` 没覆盖 `plantGrowthServiceProvider` ⇒ `PlantGrowthService._rollWeedPest` 每株每 tick 用真 `Random()` roll 两把（`kGardenWeedRate` 0.40 / `kGardenPestRate` 0.30，**互不排斥**）⇒ 单日至少中一项 = `1 − 0.6×0.7 = **58%**`。中招时花盆上多出「杂草/害虫」清除浮标，而该浮标**故意**设成 opaque 吃掉点击（`garden_pot.dart:531`：「让本浮标吃掉这次点击，不穿透到外层整格 onTap」）且压在花盆命中中心 ⇒ `tester.tap(find.byType(GardenPot))` 点到的是**浮标**，弹出「这盆没有害虫哦」（`shared_plant_err_no_pest`），**养护卡压根没打开** ⇒ `find.text('向日葵')` 找到 0 个。58% 与「连跑 8 次 5 红 3 绿」严丝合缝；红的那一轮屏幕文案里**没有任何 Dialog 内容**。
  ⚠️ **此前登记的「tick 后有时是开花态 → 点花盆走收花流程」是错的**（本条 2026-11-04 订正）：① `_plantedSunflower()` 每次读库都**重新构造**、`savePlant` 是 no-op ⇒ 卡片永远看到 `seed` + `growthProgress 0.1`（红绿两态都一样）；② `GardenPot.onTap` 无条件走 `_openCareSheet`，**不存在「收花流程」这个分支**。⇒ 教训：别信文档里没核过的因果链，连自己写的也算。
  ✅ **修法**（只改测试文件）：`_host()` 增 `plantGrowthServiceProvider.overrideWithValue(_serviceForTest())`（**只覆盖仓储没用** —— `weedRandom` 长在 provider 内部的 `Random()` 上，该 provider 没暴露注入位）+ `weedRandom: NoHitRandom()`；另把夹具写死的 `DateTime(2026,9,24,8)` 改成相对当前（「5 分钟前」）—— 非本次病因，但固定过去日期随日期推进迟早把「点花盆→弹卡」这条**前置**整体拖坏。修后**连跑 16/16 绿**；变异（养护卡 Row 里 `SizedBox(width:10)` → `320`）在 `:215` 的 `takeException` 变红且**越过了 `:175`**（证明面板确实稳定打开），说明用例仍有鉴别力、没被改成恒绿。

⚠️ 待真机回归要点（玄参出差中，顺延）：
- 暴雨日：浇水按钮**灰 + 常驻原因**（不是点了没反应），且**一键浇水**给的是雨天专属文案、与卡片文案不重复；
- 小雨日：只能浇 1 次，第 2 次给「小雨只有一次」而不是「今天浇够了」；
- 连续两天不浇水跨暴雨日：确认不会出现「浇一次涨两次进度」的异常加速。
- **A5-a · 卡片「还要约 N 天长成」**（`ab6f05b`）：晴天与暴雨日各看一株，**暴雨那天的数字应比晴天大**——改前两种天气报同一个数（不看 `g`/`w`/`f`、不看额度截断、漏雨水代劳）。另找一株**复开花**的（花谢后又开始长的），天数应明显变大：改前按首花速率错报 **4 天**，真值 **7~12 天**。
- **A5-a · 死亡态**（F182）：枯死那盆**不再显示「还需约 N 天长成」、进度条整块消失**，只剩「成株 · 已死亡」徽章 + 清除按钮。改前死花还在承诺成长。
- **A6 无需真机**：纯测试补强（+58 例），`lib/` 零改动。

## 2026-11-06 iOS 模拟器回归（包 `1.0.0+2106` debug · iPhone 17 + iPad Pro 13″ M5 · 英文界面）

> 玄参逐条测试反馈（2026-11-06 晚）。模拟器池当日已按其要求瘦身为 **iPhone 17 + iPad Pro 13″ (M5)** 两台（另 8 台已删）。全部测试在**英文界面**下进行。

| 项 | 结果 | 依据 / 备注 |
|---|---|---|
| F82补 / F83 / F119 / F120 | ✅ **结案** | 玄参确认**此前版本已真机验证 OK**（按其原话归档，非本轮包复测） |
| F177 成长卡二次确认 | ✅ 通过 | 本轮模拟器（英文界面）确认/取消两路正常 |
| F179 编辑卡英文 | ✅ 通过 | 英文界面下名称显示英文 |
| F178 编辑卡分区卡片化 | ✅ 通过 | 含 iPad 13″ 观感 |
| F181附 下拉内在宽溢出 | ✅ 通过 | 英文界面下三个下拉无溢出 |
| F175 iPad 锁横屏 | ⏳ **待真机** | 模拟器转屏不能代表真机；玄参回家用 iPad 真机测 |
| F181 护眼转屏 | ⏳ **待真机** | 同 F175 |
| F174 惩罚回溯 | ⏳ **搁置等真机** | 玄参：不影响当前体验；需「多天不打开」场景，模拟器造不出 |
| F182 死亡态成长分区折叠 | ⏳ **未测** | 本轮未覆盖，留待下轮 |
| F176 iPad vs 安卓配色 | 🔵 **继续搁置** | 玄参新假设：iPad Air 8 **防蓝光钢化膜**致色偏；同包在 iOS 模拟器上色彩一致，支持显示层方向。后续自行观察 |

> 判读备注：玄参反馈第 6 条「F178 和 F181 测试通过」中的「F181」，按其第 4 条「F175 和 F181 等真机」的上下文判读为 **F181附（下拉溢出）**；F181 本体维持待真机。

**本轮环境插曲（记录防复发）**：iPhone 17 上 App 曾「点击无响应」。排查：进程存活（pid 未变）、无崩溃日志、`sample` 采样主线程停在 `__CFRunLoopServiceMachPort`（run loop 空转等事件）⇒ **App 未卡死，是模拟器事件投递故障**；`simctl terminate` + 重启 App 后恢复。**以后遇到「模拟器点了没反应」先采样再动手，别急着改代码。**

**另开一题（背景图 i18n，待玄参拍板）**：花园背景 `assets/garden/background.png`（1056×2336）左下木牌上烤死了「玩法」二字；玩法说明弹窗本体（`ghelp_*` 键）已双语齐全，唯一缺口就是图上这两个字。两个方案：**A 双图切换**（`background_en.png` + 按 locale 取，仓库已有 `eyecare640_en`/`eyecare_en.mp3` 先例；约 0.5 人日，代价包体 +3MB、每加一种语言出一张新图）；**B 无字底图 + 代码叠字**（木牌热区坐标映射在 `garden_background_layout.dart` 已存在，叠本地化 `Text` 即可；约 1 人日，一图永久，文案改动不再出图）。倾向 B，等玄参给图。

## 2026-11-06～11-08 天气系统 A6/A7 展示层批次（⚠️ 未上真机 · **已提交 `708263e`**）

> 本轮把天气系统的**展示层**整体重做（右上角状态灯 + 中部对话框 + 左侧盾牌 + 整屏动效层），并改了 **done 判据语义**。
> 全部条目状态写「已修复（未上真机）」；**修复提交 = **`708263e`**。
> 设计、常量表与「后人修改指引」见 `docs/天气系统_A7_展示层与动效_增量设计.md`。
> 规则 / 数值真源仍是 `docs/天气系统_最终方案.md` v6.5；**本轮数值 / 权重 / 额度 / 价格一个未动**。

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F183** | 孩子端·花园·天气道具（盾牌 / 对勾不出现） | 买完保护棚后，状态灯左侧**不出现盾牌**、角标也**不变绿对勾**（调试面板把日型切成干旱后买棚，必现） | `garden_page._buyShelterNow` 调 `buyShelter(...)` 时**没传 `shelterRefType`** ⇒ domain 按**真实今天**推该搭哪种棚；调试 override 下真实今天可能是温和日 ⇒ 返回 `notNeeded` ⇒ **不写账本、不置已购** ⇒ `_shelterBoughtToday` 永远 false ⇒ 盾牌 / 对勾都没有。按钮显示的是「干旱·遮阳棚」，落账却去问「今天要不要棚」，两处不同源 | 落账时**显式传** `w.day.kind.shelterRefType`（domain 既有能力，PRD §4.4-2「买错棚允许写」口径）；`dayKey` / `observedAt` 仍取真实 `now` ⇒ 账本日期口径不被 override 带歪。修复后「按钮显示 / 落账 refType / done 判定」三者同源（全部取当日快照 `day.kind`）。守卫：`test/m3/weather_debug_override_test.dart`「override=drought → 买棚 → badge 立即绿底对勾」 | 已修复（未上真机）· `708263e` |
| **F184** | 孩子端·花园·天气角标（红叹号长时间不变对勾） | 买了棚、也浇了水，右上角仍是**红底白「!」**，迟迟不切绿对勾；孩子以为「还没做完」 | 旧 done 判据 = **动作 + 道具都满足**（干旱要浇水 ≥1、暴雨要施肥 ≥1，见私有 `_actionsComplete`）。而买棚之后孩子往往不再有动作动机（进度已保），于是角标长期停在 todo。本质是**语义问题**，不是渲染问题 | 主理人 2026-11-07 拍板 **「买棚即 done」**：删除 `_actionsComplete`，`resolveWeatherBanner` 只判 `shelterBoughtToday`（`sessionDone` 仍作本会话加速层）。`anyWateredToday` / `anyFertilizedToday` **保留入参但不读**（拆参数会牵动页面 + 十余处测试，收益为零）；浇水 / 施肥的**额度与惩罚结算一律未动**，改由对话框「额外动作提醒」承接（干旱未浇水 / 暴雨未施肥给一行小字条，完成后自动消失）。守卫：`test/m3/weather_a3_banner_logic_test.dart` 判据组 + `garden_weather_dialog_test.dart` 提醒 4 组 | 已修复（未上真机）· `708263e` |
| **F185** | 孩子端·花园·极寒图标可读性（**两轮返工**） | 极寒日状态灯里的**雪花看不见**：第一轮是雪花被**红底吃掉**；改奶油底 + 红描边后仍看不清（第二轮玄参原话「雪花纯白后仍看不清」） | ① 第一轮 todo 态用红底 `0xFFE24B4A`，而极寒位图是**纯白雪花**（白压红、边缘消失）；② 第二轮改淡青底 `0xFFE1F5EE`，与纯白的对比度不足 ⇒ 六瓣枝杈糊成一块 | 警示语义从「底色」搬到「描边 + 角标」：todo 底色改**雾霾青蓝 `0xFF6FA3A0`**（白 vs 底对比度 ≈2.8，≥2.5 达标），保留 1.5pt 红描边 `0xFFE24B4A` 与红底白「!」角标；同一色值同步给对话框极寒图标托 `kGardenWeatherDialogArtTint[cold]`（同源不新造色）。守卫：`garden_weather_badge_test.dart` ②「雾霾青蓝底 + 红描边 + 角标」 | 已修复（未上真机）· `708263e` |
| **F186** | 孩子端·花园·保护道具视觉过小 | 已购盾牌**看着比右边天气框小一截**（玄参连说两次「还是小」） | 盾牌位图是 288² 画布 + 大量透明边距，`BoxFit.contain` 把留白一起缩进去 ⇒ 盒 56 时**视觉主体只有 27.6~47.8pt**；且四件道具的 bbox 占比差 **1.7 倍**（遮雨棚 49.3%×68.8% 最瘦、挡风板 85.4%×42.7% 最扁），同一盒尺寸下「瘦的显小、扁的显矮」 | ① 盒 56 → **72**；② 位图按内容 bbox（alpha>8 取 bbox / 288）**裁掉透明边距**、长边统一撑到 **64**（内容贴盒右缘 ⇒ 视觉间距仍是 7）；③ 盒 72 **不参与行高**（`SizedBox` 高钉 56 + `OverflowBox` 上下各溢 8pt 透明留白）——否则宿主 `Positioned(top:12)` 会把状态灯挤到 20，**买棚那一刻天气框往下跳 8pt**。四件 bbox 表 = `kGardenWeatherBadgeShelterArtContentBBox`，换素材必须重测。守卫：`garden_weather_badge_test.dart` ⑥ | 已修复（未上真机）· `708263e` |
| **F187** | 孩子端·花园·天气卡片信息不足 / 太素 | ① 对话框只有图标 + 名字 + 一句指引，玄参反馈**信息不足**：「每天浇水但进度不一样，孩子会迷茫」；② 卡片白底白图、观感**太素** | ① 当日 `g`/`w`/`f` 的方向只活在 `prd_params` 常量里，孩子无从得知「今天为什么长得不一样」；② 大图标直接坐在白卡上，无日型色呼应 | ① 新增 9 条 `garden_weather_growth_*`（正文之后、明日预告之前，12pt 次级 + `Icons.eco_rounded`，只写**方向**不写倍率，arb `@description` 逐个标常量名）；② 新增 2 条 `garden_weather_action_*`（干旱未浇水 / 暴雨未施肥）作 done 态额外提醒小字条；③ 图标改坐**日型主题淡色圆角托**（`kGardenWeatherDialogArtTint` 9 型，零渐变），卡圆角 20 / 白底 0.96 / padding 20 / 柔和投影；④ 正文改 13pt/行高 1.5、标题 16pt w700、todo 加 18×s 红「!」徽章。守卫：`garden_weather_dialog_test.dart` 7 例；`weather_a3_banner_ui_test.dart` / `f157_qa_i18n_probe_test.dart` 的旧基线随展示层重做同步修正 | 已修复（未上真机）· `708263e` |
| **F188** | 孩子端·花园·天气动效「循环跳变」（**两次复发，本轮最贵**） | 云影 / 叶片 / 雪花「从左边走到右边又**突然出现在左边**」「同一类东西都在**同一个位置**跳一下、卡顿一下」 | 🔴 **真因是时间接缝**：旧相位 `cycle = frac(phase + progress × speed)`，`speed` 是「每 12s 走几圈」的**小数**。controller 由 1 归 0 那一帧，相位从 `frac(phase + speed)` 直接跳回 `frac(phase)` ⇒ 瞬移 `frac(speed) × 行程`。实测（390×844 相邻两帧）：云影 36.0 / 17.0pt、叶片 283.7pt、风线 371.0pt、小雨 534.3pt、暴雨 593.9pt、雪花 487.3pt、热浪 747.9pt，而正常一帧只有 0.05~0.6pt ⇒ **数十~上千倍**。⚠️ **第一次误判为「回绕点落在屏内」（位置问题），只把行程拉到屏外、没修相位，于是复发**；第二次才定位到「与横飘还是下落无关」 | ① 主循环周期 12s → **12 分钟**（`kGardenWeatherFxLoopPeriod`，= `kGardenWeatherFxPeriod` × `kGardenWeatherFxLoopFactor` 60）；② 每颗粒子 `cycles = max(1, round(speed × 60))` —— **整数** ⇒ `cycle(1) ≡ cycle(0)` **逐位闭合**，速度观感偏差 ≤ 半圈 / 12 分钟；③ 光斑（正弦闭路）同样靠整数圈数消掉断裂。🔴 **验收纪律（写入文档）**：新增 `garden_weather_fx_continuity_test.dart` **连续性探针**（几何层 `GardenWeatherFxGeometry.sample()` 与绘制同源），1/2000 步进扫整圈 + 接缝帧断言「可见区单步位移 ≤ 理论 ×1.5」；**该探针必须先在旧实现上红**（证据：orb 接缝 16.10pt vs 上限 1.04pt）。只跑新实现看到全绿 = 没验 | 已修复（未上真机）· `708263e` |
| **F189** | 孩子端·花园·雨雪在屏高 64% 被裁 | 雨 / 雪「**飘着飘着突然没了**」；实测层底以上再也画不出来（与 F188 叠在一起就是「跳一下」） | 动效层挂载点写的是 `height: gardenPotAreaBottom(size)`（背景菜地上沿）⇒ 层高只有屏高约 64%。实测 `getRect(kGardenWeatherFxKey)` vs body：390×844 → **542.4 / 844（差 301.6，35.7%）**；360×780 → 500.9 / 780（35.8%）；430×932 → 598.7 / 932（35.8%）；768×1024 → 749.0 / 1024（26.9%）。层底以上的雪片被 `clipRect` 硬切 | 层高改**整屏**（`height: size.height`）；纵向行程以**可见区 rect** 为基准（`GardenWeatherFxGeometry`，可参数化），两端各留「自身尺寸 + `kGardenWeatherFxWrapMargin`(12)」的屏外余量；雨滴「落地」仍钉在背景菜地上沿（页面传 `groundY`）—— 水花不该被推到屏幕最底（会被底栏挡）。**横飘元素仍只在上方 66% 活动带**（刻意：满屏横飞观感吵）。守卫：`garden_weather_fx_test.dart` ⑥（挂载守卫，覆盖整屏）+ 连续性探针 ⑯（雪花纵向不再是层底裁切） | 已修复（未上真机）· `708263e` |
| **F190** | 孩子端·花园·小雨 / 暴雨 / 热浪可读性 | 「小雨看不出来」「暴雨像小雨」「热浪看不出在热」——三种日型的动效**分不出来** | ① 小雨 40 条太稀；② 暴雨 85 条只比小雨多一点、斜角与氛围层都缺；③ 干旱是抽象颗粒点，读不出「热气上升」。另：首版水花衰减用 `(1-k)²`，开窗只有 3.5% 相位宽，采样到的大多是尾巴 ⇒ 实测整帧几乎看不到水花 | ① 小雨 40 → **70**（远 40 长 18/粗 1.2 + 近 30 长 34/粗 2.6，斜角 6~8°，水花 16）；② 暴雨 85 → **140**（近层长 44~56 / 粗 3.2 / 速度 1.6~2.0，斜角 14~16°）+ 整屏**雨雾底层**（α ≤ 0.10）+ **暗角**（α ≤ 0.12）+ 水花 28；③ 干旱改 **10 条上飘正弦气流线**（振幅 6~14、波长 40~70、两端渐隐、波峰随 `cycle·4π` 滚动）+ 12 暖尘 + 2 暖光斑；④ 水花衰减改**线性 ×0.95**、尺寸随线宽放大（暴雨 spread≈16 / 小雨≈13），寿命约 0.8s。单帧 draw 上限因此定红线 **220**（暴雨 ≈170）。守卫：`garden_weather_fx_test.dart` ⑨⑩ + ①b（水花上限 16 / 28） | 已修复（未上真机）· `708263e` |

**本轮顺带修复（不单开 F 号，已并入上表条目）**

- **FAB 会员态不刷新**：`garden_page._entTier` 由 `ref.read` 改 **`ref.watch`** —— 花园 tab 在 `IndexedStack` 保活下 `build` 不重跑，`read` 只拿到挂载时的旧快照 ⇒ 家长端购买 / 调试开关后一键 FAB 门控不重算。回归 `test/m3/garden_fab_entitlement_reactive_test.dart`。
- **任务卡误触**（沿用 F177 口径）：非联动项「我做到了」补 `showChildConfirmCard` 二次确认（`task_checkin_confirm_title/_message/_ok`），取消不落账；`test/child/task_checkin_confirm_wiring_test.dart` 3 例。
- **木牌 i18n 收口**（对应文末 11-06「另开一题」的方案 B）：背景换**无字 JPEG**，牌面「玩法」改代码叠字（`garden_sign_label`，zh / en），倾斜 −7.6°、34pt / w700 / `0xFF6B3F10`。
- **玩法说明补天气介绍**：`garden_help_sheet.dart` 新增 `garden_help_weather_intro_title/_body`（晴阴快慢、小雨额度 1、暴雨雨水代劳、极端 4 种买道具即完成、右上角图标可查天气）。

**本轮基线与红线**：全量 **3820 全绿**；`flutter analyze` **0 error / 0 warning / 76 info**；`version 1.0.0+2106`、`schemaVersion 31` **未动**；A5-b 美术 13 枚仍缺（现用 Material Icons 占位，`errorBuilder` 兜底）。

## 2026-11-11 花园守卫 B13~B13.9 批次（⚠️ 未上真机 · **已提交 `2287b9a`**）

> 本节补齐**整条守卫线在缺陷台账里的空白**（此前 B1~B13.9 在本表 **0 命中**，见下方「B1~B12 缺失说明」）。
> 口径真源：`docs/花园守卫_守卫战玩法_增量设计_v1.md` **§10**（B13.6~B13.9 定稿）、
> `docs/花园守卫_守卫战玩法_增量PRD_v1.md` **§11**；素材实测数字见
> `docs/花园守卫_素材实体比记录_v1.md` **§6**。
> 状态一律写「**已修复 · `2287b9a`**」= 2026-11-11 提交（`git log` 可查），**未上真机**，真机回归见 `项目进度跟踪表 §4.1`。

### B1~B12 缺失说明（不虚构历史 F 号）

守卫主体（B1~B12，提交 `1ec0c07` / `6e6e056`）**从未在本表登记过缺陷条目**——这是台账缺口，不是「没出过缺陷」。
当时的缺陷与裁决散落在别处，查证请去：

| 批次 | 记录落点 |
|---|---|
| B2 / B3（教学浮层一辈子一次、强杀恢复、卡内战斗层） | 设计 §6.1 + 本表无条目；口径见 PRD §4、设计 §8.2 |
| B6 / B7 / B8（布局 v2 / v3 / v4 三轮真机复验的几何返工） | 设计 **§6.1.1 / §6.2.1 / §6.3.1**（各轮裁定原文） |
| B9 / B10 / B11 / B12（素材实体化 / 命名双影重启扣费 / 几何 v6 / 亮度站立立绘券旗标） | `docs/项目进度跟踪表.md` §3「最近一批（2026-11-09～11-11 · 守卫战 v2 · B9~B12）」表 |
| B5b（胜利奖励 1~3 → 3~5，根治「最坏净得 −2」） | `lib/core/constants/prd_params.dart` `kGuardWinSunMin` 注释（含拍板原文） |

🔴 **不补写**：本节不给 B1~B12 编造 F 号与现象细节——没有实测依据的历史条目比没有条目更危险。

### 本轮缺陷（F191~F198）

| ID | 模块 | 现象 | 根因 | 修复 | 状态 |
|---|---|---|---|---|---|
| **F191** | 孩子端·花园·守卫券卡（挡住花盆点击） | 花园页左上角（`left:12, top:12` 的根 Stack 浮层）那排「今日 buff 券卡」**看得到但点不动旁边/下面的花盆**：券卡占位覆盖到的格子，点下去弹不出养护卡（被吃掉的手势，看起来像「点空」）；券卡越高越明显（B13.5 三段卡宽 120 / B13.6 宽 88 / B13.7 竖排迷你卡都是高卡） | 券卡外层是 `Material`（自带命中盒）+ 卡片铺满插画，**纯展示组件却占着命中区** ⇒ 手势被它吃掉、不穿透到下层 `GardenPot`。**同一个坑踩两次**：B13.8 为做「点击翻面」把 `IgnorePointer` 删过一次，玄参随后又反馈点不到 | 整卡包 `IgnorePointer`（`guard_buff_chip.dart` build 根节点）；B13.9 横排卡**无任何点击行为** ⇒ 永久保留。当前守卫为**结构性**的：`guard_buff_inline_chip_test` ① 断言「整卡 `IgnorePointer` 必须在场」。⚠️ **没有「点穿」行为用例**（券卡与花盆不必然重叠，单测造不出真机那种遮挡）——真机按 §4.1 清单验 | 已修复 · `2287b9a` |
| **F192** | 孩子端·守卫结算卡（hard crash · 本轮最贵） | 战斗结束弹结算卡，**直接红屏**「BoxConstraints forces an infinite height」——连爆 **31 条**测试；真机表现为结算卡不出来 | 奖励卡区 `Row(crossAxisAlignment: CrossAxisAlignment.stretch)`，而它挂在 `shrinkWrap: true` 的 `ListView` 里 ⇒ Row 的 **cross 轴 = 纵向**，在无界纵向约束下 `stretch` 要求子项撑满「无限高」⇒ 断言崩溃 | 外套 **`IntrinsicHeight`** 把高度钉到子卡 intrinsic 高（两张奖励卡仍等高）；`guard_result_card.dart` 处已写死注释防再犯 | 已修复 · `2287b9a` |
| **F193** | 孩子端·玩法说明弹窗（**第二处同款坑**） | 点场景卡左侧房子打开「玩法说明」，**遮罩变暗、内容不渲染、整页无法交互**（软锁） | 三张怪物图鉴卡的 `Row(stretch)` 挂在 `SingleChildScrollView` 的**无界高度**里 —— 与 F192 逐字同款 | 同上：图鉴 `Row` 外套 `IntrinsicHeight`（`guard_intro_dialog.dart` ⑥）；回归 `guard_intro_dialog_test` | 已修复 · `2287b9a` |
| **F194** | 孩子端·场景卡·claimed 徽标（文字溢出） | 战斗胜利并领取后，右侧「成功守卫」旗标徽章的**文字被换行挤破**、溢出槽位 | 徽章由 `Positioned.fromRect` 摆在**紧约束**槽里（320 宽窄卡内容区仅约 30×40），文字按自然宽换行即溢出 | 整块徽章包 `Center + FittedBox(BoxFit.scaleDown)`：放不下时**等比缩**、任何语言 / 字号 / 卡宽都不溢出（美术素材到位后整块替换）。⚠️ 现状是「多份测试都会渲染 claimed 态（`guard_scene_card_test` / `layout_v3~v6` / `guard_today_flow_test`），溢出会以 RenderFlex 异常暴露」——**没有专属断言** | 已修复 · `2287b9a` |
| **F195** | 美术·券卡素材（`assets/guard/buff_voucher/`，4 张） | 券卡在 UI 里**四周一圈黑框**，内容还被压得很小 | 玄参交付的源图 **360×507** 四周烤死了约 **15~16px 纯黑边**，且黑边 **alpha = 255（不透明）** ⇒ `BoxFit` 缩进去照样显示黑框，**按 alpha 找 bbox 也筛不掉** | 两轮裁切（PIL）：① 去黑框 **360×507 → 328×475**（B13.6，该中间态未进 git）；② 再去上下空白带 **328×475 → 276×294**（B13.8，只剩中间插画带）。代码里券卡宽高比统一 `276/294`，`328/475` 引用全部清除。实测记录见 `花园守卫_素材实体比记录_v1.md` §6 | 已修复 · `2287b9a` |
| **F196** | 领域·掉落（双券档） | 完整版掉两张券时，**第二张与第一张同种**（结算卡上出现两张「今日浇水 −1」） | `GuardDropKind.rollBonus()` 抽第二张时**没排除首张**（只排了 `none`）⇒ 有约 1/5 概率抽回主券 | 加 `exclude` **必填**参数（漏传直接编译不过），候选集 `k != none && k != exclude`；`guard_math.deriveGuardRoll` 传入首张券。发现者 = **QA 逐日对拍**（`guard_drop.dart` 注释留痕「QA 逐日对拍抓过 rollBonus 抽出与主券同种的回归」）。⚠️ 现有覆盖：`guard_math_test` 第四组断言「第二张必为券档」+ **签名必填**兜底；**「第二张 ≠ 主券」没有独立断言** | 已修复 · `2287b9a` |
| **F197** | 音频·击中音效（iOS 静默失败） | iOS 上「打中怪」**完全没有声音**（Android 正常）—— 与 F77 收集音效同款症状 | `guard_hit.mp3` 交付版时长 **0.21s < 3s 红线** ⇒ iOS CoreAudio 报 **−11849**（`NotOptimized`）拒绝播放，播放端不报错、只是静默 | `ffmpeg -af apad=whole_dur=3.3` 补零尾到 **3.3s**（实测 `ffprobe` = 3.300000，听感不变）。红线不变：**sfx mp3 一律 ≥3s** | 已修复 · `2287b9a` |
| **F198** | 表现层·`GuardTodayView`（编译期自曝） | `flutter analyze` 报 `GuardTodayView.absent()` 未初始化 `isPremium`（新增 `final bool isPremium` 后漏了 const 初始列表） | 新增领域→视图的 `isPremium` 透传时，只改了 `fromResolve` / `fromClaim` 两个工厂，`absent()` 哨兵构造漏改 ⇒ 非空字段未初始化 = 编译错 | `absent()` 补 `isPremium = false`（免费档语义即「未解锁完整版」，与缺省值一致）；该错误**在提交前被 analyze 拦下，未进入任何构建** | 已修复 · `2287b9a` |

**本轮顺带（产品补需求，不单开 F 号）**

- **能量路径补二次确认卡**（B13.7 项 7，玄参原话「在有能量的情况下，点击开始战斗按钮，也需要弹出确认卡片，防止误操作」）：`child_today_page._onGuardCardTap` ① 改为**两条路径都先弹卡** —— 付费路径标题带花费，能量路径不提阳光、只问「要派出战士吗」；两路都由 `showChildConfirmCard` 承担（`guard_confirm_free_title` / `guard_confirm_pay_title` / `guard_confirm_pay_later`），取消一律不开战。**性质 = 产品补需求，非缺陷**，登记在此仅为留痕。
- **能量档位制 + 锁标 + 券卡横排 + 掉阳光 VFX**（B13.5~B13.9）：均为**玩法 / 表现改版**，不是缺陷，口径见设计 §10.2~§10.5、PRD §11.1~§11.3。

**本轮基线与红线**：全量 **4565 全绿**；`flutter analyze` **0 error / 0 warning / 76 info**；`version 1.0.0+2106`、`schemaVersion 31` **未动**；
守卫相关红线：**表现层零权益 provider 依赖**（`GuardResolveResult` / `GuardClaimOutcome` 单点透传 `isPremium`）、
**sim / 结算 / 账本零随机**（`math.Random()` 只许进 Fx 层）、**卡内零文本**、**券卡文案不含 `×` 字符**。
（以上数字来自本轮团队实测，本节未另跑全量；如需复核请重跑 §6 的测试命令。）

## 2026-11-13 守卫 Guard-B13.10~B13.20 批次 · 台账留痕（本批**无新增缺陷**）

- **性质**：Guard-B13.10（双券收紧 + 回放守卫）→ B13.12~B13.18（宝箱演出与结算，commit `6d85944`）→
  B13.19（券库 7 种 + bug 批 `7ecc4ca` / `49c6500` / `328118b`）→ **B13.20（统一券池制，券库 9 种）**。
  全部为**功能 / 口径批次**，玄参批量验收**未报新缺陷** ⇒ 本节不新开 F 号，仅留痕。
- **音频调优留痕（产品反馈，非缺陷）**：攻击音效音量 1.0 → 0.5 → 0.35 两轮下调，2026-11-13 真机验收通过
  （玄参原话「测试攻击音效，可以了，通过」）；宝箱落地音换「宝箱金币音效」（apad 3.2s）。
  登记见 `美术资源_序列帧与音频命名规范_v1.md` §4.6（×5）、裁定表 C117。
- **B13.20 口径变更（非缺陷，玄参拍板）**：免费券语义改「前 N 次免费、批量按盆计数」；券库 7 → 9 种
  （专注加餐 / 专注放大）；统一券池制（普通宝箱 5 种非免费等概率、高级宝箱 9 种等概率、免费券只出高级宝箱）；
  改概率表 = 历史重掷（玄参确认接受）。裁定表 **C118**；经济读数 E[D] 4.20 / 7.40。
- **回归项**：B13.20 改了掉落与券语义 ⇒ **历史上掉过的券不回溯**，真机回归点见
  `docs/待测清单_2106_真机回归.md` §2b（G20-1~G20-9）。

## F199 · 🔴 B13.20c 受击「方块闪烁」——闪的是兜底色块不是怪物本体（真机 · 已修复）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-13 晚，玄参真机验收 B13.20b 受击闪动时反馈（附截图）：「怪物闪烁做的不行啊，看到的是方块闪烁不是怪物闪烁」——截图中的绿色方块 = m2 兜底色 `_m2Green`（0xFF66BB6A） |
| **根因（两层叠加）** | ① 闪动层「有 hit 才包 Opacity」⇒ 闪动开始 / 结束各翻转一次树结构，`_GuardSequence` 的 State 被销毁重建，FutureBuilder waiting 帧（**无 initialData**）画出兜底色块——连续射击下每 0.5s「开始+结束」双重绿块闪；② 帧序列加载器自 B10/D1 起任何 State 重建（含 kill 时插入 `Transform.flip`）都会闪一帧兜底方块，被 20b 高频闪动放大暴露 |
| **修复** | 双保险：A. `guard_art._sequence()` FutureBuilder 加 `initialData: _guardFrameCache[dir]`（帧目录缓存全局，State 重建第一帧就画真帧）；B. 闪动层**恒挂树**（不闪时 opacity = 1.0，RenderOpacity 直通绘制），树结构永不翻转 |
| **测试** | `guard_hit_flash_and_trail_test` ① 改「恒挂树」口径（开火前层在且 = 1.0 / hit 后 < 0.9 / 180ms 后回稳恒 1.0）+ ⑦ 结构回归条目——此 bug 再犯测试当场红 |
| **状态** | ✅ **已修复 · 玄参 2026-11-13 真机复验通过**（原话「现在好了，怪物被命中的时候闪了」）；随 B13.20a~d 批次提交 |
| **教训** | 「条件性包一层 widget」= 翻转子树结构 ⇒ 子 State 销毁重建；凡是 FutureBuilder 驱动的素材组件，重建首帧必须有 initialData 兜住，否则 waiting 帧就是占位色块（与 F197「素材不显示」同类的静默降级家族） |

## F200 · 天气徽章底色与草地/太阳图标「不搭」（真机 · 已修复）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-13 晚，玄参真机反馈（附截图）：花园右上角天气状态灯的浅绿底色「看起来不太搭配」，要求参考其他 App / 天气预报图标优化背景色 |
| **根因** | 底色 `0xFFC0DD97`（浅绿）与花园草地同色系（绿上加绿融进背景），且与黄太阳 / 橙风筝位图邻近色打架；行业调查（100 个天气类 App 图标统计）：外沿主色 **70% 为蓝 / 白 / 深**，「黄太阳 + 蓝天」是天气图标事实标准高对比组合，没有主流天气图标用绿底 |
| **修复** | `kGardenWeatherBadgeStatusOkColor` 浅绿 → **淡天蓝 `0xFFBFE0F2`**（四方案对比图玄参拍板选②；none / done 两态同改）；todo 态（雾霾青蓝 + 红描边 + 红「!」）不动，仍可辨 |
| **测试** | `garden_weather_badge_test`（①③ 写死值）/ `weather_a3_banner_ui_test`（3 处）/ `weather_debug_override_test`（done 态）同步换锚 `0xFFBFE0F2` |
| **状态** | ✅ 代码 + 测试 + 文档（A7 设计 §3 / §11、最终方案）已同步；**待玄参真机复验** |

## F201 · 微风/大风天气的叶子「不像叶子」（真机 · 已修复）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-13 晚，玄参真机反馈（附截图）：多风天气飘的叶子「不太像叶子」（原话「不太想」），问 AI 能否自己做 |
| **根因** | `GardenWeatherFxShape.leaf` 用 `canvas.drawOval` 画**纯椭圆**——深绿 `0xFF2E5D24` 圆角胶囊，无叶尖无叶脉，读不出「叶子」语义 |
| **修复** | 改 `Path` **梭形叶 + 中脉**：两段二次贝塞尔（控制点向叶尖偏 12%）拼两端尖叶轮廓 + 主轴向白提亮 45% 细线中脉（`_leafPath` 复用 / `_leafVeinColors` 缓存，零逐帧分配）。**动画机制逐位不动**（横飘 / 起伏 / 摆动），形状是静态几何 ⇒ 连续性探针口径不受影响；微风 18 片 + 大风 6 片一处改全局生效。玄参拍板：代码画，不要素材 |
| **测试** | fx 测试只锚 alpha / 数量 / 连续性（`garden_weather_fx_test` / `_continuity_test`），不锚形状 ⇒ 零测试改动；跑全量回归确认 |
| **状态** | ✅ 代码 + A7 设计 §8.3 文档已同步；**待玄参真机复验**（若代码版观感不足，备选 = 玄参提供 WebP 叶子素材按 `weatherArtOf` 模式接入） |
| **补充（2026-11-14 第十四批）** | 玄参当日交付 8 张落叶/花瓣去背景 PNG（`/素材归档/…/叶子/已处理`），已缩至长边 128px 入 `assets/fx/leaves/leaf_01..08.png` 并**接入位图渲染**：粒子按固定种子随机选图、`p.size` = 视觉长边（与代码叶同尺寸）、phase 派生固定初始倾角 ±0.8rad；位图未就绪/缺失回退代码梭形叶（美术永不阻塞）。动画机制/数量/α 逐位不变 |

## F202 · 🔴 家长连赠多笔只弹最后一笔（真机 · 已修复）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-14 上午，玄参真机反馈：家长端先赠 5 ☀、紧接着赠 10 ☀，回孩子端只弹「+10」一张卡，5 的提示被吞——**两笔都已入库**（余额/来源页可查），纯提示层缺陷 |
| **根因** | `_checkParentGiftNotice` 判据 = `latestByRefType('parent_gift')` 最新一条 + SP 已读键只存**单 id**：第二笔入库后「最新一条」指向它且 id ≠ 已读键 ⇒ 只弹第二笔；第一笔的未读提示被覆盖，**永远不弹** |
| **修复** | 判据改**时间水位线**（`acked_parent_gift_watermark_<childId>`，毫秒 epoch）：未读 = `ts > 水位` 的**全部** parent_gift（`ledger.all()` 过滤，不给 `SunlightRepository` 加方法——签名绝不变铁律）；弹卡 = 一张卡**逐笔一行**（时间正序，多笔时行名带 HH:mm），确认后水位推进到最新一笔 ts。旧「单 id」键**迁移**（只跑一次）：旧 id 找得到 ⇒ 水位 = 该条 ts（历史不重弹）；找不到 ⇒ 水位 = 最早一笔 ts − 1ms ⇒ 全部补报一次（金色卡内容区自带 SingleChildScrollView，多笔长卡可滚动不溢出） |
| **测试** | `parent_gift_notice_test` fake 供数改走 `all()`（壳层不再读 `latestByRefType`）+ 新增 ⑤「连赠 5+10 一张卡逐笔两行，5 不再被吞」⑥「旧 id 迁移：旧 ack 之前的历史不重弹」；`gold_notice_confirm_label_l10n_test` fake 同步 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；**待玄参真机复验**（连赠两笔 → 一张卡两行） |

## F203 · 🔴 战斗中快速连点胶囊 ⇒ 发射/击中/落地/开箱音效全消失（真机 · 已修复）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-14，玄参真机反馈：守卫战测试中十分快速点击阳光胶囊时，发射音效、击中音效、宝箱落地音效、开箱音效**全部消失**，只剩战斗底噪（小怪跑步声） |
| **根因** | 战斗 4 个 cue 全走 [playSfxPaths] 的**单共享 SFX 播放器**：每支起播前 `player.stop()` 掐掉上一支（F116「后到者赢」本为长配音互斥设计）；连点时 `setAsset` 反复被下一支的 `stop()` 打断 ⇒ `loadAssetBounded` 超时 ⇒ 该候选判失败 ⇒ 两轮重试全败 ⇒ 静默。宝箱落地 / 开箱也被高频攻击 / 击中音效掐住。战斗 BGM 是独立第四播放器（B13.6 就分了通道），所以跑步声不受影响——恰好只剩它响 |
| **修复** | **SFX 叠加池**（C120-4）：`AudioService.playSfxOverlap` + 4 槽懒建播放器池，每支独立 load+play、互不 stop ⇒ 短音效可自然叠加（发射+击中几乎同现是产品直觉）；挑槽 = 优先空闲（`playing`/`loading`/`buffering` 都算忙）、全忙游标轮换；setAsset 超时的槽**重建**（F133 同款：卡 loading 的播放器会占着共享音频会话）。4 个调用点改走池通道（guardAttack / guardHit / guardChestLand / guardChestOpen；宝箱演出层走既有可注入接缝，测试钉音量不变）；**长配音（护眼/结算/升级）仍走原单播放器互斥通道**（F116 语义零回归） |
| **测试** | `audio_service_test` 新增 F203 组：挑槽策略纯函数（空闲优先 / 全忙轮换 / 游标绕回）、null 槽静默降级、soundOn=false 跳过；「互不掐断」的播放级行为 headless 无音频后端覆盖不到 ⇒ 真机验证（先例：F70 ⑤⑥） |
| **教训** | 「单播放器 + 后到者赢」只适合**互斥**语义的配音场景；高频短音效（每次点击都可能触发）需要**并行通道**。当年 F116 修的是「后发起掐断先发起」，这次的反面教训是「先发起也会把上一支掐掉」——同一个单播放器，两种症状 |
| **状态** | ✅ 代码 + 测试 + 文档（裁定表 C120-4）已同步；**待玄参真机复验**（快速连点：每发都有发射音效、命中即击中音效、落地/开箱完整） |

## F204 · 🔴 一键护理不清空盆干扰物（真机 · 已修复）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-15，玄参真机反馈：「我刚才给花园做了一件护理，但是发现空盆的杂草和害虫没有被清理掉，这应该是个bug」 |
| **根因** | 空盆干扰物（F155-B）是**独立玩法线**（`EmptyPotService` + `PotDisturbanceRepository`，按 potIndex 定位、无 plant 行可挂）；一键护理的 `OneClickPlan.careTargets` 只由**有植物盆**派生，且 garden_page 334 行注释当时把「一键护理不触碰空盆干扰物」登记为**刻意设计**——孩子视角里「护理」就是「把花园收拾干净」，空盆长草却清不掉，语义裂缝 |
| **修复** | **页面组合层**合并两类目标（尊重 EmptyPotService 与 PlantGrowthService 的分立设计，不动域层）：`_onOneClick(care)` 从 `_potDisturbances`（每次 reload 由 `_refreshEmptyPots` 刷新、只含当前空盆）派生 pot 目标，与植物 careTargets **同批计划 / 同批执行**：① 空计划判定改「两侧都空」；② 券 overlay 序列 seq 长度 = 植物处数 + 空盆处数（执行同序取 perk）；③ 确认卡「共清理 N 处，奖励合计 +M ☀」含空盆；④ 执行走 `EmptyPotService.clearWeed/clearPest`（奖励/账本 refType/refId='pot:<i>'/劳动券核销与单清完全同源）+ 轻量脉冲（与植物侧批量一致，不播 4.1s 单清演出）；⑤ 清完由 _run 收尾 `_reload → _refreshEmptyPots` 让浮标消失 |
| **测试** | 新增 `one_click_care_empty_pot_test.dart` 2 用例：A（植物全净、空盆 3 处 → 确认卡「共清理 3 处 +5 ☀」→ 仓储清空 + 账本 3 行 + 汇总 ×3）；B（植物草 + 空盆虫 → 同批 2 处 +3 ☀，refId 分别为 plantId / 'pot:4'）。🔴 测试坑：预置植物 weedAt 必须同步写 `weedPestRollDay=today` 幂等位，否则 _reload → tickAll 的每日 roll 用 NoHitRandom 把预置杂草重写成无草 |
| **教训** | 「独立服务 = 独立语义」防住了域层污染，却造出了**入口遗漏**：新增批量入口时只扫了主服务的目标面，没扫平行的副服务。批量入口每次扩面（care/water/fertilize）都该问一句「另一条玩法线有没有同类目标」 |
| **状态** | ✅ 代码 + 测试 + 文档同步；**待玄参真机复验**（空盆长草虫 → 一键护理 → 确认卡数处含空盆 → 确定后浮标消失、奖励到账） |

## F205 · 🔴 贪婪鼬 50% 闪避率太高、有点难（真机手感反馈 · 已修复 · 待复验）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-19，玄参真机反馈（原话）：「将贪婪鼬的闪避率修改为 40%，因为实际测试下来，50% 的闪避率太高了，有点难。闪避率，食叶虫 25%，馋光鼠 35%，贪婪鼬 40%。」—— **贪婪鼬 MISS 明显变多，约一半概率白打**，孩子侧观感「太难」。同日玄参确认**守卫那一批**（按钮/旗帜判定：玩过才出旗帜；6 点日界；资源拦截：开战前拦截并提示去专注）真机验收**通过** |
| **根因** | `kGuardDodgeProbM3 = 0.50`（B13.22 · C120-7 定的「精英感」数值，`0.5³ = 12.5%` 三发全闪避）**未随真机手感反馈回调**；该值自 2026-11-14 裁定后一直钉在 0.50，没有「手感反馈 → 参数回调」的闭环 |
| **修复** | `kGuardDodgeProbM3` **0.50 → 0.40**（`lib/core/constants/prd_params.dart`，**本批唯一数值改动**）。**三档最终值 = 馋光鼠 0.35 / 食叶虫 0.25 / 贪婪鼬 0.40**（`kGuardDodgeProbM1` / `kGuardDodgeProbM2` 已是现值，不动）；新值口径 `0.4³ = 6.4%`（旧的 `0.5³ = 12.5%` 一并更正）⇒ 命中更容易、MISS 明显变少；**闪避区间锚随之 0.15~0.40**。常量注释改写为「B13.22 保留 + 2026-11-19 修订（当前生效版）」双段（翻案留痕）；五份文档同步：守卫设计 §四-C（新增修订条）+ §八口径注、裁定表 **C120-14**、进度表 §3 最近一批 + 鼬闪避行、待测清单 **G20-19**、本表 F205 |
| **测试** | **无断言钉死 0.50** —— 全仓 grep 结论：`guard_battle_sim_test` G2（:199）只断言 `m.dodgeProb ≤ 0.50`、`guard_battle_property_probe_test` W7（:56）只断言 `m.dodgeProb ∈ [0.15, 0.50]`，两者都是**区间上界**（0.40 仍在区间内 ⇒ 天然成立，断言**未改**、测试意图不变）；`guard_battle_balance_probe_test` 的最坏阵容与闪避敏感性表用**手工剧本**显式给定 `dodge: 0.35 / 0.25 / 0.15`，**不引用 m3 常量** ⇒ 既有平衡用例在更宽松的 0.50 口径下仍全绿，**0.40 只会更易打，不引入新红**（2026-11-19 实测：该探针 23 例全绿，m3 单怪 HP5 = 4829ms，仍 < 6s 出场间隔门槛）。全量 **5372 全绿 / 1 败**（唯一红 = `test/qa/wish_ui_qa_test.dart` 的 **QA-G5** 提交前源码守卫，提交后自然复绿、非缺陷）；analyze **0e / 0w / 76i**（2026-11-19 实测） |
| **状态** | ✅ 代码 + 文档已同步；**待玄参真机复验**（0.40 手感：贪婪鼬 MISS 频率应比 0.50 时明显下降，复测点见待测清单 G20-19） |

## F206 · 🔴 详情「我做到了」按钮点击无响应 + 确认卡文案重复两次（真机 · 已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-19~20，玄参 iPad13 真机反馈（附截图）：愿望详情卡右下角「我做到了」按钮**点击无响应**；玄参口径「这个地方应该是『实现了』，点击之后弹出二次确认卡片，然后放到愿望池里保存」。另一张截图反馈：达成二次确认卡上「确定是你自己做到的吗？」**标题 + 正文出现两次**。 |
| **根因** | ① 详情办法卡 `WishTaskCard` 的「我做到了」在详情弹层里**没接 `onDidIt` 回调**（只做展示），点击自然无响应；而真正能「达成愿望进愿望池」的主按钮又被「必须有目标值 `hasGoalTarget`」闸门挡住不渲染（"小汽车"愿望 targetValue=0）——两个按钮叠在一起，能点的没接线、接线的看不见。② 确认卡 `confirmTitle`/`confirmMessage` 两处都传了同一句「确定是你自己做到的吗？」。 |
| **修复** | ① 领域层 `selfFulfill` 删除目标值闸门（玄参拍板放开，详见裁定表 **C122-3**）；详情入口收敛为唯一一枚「实现了」（纯函数 `wishRealizeEntryOf`：有手动办法→首条办法卡方盒；无办法→主按钮），接「弹二次确认→确认落库进愿望池→自动关详情」；保留二次确认/撤销/盖章含 child。② 确认卡 `confirmTitle` 改新 key「恭喜，愿望实现啦！」(`wishRealizedCongrats`)、不再传 `confirmMessage`（正文消失），`confirmMessage` 参数改可选 `String?` 兼容其它调用点。③ 本轮同批换 3 蛋美术 + 51 帧循环树动画（详见 C122-4 + 美术规范 0-pre.4）。🔴 schemaVersion 恒 32 未动。 |
| **测试** | 新增 `test/child/wish_detail_realize_test.dart`（唯一入口/取消不落库/确认进池/单句文案）、`test/child/wish_tree_scene_animation_test.dart`（帧索引边界/51帧落盘/10s周期/几何常量）等；改写 domain/qa/i18n 相关断言（非删测试）。QA 4 变异全被抓、md5 恢复一致。全量 **5375 全绿 / 0 败**；analyze **0e/0w/76i**（2026-11-20 实测）。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参 iPad13 真机已验收通过并点头提交**（2026-11-20）。 |

## F207 · 🔴 守卫大招两轮真机反馈 9 项（结算矛盾/孩子端购买卡/演出滞后等 · 已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-22，`ba79510`（C124~C133）装机后玄参两轮真机反馈：先接入「统一技能特效」，再 5 条（帮助卡 / 能量条去锁 / PIN / 演出 8s→6s / 文案），再 5 条（隐私文案 / 虚线能量条 / 免费点战士弹购买卡 / 结算标题矛盾 / 换 cast 美术）。详见裁定表 **C134**。 |
| **真 Bug（4 项）** | ① **结算标题自相矛盾**：开火但被偷（`didAttack=true`、`stolenSun>0`）仍标「守卫成功」，与卡面「被偷 N 阳光」行打架——账本正确（`+4` 参战奖 + 真扣 `−3` 并存），仅标题判据漏被偷条件 ⇒ `noFireTitle = !didAttack \|\| stolenSun > 0`。② **孩子端弹购买卡**：免费档战斗态点战士走 `showPremiumUpsell` 买断引导卡，违反「孩子端零购买入口」⇒ 改 1s 淡出轻提示（`showBriefNotice`「需要解锁完整版才能释放专属技能」）。③ **大招演出滞后/怪消失太早/特效打半空**：cast 4s + fx 4s 严格串行 8s 太长、fx 视觉重心偏下半空、清怪触发帧第 7 帧远早于新素材落地帧 ⇒ 第 2s 提前挂 fx 总 6s、`kUltimateFxVisualCenterY` 0.68→0.52、触发帧 6→13(0 基)、fx 音轨走叠加池不掐 cast。④ **iPad 英文首登文案/图标不符**：帮助卡标题改「向日葵技能怎么用」、🌻→战士站立 UI、免费档加小字；「卸载即彻底删除」措辞不实（PIN Keychain 保留）改文案。 |
| **非 Bug（1 项 · 定性）** | 玄参报「重装 APP 首次进家长端输 PIN 后直接进、密码一直 123456」。**定性非 bug**：iOS Keychain（`flutter_secure_storage`）卸载 App 不清，PIN 保留是**防孩子卸载重装绕过家长锁的安全特性**（同 C127 残留机制）；未改 PIN 逻辑，仅改隐私文案如实告知。 |
| **纯素材/体验（4 项）** | ⑤ 统一技能特效替换（27 帧 1470×630 + 音轨换源 `统一技能特效.mp4`，4.086s/md5 `33b3d6b0…`，纯素材替换零代码改动）；⑥ 能量条去两把锁 + 免费档改灰色虚线空框（`_DashedCellPainter`，买断档亮色路径保留）；⑦ 文案「小小葵」→「向日葵战士」（胶囊 + 教学）；⑧ cast 美术换「大招动作优化」27 帧 720²（增益 1.1027→1.0586，只换美术几何/代码不动）。 |
| **测试** | 全量 **5588 全绿 / 0 败**（5582→+6；2026-11-22 实测）；analyze **0e/0w/76i**。QA 增量守卫 `qa_bugfix5_independent_test.dart`（S1~S7 20+ 例）/ `qa_guard_ultimate_differential_test.dart`（免费档 1s 提示不弹购买卡）/ `qa_ultimate_timing_differential_test.dart`（补时/lead/触发帧 13/音轨不掐 cast/增益 1.0586）/ `guard_ui_boundary_test.dart`（参战+被偷 3⇒失败标题）；受控变异全转红、md5 恢复一致，主理人独立复算采信。 |
| **状态** | ✅ 代码 + 测试 + 素材 + 文档已同步；✅ **玄参真机逐条验收全通过并点头提交**（2026-11-22，提交 `86b0801`）。 |

## F208 · 🔴 许愿树「成长任务闭环」两个隐藏缺陷（家长确认不生效 / 门控第 6 路径绕过 · 已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **背景** | 玄参 2026-11-22 提出闭环需求：有成长任务的愿望 **未完成任务就不能进愿望池**；任务卡按钮「实现了」→「我做到了」，走「孩子提交 → 家长确认 → 愿望实现」；进收藏箱任务一起收起来、拿出直接显示；换愿望不用处理。详见裁定表 **C135** / PRD `许愿树_成长任务闭环_增量PRD_v0.1.md` / 架构 `…_架构设计_v0.1.md`。 |
| **真 Bug ①（家长确认后愿望永不推进）** | `task_checkin_service.dart:verifyCheckIn` 在 CAS（`pending→verified`）成功后，回调 `onWishCheckInVerified` 时传的是**抢占前读到的 pending CheckIn 对象**。编排服务 `progressDeltaOf` 判 `status != verified` ⇒ 恒返 0 ⇒ 家长确认后愿望**不推进、永久停在 pending**；且会**误发 `taskRejected`** 埋点。<br>**修法**：CAS 后显式构造 `status: CheckInStatus.verified` 的 `resolved` 快照再回调（零新增接口 / 列 / 常量）。<br>**发现方式**：工程师实现中实证发现（架构 v0.1 原把它列为「仅核对不改」）。QA 双重证明必要性——同进程对照（改回 pending 快照则愿望停 pending、progress=0）+ 受控变异 M3（`status: verified`→`c.status`）用例全 RED。 |
| **真 Bug ②（门控第 6 条路径绕过）** | 全部 `→fulfilled` 写入原以为只收口在领域 `wish_orchestration_service._complete()`（5 个调用点）。实际 **data 层 `task_local_repository.dart:174 settleWishFocus()`** 在 Drift 事务内**直接写 `status: fulfilled`**（:200-217），完全绕过 `_complete`。若门控只挂 `_complete` 一处，孩子用「专注型愿望任务」把进度刷满即可**跳过「全部任务 verified」门控** —— 直接架空玄参的核心需求。<br>**修法**：单一判据纯函数 `wishTasksAllDone({tasks,checkIns,now})`（`wish_progress.dart`，全库仅 1 处定义）+ **两类收口各挂一次**：领域 `_tryComplete()` 覆盖 5 条、data 事务 `settleWishFocus` 内 `_wishTasksAllDoneInTx` 覆盖第 6 条。<br>**发现方式**：架构师 grep 实证发现，主理人复核确认属实（**主理人初审只 grep 了 `lib/domain/`、漏了 data 层，是自己的盲点**）。QA 受控变异 M1（摘 data 门控）/ M2（摘 `_tryComplete`）分别使「专注刷满不进池」「selfFulfill 不得成真」用例 RED。 |
| **测试** | 全量 **5653 全绿 / 0 败**（5588→+65；2026-11-22 实测）；analyze **0e/0w/76i**。QA 独立用例 `test/qa/wish_growth_loop_independent_qa_test.dart`（25 例，真实 `NativeDatabase.memory()` + 真实仓储装配，不复用工程师 Fake）；4 处受控变异全 RED 并 SHA256 逐字节还原。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参真机验收通过并点头提交**（2026-11-22，提交 `1a2a35a`，与 F209 同一批）。 |

## F209 · 🔴 许愿树 v0.2 真机 3 条反馈 + 花园背景音定性（已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-22，许愿树闭环装机后玄参真机反馈 3 条：①「家长已审批通过成长任务，但没有按钮把它放进愿望池」+ 蛋应换实现蛋；② iPhone 花园右侧 2 个图标偏大遮挡花园；③ iPhone 许愿树底部 3 个按钮偏大。详见裁定表 **C135** / PRD `…_增量PRD_v0.2.md` / 架构 `…_架构设计_v0.2.md`。 |
| **真 Bug（1 项）** | **手动任务型愿望打卡成功却不进池**。`wish_orchestration_service.dart:640` `if (!hasGoalTarget(wish.targetValue)) return wish;` —— 「我做到了」手动任务型愿望通常 `targetValue==0`，命中该闸门**直接 return** ⇒ 打卡虽 verified（任务显示「已完成」），愿望**不推进、不进池**，卡在半路无出口。<br>⇒ v0.1 的「家长确认后自动进池」口径对**手动任务型愿望实际未生效**（`hasGoalTarget` 三处闸门 :244/:640/:692 同源）。<br>**修法（翻案）**：新增领域薄入口 `putIntoPool({id,now})`，复用 `_tryComplete(source=Progress) → _complete` **唯一收口**（**不是新写入路径**）、绕过 `hasGoalTarget` 闸门；孩子端详情卡在「全部任务 verified」时把「换个愿望 + 放进收藏箱」两按钮**换成单个「放进愿望池」**，二次确认后进池。v0.1「自动进池」对 `targetValue>=1` 的愿望**仍成立、旧断言全保留不改**。 |
| **非 Bug（1 项 · 定性）** | 玄参报「iPad 13 模拟器花园页背景音不响（浇水施肥音效正常）」。**定性非代码 bug**：家长端**「背景音乐」开关当时是关闭状态**，玄参打开后即有声音。🔴 连带结论：上一轮基于「`_suspendedForBackground` 挂起残留」假设所加的 `_healStaleBackgroundSuspension` 修复**前提不成立**，已在提交前**整段剔除**（连同 `test/m3/audio_stale_background_suspend_test.dart`），不留无对应缺陷的代码（备份于 `/tmp/audio_fix_backup_1735.dart`）。 |
| **纯体验（2 项）** | ② iPhone 花园顶部簇**天气徽标 + 许愿树入口**两枚按 `kPhoneEntryScale=0.8` 缩（视觉 56→44.8dp，整簇 `ConstrainedBox(min48)` 保热区；**浇水壶不动**）；③ iPhone 许愿树底部**三个圆形大按钮** `wish_tree_scene.dart` 先 `clamp(84,92)` 再 ×0.8（85.8→68.6dp）。**iPad 恒 ×1.0、逐字节不变**。蛋联动：`face==hasWays && tasksAllDone ⇒ eggDone`（实现蛋），池段 `wish_pool_tile.dart` 零改动、无新增图片。 |
| **测试** | 全量 **5694 全绿 / 0 败**（剔除音频 5 例后实测；含许愿树两批共 +101；2026-11-22）；analyze **0e/0w/76i**。QA 独立用例 `test/qa/wish_v02_yan_independent_test.dart`（20 例，真实 Drift）；6 条断言全 PASS，**4 组变异全 RED 并 SHA256 还原**（putIntoPool 门控 / emit 守卫 / 蛋判据 `tasksAllDone` / `compactScaleFor` iPad 分支）。三个天气测试期望值改动逐 hunk 审查：**只改手机档、iPad 逐字节不变、断言强度反而上升**。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参真机验收通过并点头提交**（2026-11-22，提交 `1a2a35a`，与 F208 同一批）。 |

## F210 · 🔴 许愿树 v0.3 真机 4 条反馈（已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-22，C135 装机后玄参真机反馈 4 条：①「愿望处理了之后（放池/放箱）这张卡片是干啥的？不需要吧，把这个卡片提醒机制删除」；②「愿望池和收藏箱点出来的卡片宽度没适配 iPad，有点窄」；③「愿望池卡片右边的小星星是干啥的？想要小飞机那个实现的愿望还没有小星星」；④「点树上的愿望展开卡片，点放进收藏箱后卡片不会消失，还能继续点换个愿望/实现了」。详见裁定表 **C136**。 |
| **真 Bug（1 项）** | **放进收藏箱后详情卡不消失**（反馈 4）。`wish_tree_page.dart` 的 `_collect(wish)` 只调 `collectToBox` 落库，**没有 `Navigator.pop`** ⇒ 愿望已进箱但详情卡留在原地，「换个愿望」「实现了」按钮仍可点——已收进箱的愿望不该再有这些入口（箱内只能「取回」）。<br>**修法**：`onCollect` 改为 `await _collect(wish)` 成功后 `if (ctx.mounted) Navigator.of(ctx).pop()`，**落库抛错则 `catch (_) { return; }` 不关卡**（避免异常时误关、孩子看不到失败）。范式照抄既有 `onRealized`。收藏箱侧「只能取回」本就由 `wish_collection_tile.dart` 取回按钮 + `wishRealizeEntryOf` 对非树上返回 `none` 满足，未改。 |
| **非 Bug（1 项 · 定性 + 体验补强）** | 反馈 3「小星星是干啥的」：🌟 判据 = `fulfillSource == kWishFulfillSourceChild`（孩子自助点「实现了」），「想要小飞机」走家长确认任务 ⇒ `source=progress` ⇒ **无星，设计如此非缺陷**。但**单标识让用户读不出机制**是真实体验缺陷 ⇒ 改**双轨互补**：`SourceChild → 🌟「我自己做到的」`（key `wish_pool_self_badge` 不变）/ 其余（`progress` / `parentAction` / 历史 `null`）→ 🤝「爸爸妈妈帮我做到的」（新 key `wish_pool_parent_badge` + 文案 `wishParentFulfilledBadge`），**每张池卡必有且仅有 1 个标识**，各带 `Tooltip` + `Semantics` label（`excludeFromSemantics` 只留 Tooltip 防读屏念两遍）。判据收口到 `WishPoolTile.isParentHelped`（其内部即 `!isSelfFulfilled`）——🔴 QA 变异发现该公开函数原本**生产零调用点**（UI 自写三元），已改为 `_sourceBadge` 实调它，否则「改了判据却不生效」。 |
| **体验（2 项）** | ① **通知卡片裁剪 + 中文化**：原 `_checkWishNotices()` 把 13 种 `WishEventKind` **全弹**、`subtitle: event.kind` 直接显示英文枚举名（`fulfilled` / `released`），孩子看不懂。改为新增**唯一映射点** `wishReplyNoticeSubtitleOf(kind, t)`（`wish_l10n.dart`，**返回 `null` 即不弹卡**，过滤口径与文案口径同一函数防漂移）：只保留 `taskVerified`「爸爸妈妈确认你做到啦」/ `taskRejected`「爸爸妈妈说这个再试试」，其余 11 种状态类一律静默；标题改 `wishNoticeReplyTitle`「爸爸妈妈回应你啦」（`wishFruitGrowing` **保留未删**，`wish_card.dart` 果实阶段仍在用）。🔴 **被过滤事件也必须写已读**（写「本次扫到的全部未读」），否则永远未读、每次首帧全表扫 `tracking_events` 越用越慢；有卡要弹时写已读仍在弹窗**关闭之后**（防「未看先读」吞通知）。<br>② **池/箱弹窗 iPad 宽度**：`_openListDialog` 原硬编码 `maxWidth: 420`，iPad 13″ 仍 420 显窄长。改新增纯函数 `wishListDialogWidth(w) = (w - 48).clamp(0, kGardenHelpDialogMaxWidth=600)`（**复用花园同一 600 常量**，48 = 本弹窗 `insetPadding` 左右 24 之和），并用 `SizedBox(width:)` 做 **tight** 约束——🔴 只改 `maxWidth` 是假修（`SingleChildScrollView + Column(min)` 会收缩到内容固有宽，与 `garden_page.dart` 玩法说明弹窗同一个坑）。实测 **iPhone 390 → 342（与现状逐点一致）**、**iPad 834/1032 → 600**。树上愿望**详情卡仍 420**（玄参没提，不动）。 |
| **测试** | 全量 **5760 全绿 / 0 败**（2026-11-22 实测；基线 5694 → 5760，含工程师 27 例 + QA 独立 39 例）；analyze **0e / 0w / 76i**（与基线逐项一致）。QA 独立用例 `test/qa/c136_independent_verify_qa_test.dart`（39 例，事件走生产 `emitCrossEndEvent` 不手搓 payload、宽度在真实生产弹窗读 `SizedBox.width` 验 tight、收藏箱失败用真抛错替身、双轨在真实 drift 三来源端到端验）；6 条断言全 PASS，**6 组变异全 RED 并 md5 逐字节还原**（M1 taskVerified→null / M2 已读集合只写弹卡项 / M3 clamp 600→420 / M4 `isParentHelped`→false / M5 回退旧单轨 / M6 删 pop）。既有 `wish_wiring_qa_test.dart` / `wish_cross_end_refresh_test.dart` **零改动即过**（调用点仍 2 处，断言未放宽）。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参真机 4 条全部测试通过并点头提交**（2026-11-22，提交 `6ffb93c`）。 |

## F211 · 🔴 测试服两反馈：许愿树背景音过大/循环口径 + 守卫免费第二能量球上锁（已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-23 测试服反馈两条：①许愿树背景音「声音有点大，降到一半」且「循环跟花园一致，每 30s 播一次」；②守卫模式免费用户第二个能量球是上锁状态，要改成跟向日葵战士头顶能量条一样「虚线状态、保持统一」。详见裁定表 **C137 / C138 / C139**。 |
| **体验（C138 · 2 项）** | ① **音量减半**：`audio_service.dart:54` 新增 `kWishTreeAmbientVolume=0.5`，仅许愿树独立播放器 `_wishAmbientPlayer` 每轮起播用（L1710）；花园 `setVolume(1.0)` 两处与 SFX clamp 未动。② **循环口径对齐**：C137 原「播完静默 30s」≈40s 周期，花园真实是 `garden_page.dart:1885 Timer.periodic(30s)` + `LoopMode.off` + 曲长约 10s =「响 10s + 静默 20s、起播间隔恒 30s」。改 `remaining = gap − played`（:1682/1731/1732）使许愿树起播间隔同花园 30s；仍用顺序协程、四重防护（代际/意图/幂等/后台）全保留。 |
| **体验（C139 · 1 项）** | 守卫 `_EnergyDot.locked` 分支原在灰环上叠 `Icons.lock_rounded`，改 `CustomPaint(_DashedEnergyDotPainter)` 灰色虚线圆（`#9E9E9E` / dash 4-3 / 线宽 1.2），与向日葵战士头顶能量条免费档逐项一致。🔴 **只改显示层**：权限判定 `!isPremium && i==1`、能量累计 `i==0 && energy>=1`、点按提示卡 `_showEnergyLockedHint` 全未动。 |
| **测试** | 全量 **5800 全绿 / 0 败**（5784→+16；2026-11-23 主理人实测）；analyze **0e/0w/76i**。QA 独立 16 例（`qa_independent_c138_wish_ambient_test.dart` 8 + `qa_independent_c139_energy_dot_test.dart` 8）；周期证据 P1 实测间隔 999~1008ms（旧口径约 1500ms）；**3 组变异全 RED 并恢复无残留**（音量 1.0 / 周期满 gap / 锁图标换回）；路由 NoOne。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参真机验收通过并点头提交**（2026-11-23，与 C137 背景音接入同批）。 |

## F212 · 🔴 花园左上角守卫券英文文案截断（已修复 · 待玄参模拟器确认）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-24 玄参模拟器截图（255×134）：花园页左上角「664 ☀」下方守卫券白卡英文显示「Today: Water 0...」，尾部被省略号截断；中文界面「今日浇水 -1」正常。 |
| **真 Bug（1 项）** | `guard_buff_chip.dart` 原 `Text.rich` 把 ☀ WidgetSpan + 免费券 ` xN` TextSpan 挂在 children 里，跟正文一起被 ellipsis 截断；en 文案 `Today: Water 0☀ x1` 比 zh 长得多，手机 `uiScaleOf` 恒 1.0、文字槽仅约 104pt，单行/两行都放不下 ⇒ 尾部 ` x1`（剩余次数）或 ☀ 被吞。🔴 `x1` 是玄参 B13.20a 明确要的核心信息（「用一次变 x1」），吞掉等于功能显示失效。**修法（B13.21，两轮）**：① 把 ☀ 和 ` xN` 从 `Text.rich.children` **拆成 Row 末尾独立 widget**（xN 带 Key `guardBuffChipRemaining`、ASCII 小写 x、用完灰显；☀ 独立 Image、用完 opacity 0.45），从此**根本不进 ellipsis 路径**——结构性保证，与字体/字号无关；② 正文 `maxLines: 1→5`（天花板非定高，zh 仍 1 行、常规 en 2~3 行）保留 ellipsis 仅作极端字号兜底。`maxWidth:132*uiScale`、图标 24、gap、Wrap、`IgnorePointer`、`chipKey`、四个纯函数、ARB 全未动。 |
| **非 Bug（2 项 · 定性）** | ① **测试字体假阳性**：QA 第 1 轮用 `flutter test` 默认 **Ahem** 字体报「施肥用完@1.3 卡高 91pt、遮植物 57%」并要求返工——Ahem 每字符≈1em、字宽是**真机 Roboto 的 2.17×**。用 SDK 真 Roboto 精确复刻：截图原案@1.0=90.7px(1行)、施肥用完@1.3=158px(2行)，两行容量 208px 均排得下；主理人按拆分版布局（文字槽 78~92pt）复算真机卡高 **31.6~40.3pt**；QA 随后用 `FontLoader` 注入 SDK 真 Roboto-Bold/Black 对**真实 widget** 一手实测：免费券@1.0=31.6pt / @1.3=40pt、施肥用完@1.0=32pt / @1.3=40pt（卡宽 143~144pt），与复算一致且 `didExceedMaxLines=false`、全部文案逐字符绘制——**真机卡高上限 40pt**（改动前 31.6pt，增量≤9pt），Ahem 同场景虚高至 45~91pt 纯属字体伪影；券卡 IgnorePointer、天气灯/FAB 零交集 ⇒ 判 **Ahem 伪影归档、不返工**。② ` xN` 从「空格分隔」变「2pt SizedBox gap」、☀ 从 `\uFFFC` 变独立 Image——信息完整、视觉可读，非缺陷。 |
| **测试** | 全量 **5824 全绿 / 0 败**（基线 5822 → 用例⑥⑦各 +1；2026-11-24）；analyze **0e / 0w / 76i**。工程师测试 `guard_buff_inline_chip_test.dart` ⑥⑦ 用 `getBoxesForSelection` 逐字符判据（非只看原始串的假绿）；QA 独立逐字符复验 4/4 PASS（en 免费券@1.0/@1.3、施肥用完@1.0/@1.3 的 `x1`/`-2`/`Used up`/☀ 全有绘制 box、`didExceedMaxLines=false`）；**变异** `maxLines:5→2` ⑥⑦ 双 RED、逐字节恢复 GREEN、md5 一致；窄槽位 `guard_ui_boundary_test.dart:270`（160pt+en+1.3×）绿。QA 路由 **NoOne**。 |
| **状态** | ✅ 代码 + 测试已落工作区、文档已同步；🔴 **未提交**（玄参本轮未授权）；⏸ **待玄参模拟器确认**英文券尾部 `x1`/☀ 可见（debug 模拟器与真机字体接近，最终以真机为准）。

### B13.22 修订（2026-11-24 下午）· 以本段修订为准

> 旧 F212 正文原样保留、不覆盖；与本段不一致之处以本段为准。玄参模拟器新截图暴露 F212 引入的排版松散：iPad 上数值 `0` 单独成行，iPhone 上正文与 ☀x0 之间出现大段假空白。

- **前置核查**：9 券种 × zh/en × 手机（390，uiScale 1.0）/ iPad 13″（1032，uiScale 1.6）× 正常/用完态 = **44 组**，用 SDK 真 Roboto-Black 度量并按 Flutter `TextPainter._contentWidthFor` 布局模型复算。原方案（数值仍留在正文段落）**9 组不达标**，另有全局缺陷：正文与数值 0 间距，`Today: Water0 ☀ x1` 黏字。
- **玄参批准的修订方案（四处落地）**：① 数值从正文拆进 Row 尾部紧凑组（`Text(effectValueOf, key: guardBuffChipValue, maxLines:1)` + 2px + Opacity(☀) +（免费券）2px + xN），正文改走新增的 `inlineBodyOf`；② 正文 `Text.rich` 加 **`textWidthBasis: TextWidthBasis.longestLine`**，段落盒宽取最长**已排**行宽，假空白归零；③ 正文与尾部组之间补回 **`SizedBox(width: 2)`**，消除黏字；④ 卡宽 **`132*uiScale → 136*uiScale`**（手机总宽 136+12=148 < 测试① 的 `<160`）。`maxLines:5` / ellipsis / fontSize 11·height 1.2·w800 / 白卡 / IgnorePointer / 24 宽插画 276:294 / gap 常量 / 既有纯函数全未动。
- **QA 第 2 轮真 Roboto 探针挖出的真回归**：en + textScale 1.3 + 320×568 / 390×844 + 施肥券(quota2,used2) / 专注加餐券(quota1,used1) 用完态，正文断成 3 行、`up` 孤行，卡高 **57pt**（历史真机口径 40pt）。根因：`· Used up` 留在正文而数值被挪走后，正文槽仅约 70~79px，完整串宽 141.7 / 148.9px；单靠 NBSP 仍是 3 行，卡宽又受 136 硬约束不能再放宽。
- **最终定稿（玄参已裁定维持现状）**：en 已用完且非免费券时，`inlineBodyOf` 返回 `动作词 ·\nUsed up`（如 `Feed ·\nUsed up`），主动去掉 `Today: ` 前缀，换两行且末行完整；zh 与其他状态零回归；**卡宽维持 136*uiScale，`maxWidth*textScaler` 公式作废**。曾为 Ahem 字体临时放宽的 `didExceedMaxLines` 断言已撤销、恢复严格判据，错误注释改为实测值。
- **磁盘事实**：`lib/presentation/child/widgets/guard_buff_chip.dart` md5 `0ae5f8f493f305a1ec2650f63fb1d851`；`test/guard/guard_buff_inline_chip_test.dart` md5 `680f2de2665e9ee4a5374c30a7ee643d`。QA 真 Roboto 新探针 `test/guard/qa_guard_buff_roboto_orphan_test.dart` **4/4 绿**、目标测试 `guard_buff_inline_chip_test.dart` **14/14 绿**（主理人本地复算同）；QA 第 2 轮 44/44 组合、全量 5831、真 Roboto 180 组合全绿；analyze **0e/0w/76i**；en_overflow_probe 绿。
- **状态**：✅ 孤行/超高 Bug 已修；✅ QA 第 2 轮 **NoOne**；✅ 玄参定夺维持现状；🔴 本轮未 git commit / push。

## F213 · 🔴 选种卡背面简介显示不全（手机 zh/en · 已修复 · 待玄参模拟器确认）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-30，C150 四物种接入后玄参双模拟器回归反馈：手机端（中文 + 英文）点击植物卡片翻面后，背面植物简介显示不全（附截图）。明确要求**卡片大小/高度不变**，在卡片内部右侧加滑块让文字可滚动完整显示。详见裁定表 **C151-A**。 |
| **真 Bug（1 项）** | `garden_page.dart` 的 `_backFace()` 故事区用 `Expanded + Text(lore.story, maxLines: 4, overflow: ellipsis)`，固定卡高下长文案第 4 行被吞且无任何滚动手段，zh/en 均复现。<br>**修法**：新增 `ScrollController _storyScrollCtrl`（`dispose` 中释放），故事区改 `RawScrollbar(controller, thumbVisibility: true, thickness: 3.5, radius: 2)` 包 `SingleChildScrollView(controller, padding: EdgeInsets.only(right: 9))`，去掉 `maxLines`/`overflow` 让全文可达。🔴 **卡片高度行 `height: kPlantCardHeight * uiScaleOf(context)` 逐字未改**，卡宽/字号/其它视觉零改动。 |
| **非 Bug（1 项 · 定性）** | QA 第 1 轮在 en + textScale 1.3 下报「背面头部 Column 8px 底部溢出」——在干净基线 `61780d4` 上同一断言同样红，属**既有无关问题**，与本批修复无关。测试夹具据实分流：zh 用 1.3（中文故事短、头部无此问题）、en 用 1.0（长故事已足够溢出，绕开既有头部红），两档都真走滚动路径。 |
| **测试** | 新增 `test/verify/qa_species_card_back_scroll_test.dart`（5 例：zh/en 各「全文可读 + 滚到末尾」与「垂直拖拽不误触翻面」+ 1 源码守卫）。真实 widget 路径（装配 `GardenPage` → 点空盆开选种弹窗 → 点卡翻面），断言 `RawScrollbar` + `SingleChildScrollView` 在场、故事 `Text` 无 `maxLines`/无 `overflow`、背面 Container 高度仍严格 `= kPlantCardHeight * uiScaleOf(context)`、`jumpTo(maxScrollExtent)` 全文可达、拖拽后仍在背面。源码守卫钉死高度行逐字未改、故事区无 `maxLines: 4`、控制器已释放。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参 iPhone 17 双模拟器复测通过**（「植物卡片说明显示完全了，测试通过」）——背面右侧滑块可滚全文、卡高/尺寸未变；✅ **已提交 `4cdb4b7`**（2026-11-30，与 F214 同批、C151）。 |

## F214 · 🔴 除虫动画中浇水导致虫未清 + 全花园锁死（iPad Pro 13 · 已修复 · 待玄参模拟器确认）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-30，玄参 iPad Pro 13 花园页点除虫，动画未播完时又选中花盆点浇水；此后虫子未被清理仍在盆上，且花园其他盆的杂草/虫子都无法清理、无法选中。详见裁定表 **C151-B**。 |
| **真 Bug（1 项 · 并发状态机锁死）** | **根因链**：`_clearPest` 写库成功后 `setState(_busy = true)` 并 `_playCareEffect(pest, onFinished: _onClearAnimated)`；动画期间 `CareEffectOverlay` 是 `IgnorePointer`，花盆点击未被挡；`_openCareSheet` / `_openPlantSheet` 原**无 `_busy` 闸门** ⇒ 浇水成功调 `_playCareEffect(water)` **直接覆盖** `_activeEffect` ⇒ 旧 pest spec 的 `onFinished`（`_onClearAnimated`）永不执行 ⇒ `_busy` 恒 true、`_suppressTickets` 恒非空、`_suppressReload` 抑制刷新 ⇒ 虫还在、全花园点击被挡，形成不可逆锁死。<br>**修法（两处）**：① `_openCareSheet` / `_openPlantSheet` 首行加 `if (_busy) return;`（入口闸门，动画期间不弹任何面板）；② `_playCareEffect` 覆盖 `_activeEffect` 前先摘出旧 `onFinished`，`setState` 之后补调 `superseded()`（不在 setState 内嵌套），保证被抢占动效的业务收尾恰好结算一次。 |
| **测试** | 新增 `test/verify/qa_garden_care_concurrency_test.dart`（4 例）：真实 widget 路径①演出中点有植物盆不弹 `PlantCareCard`、②演出中另一盆浮标被挡且票据释放后仍可正常清除（不泄漏刷新）；③同构最小 `StatefulWidget` 复刻单槽 effect 覆盖语义（旧回调恰好结算一次、新 spec 留到自己的 onComplete）；④源码守卫钉死两个面板闸门 + 覆盖兜底三行。夹具补 just_audio 平台桩 + `AudioService.resetForTest()` + path_provider mock，点击花盆底部中间避开木牌热区，末尾 `pump(6s)` 排空 SnackBar/飘字 timer。 |
| **复验** | QA 独立复验：全量 **6092 通过 / 1 失败**（唯一失败 `premium_alipay_entry_test.dart:251` 在干净基线 `61780d4` 上同样失败，既有无关）；`flutter analyze` **0 error / 0 warning / 76 info**（全为既有 info）；新增两文件 **9/9 全绿**；**3 组变异 RED-GREEN** 通过、恢复后 md5 一致；路由 **NoOne**。QA 变异自证确认守卫有效（M1 闸门去掉 / M2 补调去掉 / M3 卡背滚动去掉均转红）。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；✅ **玄参 iPad Pro 13 双模拟器复测通过**——确认动画期间花盆不可点、除虫动画中不能选杂草，即入口闸门生效，「这样一来不容易出问题」可接受；✅ **已提交 `4cdb4b7`**（2026-11-30，与 F213 同批、C151）。 |

## F215 · 🔴 花园玩法说明弹窗压满全屏（iPhone/iPad · 已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-30，玄参 iPhone / iPad 双模拟器截图反馈：花园页点左下角「玩法 / Play」木牌后弹出的说明弹窗几乎占满整个屏幕（iPhone 顶部贴灵动岛、底部贴 home 条，iPad 同样压满），观感差。要求只在屏幕中间部分显示、兼顾 iPhone/iPad 不同尺寸。详见裁定表 **C152-A**。 |
| **真 Bug（1 项）** | `garden_page.dart:1946` `_showGardenHelp` 的 `ConstrainedBox(maxHeight: (viewport.maxHeight - 48).clamp(...))` = 全屏高减 48，内容长时直接撑满。<br>**修法**：新增常量 `kGardenHelpDialogMaxHeightRatio = 0.72` + 纯函数 `gardenHelpDialogMaxHeight(viewportHeight) => (viewportHeight × ratio).clamp(0, ∞)`（与宽度纯函数同款模式、便于单测钉死），`maxHeight` 改调该函数。弹窗内部本就是 `SingleChildScrollView`，限高后内容内部滚动、`Center` 保证垂直居中；内容不满七成时按内容收缩。🔴 **宽度口径（iPhone 350 / iPad 600，玄参 11-20 拍板）零改动**，弹窗文字样式/内容零改动。 |
| **测试** | `test/m3/garden_help_dialog_width_test.dart`（+84/−12）：既有 8 条宽度断言原样保持；新增 8 条高度/居中断言——纯函数（ratio 0.72、844→607.68 / 1032→743.04 / 1372→987.84、0/负数钳 0、844 档严格小于旧「全屏−48」）+ 真实弹窗（iPhone 390×844、iPad 1032×1372：高 ≤ 屏高×72%+1、严格 < 全屏−48、上下间隙差 <2px 居中）+ 源码守卫（新公式行精确存在 + 旧公式已删）。 |
| **复验** | 工程师定向 16/16 全绿、analyze 0e/0w/零新增；QA 独立复验 **NoOne**：全量 **6098 通过 / 1 既有失败**（唯一失败支付测试，干净基线同红）、**3 组变异 RED-GREEN**（ratio 0.72→0.95 / 改回旧公式 / 去 clamp）、md5 逐字节恢复。实测收益：iPhone 弹窗从 796pt → ≤608pt（矮约 24%）、iPad 从 1135pt → ≤988pt。 |
| **状态** | ✅ 代码 + 测试已同步；✅ **玄参双模拟器复测通过**（「弹窗的高度可以，测试通过」）；✅ 已授权提交（与 F216/C152~C155 六批一批，提交号以 `git log --oneline -1` 为准）。 |

## F216 · 🔴 花园玩法木牌热区超出牌面（iPhone/iPad · 已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-11-30，玄参在 F215 复测时附截图反馈：玩法木牌可点击区域明显超出木牌本身（木牌上方可见一条空白热区）。要求收窄到不超出木牌宽度/高度。详见裁定表 **C152-B**。 |
| **真 Bug（1 项）** | `garden_background_layout.dart:56` 的 `kGardenSignNormalizedRect` 标定时**特意外扩**（牌面上方外扩 28 源像素、左右各 5，为凑 44pt 最小热区），玄参看到的空白就是外扩部分。<br>**修法**：归一矩形改为**牌面实测矩形**，四值独立复算——`left=96/1408=0.068182` / `top=2026/3104=0.652706` / `right=356/1408=0.252841` / `bottom=2178/3104=0.701675`（工程师复算纠正主理人派单笔误 0.652709→0.652706，QA 二次独立复算一致）。源像素 = 1408×3104（`assets/garden/background.jpg` 实测）。<br>🔴 权衡：iPhone 390×844 牌面高 ≈**42.1pt**（略低于 44pt 触摸指南），玄参拍板**视觉优先**；`kGardenPotAreaBottomFraction = 0.64` 数值未动（收窄后牌面顶 0.6527，余量从 ~4.3‰ 增至 ~12.7‰）。`garden_sign_hotspot.dart` 仅更新过时注释、功能零改动。 |
| **测试** | `test/m3/garden_layout_v3_test.dart`：独立推导源像素改 96/356/2026/2178（不引用被测常量、破自指），360×780 与 400×880 硬钉值同步更新；**新增「热区矩形必须等于牌面矩形」四向 1e-6 容差断言**（任何外扩必红）；44pt 断言改版（宽度 ≥44 + 高度贴合牌面比例 152/260 + iPhone ≈42.1pt 硬钉 + iPad ≥44，权衡写入注释）。 |
| **复验** | 工程师定向 37/37 全绿；QA 独立复验 **NoOne**：四归一值 Python 独立复算逐位一致、iPhone 牌面高独立核算 42.10pt 与硬钉 42.11±0.2 一致、全量 **6112 通过 / 1 既有失败**、**3 组变异 RED-GREEN**（改回旧外扩值四边断言全红）、恢复 md5 一致。 |
| **状态** | ✅ 代码 + 测试已同步；✅ **玄参双模拟器复测通过**（木牌热区测试通过）；✅ 已授权提交（与 F215/C152~C155 六批一批，提交号以 `git log --oneline -1` 为准）。 |

## F217 · 🔴 头像选择弹窗 iPad 布局两轮返工（一轮缩出细长卡 / 二轮一排 5 个头像太小 · 已修复 · 已验收）

| 项 | 内容 |
|---|---|
| **发现** | 2026-12-01，玄参 iOS 模拟器两轮截图反馈。物种增至 15（16 项）后头像弹窗又高又长：一轮反馈「弹窗好大，缩小一些，超过的部分右侧加滑块」；修复后 iPad 截图二次反馈「这是啥啊，又细又长的……不是说让你把展示状态缩小，是说把外面的卡片整体变短，要有一定的高度，超出的部分右侧加滑块，要适配不同机型，iPad 那么大屏整这么小的卡片多丑」；再修后 iPad 截图三轮反馈「一排就放 3 个头像……跟 iPhone 保持一致，头像放大一些太小了，卡片长度再增加一半」。详见裁定表 **C160-3**。 |
| **根因（两轮方向性错误，非单点 bug）** | **一轮**：把「缩小」做在了**展示状态**上（头像圆 68→52、字号缩小）+ 卡宽锁死 340 ⇒ iPad 上卡片窄长、头像更小，方向做反。**二轮**：改为卡宽放大 560 + 列数自适应 4/5 列 ⇒ 一排 5 个头像格只有 ~72pt 塞在 560 宽里，视觉又碎又小。核心教训：**玄参要的是「卡片壳随机型变、内容不缩、行数少」**，而不是「内容缩小迁就壳」或「多列摊大饼」。 |
| **修法（三轮定稿口径）** | ① 列数**恒 3**（iPad 与 iPhone 一致，`columnsOf` 自适应口径作废）；② 内容放大：选项格 `optionWidthOf(卡宽)=(卡宽−72)/3 钳 72~96`，宽屏头像圆 68→92、立绘 46→66；③ iPad（屏宽 ≥600）卡高上限 440→**660**（「再加一半」），手机维持 440；④ 卡宽封顶 400（3 列大头像自然宽）；⑤ 超出部分网格内部滚动 + `RawScrollbar` 右侧常驻滑块（同一 ScrollController + dispose）。触点 ≥44pt、16 个稳定 key、点击落库 / 锁定提示链路全程不变。🔴 公式坑：`optionWidthOf` 初版漏算 Row 内每项左右各 5 的 Padding（3 项共 30），320 视口溢出恰 10px。 |
| **测试** | `test/c90/child_avatar_test.dart` ⑥ 改钉「平板恒 3 列 3+3+3+3+3+1 + 条目格 96」；`test/verify/qa_new_species_lotus_blueberry_test.dart` C3 改钉「卡宽 400 / iPad 卡高 ≤660 / 尾行可滚动触达」；QA 新增 `test/qa/qa_shelf_avatar_dual_device_test.dart`（5 条双端受控断言：自适应尺寸 / 列数恒 3 / 内部滚动 / 滑块同 controller `identical()` / 无溢出 / 条目格 = optionWidthOf）。改口径时全仓 grep 绑死旧值的断言一次改齐，防旧测试绑住新布局。 |
| **复验** | 专项 30/30、全量 **5995/5995 全绿**（基线 5990 + QA 新增 5 条）、analyze **0e/0w/76i**。雨滴文件 md5 全程未动（批次隔离）。 |
| **状态** | ✅ 代码 + 测试已同步；✅ **玄参双模拟器复测通过**（iPhone ✓ / iPad 三轮定稿「行吧，就这样吧」）；✅ 已授权提交（与 C160 同批，提交号以 `git log --oneline -1` 为准）。 |

## F218 · 🔴 守卫能量豆「实际≥15分钟但完成率<90%」时不发（已修复 · 待真机复测）

| 项 | 内容 |
|---|---|
| **发现** | 2026-12-16，玄参真机实测：孩子设专注 20 分钟、实际做 16 分钟手动退出进入阳光结算，阳光按实际时长正常到账，**但守卫「15 分钟一颗能量豆」没有发放**。 |
| **根因（1 项）** | `guard_service.dart::_creditAndReadEnergy` 用 `isValidFocusSession(session)` 判定发豆资格，该口径 = 实际≥15 分钟**且**完成率≥`kCompletionRateThreshold`(90%)。本次 16/20 = 80% < 90% ⇒ 判为无效专注 ⇒ 不入账 ⇒ 不发豆；而阳光结算走「按实际时长计费」口径所以正常。对照 `guard_voucher.dart` 的 focusMeal 券、`task_checkin_service.dart` 完美日均只看「≥15 分钟」，发豆口径明显写严。详见裁定表 **C161**。 |
| **修法** | 🔴 玄参拍板：能量豆只看**实际专注 ≥ 15 分钟**，不看完成率。新增私有判定 `_isEnergyEligible(FocusSession s) => s.actualFocusMin >= kValidFocusMinutes`，`_creditAndReadEnergy` 内一行替换；幂等去重（`creditedSessionIds`）、每日上限钳制、7 天回看、自然日 dayKey 全部未动。🔴 **未改** `focus_validity.dart` 的 `isValidFocusSession` 本体——它是 WFD/有效专注口径，另有内联重复实现（focus_report / plant_growth / task_checkin / focus_local_repository / settle_page），动了会大面积回归。 |
| **测试** | `test/guard/guard_energy_persistence_test.dart` 就近补 2 条：① 设 20 实际 16（80%）→ 发 1 颗 + 账本含该 id + 重复读仍 1（幂等）；② 实际 14 不发 / 恰好 15（75%）发且只有该条入账。`seedFocus` 增 `plannedMin`/`actualFocusMin` 可选参，默认值保持原 3 处调用零改动。断言全写死字面量，非同源假绿。 |
| **复验** | 工程师定向 3/3 绿 + 全量 **6003 绿 / 1 红**；QA 独立复验 **IS_PASS: YES**：改动范围审计 PASS（focus_validity.dart 零 diff、未碰 iOS/支付、其余内联实现全未动）、定向守卫 3/3、公共判定 17/17、analyze 0e/0w/76i。唯一红项 `qa_wish_shelf_test.dart`「数据层/ARB/schemaVersion 零 diff」是上批「愿望展示架」遗留守卫（硬要求 `lib/domain` 零改动），本次必须改该目录 ⇒ 结构性冲突、非功能回归，commit 后自动转绿。 |
| **状态** | ✅ 代码 + 测试 + 文档已同步；⏳ **待玄参真机复测**（设 20 分钟、16 分钟退出应发 1 颗豆）；✅ 已授权提交（提交号以 `git log --oneline -1` 为准）。 |

## F219 · 🔴 「累计开花植物」花谢后掉回 0 + 首株开花里程碑漏记（已修复 · 待真机复测）

| 项 | 内容 |
|---|---|
| **发现** | 2026-12-25，玄参报告：孩子端「我的」页「累计开花植物」显示 0，但植物已多次开花。问清口径后玄参拍板「按累计开过花的株数修，并连带修首株开花里程碑」；2026-12-27 玄参「先提交吧」，代码本地提交 `de32e92`。详见裁定表 **C162**。 |
| **根因（1 项）** | `lib/presentation/child/pages/child_profile_page.dart:366-367` 用瞬时状态 `p.status == PlantStatus.bloomed` 承载「累计开花植物」指标，与 `lib/l10n/app_zh.arb:1008`「累计开花植物 · {count} 株」及 `docs/产品开发文档_M2M3M4.md:930,939`「『我的』页全部用累计指标……一律累计制」冲突。普通花期 3 天 / 精品 4.5 天花谢后 `_applyBloomCycle`（`lib/domain/services/plant_growth_service.dart:1431-1451`）把 status 改回 `growing`，统计即掉回 0；`settle_page.dart:365-368` 里程碑 4「首株植物开花」用同一瞬时判据，花谢后再结算即漏记。`plants.bloomCount` 写入本身正常（`plant_growth_service.dart:1354-1364` 每次开花 `bloomCount += 1`，此前 DEF-1 已修好枯萎养护时清零问题）。 |
| **修法** | 两处统计判定统一改累计口径：`child_profile_page.dart:366-369` → `plants.where((Plant p) => p.bloomCount >= 1).length`（曾开过花的株数，含花谢后 growing / wilting / dead，单位仍「株」）；`settle_page.dart:365-368` 里程碑 4 同改 `bloomCount >= 1`，花谢后再结算亦能补记。🔴 旧瞬时 `status == bloomed` 口径作废；其余 3 项里程碑条件与 `MemoirService.recordMilestone` 幂等去重、`schemaVersion` 32 / DB 零改动。**已知边界**：植株被 shovel / 死亡硬删行后 `bloomCount` 随行消失，不计入统计与里程碑，彻底解决需另加持久化累计计数（含迁移），本次最小改动未做。 |
| **测试** | `test/m3/garden_stats_ui_test.dart` +1 例（growing+2 / bloomed+1 / growing+0 → 断言「2 株」而非「1 株」）；新增 `test/m3/settle_first_bloom_milestone_test.dart` +2 例（花谢后 `bloomed` 历史触发里程碑 / `bloomCount:0` 不触发）。 |
| **复验** | QA 隔离影子工程先红后绿实证新增测试有效（回退旧口径 5 通过 / 2 失败，修复态 7/7）；全量 `flutter test --no-pub` **6010 通过 / 0 失败**（§0 基线 6002，+3 本次新增、+5 既有测试漂移）；`flutter analyze --no-pub` **0 error / 0 warning / 76 info**；路由 **NoOne**。 |
| **状态** | ✅ 代码 `de32e92` + 本批文档已同步；✅ 玄参 12-27 授权提交推送（提交号以 `git log --oneline -1` 为准）；⏳ 待玄参真机复测。 |
