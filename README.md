# 待办

<p align="center">
  <img src="DesignRefs/logo-flat-checkbox.jpg" alt="待办 logo" width="120" />
</p>

**贴在桌面边缘的本地四象限待办。没有账号，没有云，数据只留在这台 Mac 上。**

---

## 这是什么

「待办」是一款原生 macOS 小应用（SwiftUI + AppKit）。它用艾森豪威尔四象限帮你把事情分清轻重缓急，日常以贴边小浮层存在——收起时只露出一枚大约 Dock 大小的图标；鼠标放上，先看最紧要的三件事；单击进入磨砂玻璃主窗口，改分类、写备注、设截止日期。

关掉主窗口不会退出。浮层还在，菜单栏也还在。

当前版本 **1.0（build 6）** · Bundle ID `com.krishna.daiban`

---

## 四个象限

| 中文 | English | 含义 |
|------|---------|------|
| **现在就做** | Do now | 重要 + 紧急 |
| **慢慢计划** | Schedule | 重要、不紧急 |
| **快点搞定** | Delegate | 不重要、紧急 |
| **先放放** | Later | 都不紧急也不重要 |

同一象限内上下拖可改优先级；拖到另一格即可换象限。

---

## 主要能力

- **统一添加浮层** — 点标题旁的 `+`、按 `⌘N`，或点某个空象限，都会在中间弹出磨砂玻璃浮层；用「重要吗？」「紧急吗？」芯片选象限；回车添加，`Esc` 或点空白处关掉。从空象限进入会预选好对应分类。
- **截止日期与备注** — 每条可设截止日期、写备注，也可编辑或删除。
- **拖拽整理** — 象限内排序、象限间移动。
- **桌面贴边浮层** — 吸附在屏幕边缘；悬停展示最紧要的三条，并可进入详情；单击打开主窗口。
- **关窗不停** — 主窗口关闭后应用继续驻留；标题栏可缩回浮层；系统红黄绿按钮照常可用。
- **菜单栏** — 可打开主窗口、退出、设置开机启动；应用菜单 / 状态菜单可切换 **中 / EN**。
- **完全本地** — 待办保存在本机 JSON，无账号、无网络同步。

示例条目（虚构）：买咖啡豆、整理书架、回一条消息、预约牙医。

---

## 隐私

没有登录，没有云端，不会上传你的待办。

数据大致落在：

```text
~/Library/Application Support/Daiban/state.json
```

若开启了沙盒，则在对应 Container 路径下的同一文件名。

---

## 视觉与角色

暖奶油底、软桃色 / 浅蓝 / 黄油黄、细线描边、半透明磨砂玻璃，字级偏精致。

吉祥物 **糯糯**：淡色小团子，小眼睛、腮红、头顶一片绿叶。糯糯是本应用的原创角色，**不是**任何第三方 IP 的官方形象。

浅色 logo 为平面加号勾选风格；深色 Dock 图标采用墨青调。

<p align="center">
  <img src="DesignRefs/logo-flat-checkbox.jpg" alt="浅色 logo" width="96" />
  &nbsp;&nbsp;
  <img src="DesignRefs/logo-dark-b-ink-sage.jpg" alt="墨青 Dock 图标" width="96" />
</p>

主窗口是磨砂玻璃四象限；贴边浮层收起时只露出糯糯图标，悬停先看最紧要的三件事。首次打开会请你先写一件最想做的事；点开条目可改截止日期和备注。

<p align="center">
  <img src="DesignRefs/panel-desktop.jpg" alt="主窗口四象限" width="720" />
</p>

<p align="center">
  <img src="DesignRefs/overlay-edge.jpg" alt="桌面贴边浮层" width="352" />
  &nbsp;&nbsp;
  <img src="DesignRefs/overlay-hover.jpg" alt="悬停查看最紧要的三件事" width="352" />
</p>

<p align="center">
  <img src="DesignRefs/empty-first-open.jpg" alt="首次打开" width="352" />
  &nbsp;&nbsp;
  <img src="DesignRefs/todo-detail.jpg" alt="待办详情" width="352" />
</p>

---

## 如何编译与安装

**要求：** macOS 14 Sonoma 或更高 · Xcode 15+（App Store 免费即可）

工程默认 **Sign to Run Locally**（ad-hoc，`CODE_SIGN_IDENTITY="-"`），**不需要**付费 Apple Developer 账号，也不嵌入个人团队描述文件。

在工程根目录：

```bash
xcodebuild -project Daiban.xcodeproj -scheme 待办 -configuration Release \
  -derivedDataPath build \
  -destination 'platform=macOS' \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGN_STYLE=Manual \
  DEVELOPMENT_TEAM= \
  AD_HOC_CODE_SIGNING_ALLOWED=YES \
  ENABLE_HARDENED_RUNTIME=NO \
  build
```

产物大致在 `build/Build/Products/Release/待办.app`。拖进「应用程序」即可。

Gatekeeper 若提示无法验证开发者，可在「系统设置 → 隐私与安全性」选择仍要打开，或：

```bash
xattr -cr /Applications/待办.app
```

可选：`./Scripts/make-icns.sh` 生成独立 `.icns`。

---

## 工程结构

```text
daiban/
  Daiban.xcodeproj/     Xcode 工程与「待办」scheme
  Daiban/               源码、资源、图标
  DesignRefs/           logo 与设计参考（编译不依赖）
  Scripts/              可选工具脚本
  LICENSE               MIT
  README.md
```

---

## License

MIT © dilys09 — 见 [LICENSE](./LICENSE)。

---

## English

**待办** is a local-only macOS to-do app built with SwiftUI and AppKit. No account, no cloud — everything stays in a JSON file on your Mac.

It organizes work into four Eisenhower quadrants (**Do now / Schedule / Delegate / Later**), with deadlines, notes, edit/delete, and drag-and-drop within or between quadrants. New items open in a centered frosted sheet (`+`, `⌘N`, or an empty quadrant). An edge-docked overlay shows your top three tasks on hover; closing the main window does not quit. Optional menu-bar controls and **中 / EN** language switching are included. Mascot **糯糯** is an original character. Version **1.0 (6)**. Ad-hoc signing — no paid Apple Developer membership required. MIT licensed.
