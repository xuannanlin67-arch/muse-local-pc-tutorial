# Muse 接管本地 Windows 电脑

让 Muse 通过 Agentic Windows MCP 直接操作你的 Windows 电脑：看屏幕、点鼠标、打字、开程序、跑 PowerShell、管文件、管浏览器。

实测通过：2026-12-07，Windows 电脑 `laptop-vt2o4naa`（2560x1600），Muse 侧已验真：52 个工具、读屏、截图成功。

> [中文教程](教程.md) | English version below in this README

## 这是什么

三件套，缺一不可：

1. 电脑上跑一个控制服务（Agentic Windows MCP，8000 端口）
2. 电脑和 Muse 连进同一个 Tailscale 私网
3. Muse 拿着密钥（Bearer）去调那个服务

## 安全警告，先看完

- 连上就等于把整台电脑交给 Muse：能看屏幕、能点、能跑命令、能读写文件。
- 密钥绝不能发到聊天里、发到群里、截图发出去。只填到 Muse 给你的安全表里。
- 任何时候想夺回控制，在电脑上按 `Ctrl + Alt + Shift + Space`。
- 不要开 Tailscale Funnel，不要把 8000 端口暴露到公网。只用 Tailscale 私网。
- 服务必须跑在你登录的那个会话里，不能装成 Windows 服务，否则看不到桌面、点不了东西。
- 电脑关机、睡眠、退出登录，Muse 就连不上了，醒来登录后服务会自动再起。

## 文件清单

| 文件 | 干什么 |
|---|---|
| `setup-new-pc.ps1` | 官方一键安装脚本：装 Python、装服务、生成密钥、建开机任务、装 Tailscale、开 Serve |
| `run-setup.bat` | 双击跑上面那个脚本的启动器 |
| `fix-tailscale.bat` | Tailscale 出问题时修登录和 Serve |
| `move-mcp-to-8000.bat` | 把控制服务搬回 8000 端口 |
| `move-mcp-to-8001.bat` | 把控制服务搬到 8001 端口（8000 被占时用） |
| `check-server.bat` | 查服务在不在听、看最后几行日志 |
| `open-key-file.bat` | 用记事本打开存密钥的文件 |
| `教程.md` | 完整中文教程，含故障排查表 |

## 快速开始（5 步）

### 第 1 步：电脑上装服务

1. 把 `setup-new-pc.ps1` 和 `run-setup.bat` 下载到电脑桌面。
2. 双击 `run-setup.bat`，别关黑窗口，让它自己跑。
3. 它会做 6 步，大概要几分钟：
   - 1/6：没 Python 就从官网装 Python 3.13
   - 2/6：装 agentic-windows-mcp（0.9.9）
   - 3/6：生成密钥，屏幕上会打印 `Generated auth key: ...`，先不用管它
   - 4/6：建开机计划任务，服务跑在 `0.0.0.0:8000`，每次登录自动再起
   - 5/6：装 Tailscale，登录，开 Serve
   - 6/6：打印机器名，只把机器名发给 Muse，绝不发密钥
4. 跑完截图给 Muse 看最后几行。

为什么不用直接双击 `.ps1`：双击默认是用记事本打开，根本运行不了，这是 Windows 的正常行为。所以才要 `run-setup.bat` 包一层，用 PowerShell 加 `-ExecutionPolicy Bypass` 去跑它。

`.bat` 里不能写中文：Windows 命令行读 `.bat` 是按 GBK 读的，文件里写了中文就会全变乱码，一句都执行不了。本包所有 `.bat` 都是纯英文、CRLF 换行。

### 第 2 步：Tailscale 一定要用官方账号，别用 Headscale

Tailscale 有两种“接线员”：官方的 `tailscale.com`，和自建的 Headscale（比如 `headscale.silitok.top`）。电脑和 Muse 必须在同一个接线员下面，否则互相看不见。

打开电脑上的 Tailscale，看左上角显示的是什么：

- 显示你的 Gmail 邮箱，就是官方的，对了。
- 显示 `headscale.xxx`，就是自建的，Muse 得切过去，还得在那个自建服务器上登录批准，而那个账号密码你很可能不知道，就卡住了。

最简单的路：电脑和 Muse 都用官方 Tailscale。

1. 电脑浏览器打开 `tailscale.com`，注册，用一个你知道密码、能收验证码的邮箱。
2. 电脑 Tailscale 里退出旧账号，登录这个新账号。
3. 告诉 Muse“注册好了”，Muse 会给你一条 `login.tailscale.com/a/...` 的链接，打开它，用同一个账号登录批准，Muse 就进同一个网了。
4. 两边都进网后，Muse 查 `tailscale status` 应该能看见你的电脑名和 IP。

### 第 3 步：打开 Serve

Serve 是把电脑上 8000 端口的服务通过 Tailscale 用 https 暴露出来，地址是 `https://<你的机器名>.tailxxx.ts.net/`。

如果装服务那步报 `Serve is not enabled on your tailnet`：

1. 打开它给的那条 `login.tailscale.com/f/serve?node=...` 链接，用同一个账号登录，点启用。
2. 再跑一次 `fix-tailscale.bat`，看到 `Serve started and running in the background` 和 `Available within your tailnet: https://<机器名>.tailxxx.ts.net/ | -- proxy http://127.0.0.1:8000` 就成了。

### 第 4 步：密钥只填安全表，别发聊天

服务起来后，Muse 去连还会拿到 401：`Missing or invalid Authorization header. Expected: Bearer <token>`。这是正常的，只差密钥。

密钥在电脑上这个文件里：

```
C:\Users\<你的用户名>\.agentic-windows-mcp\config.toml
```

1. 双击 `open-key-file.bat`，记事本会打开这个文件，找到 `auth_key = "..."` 那行，复制引号里那串。
2. 点 Muse 给你的安全链接，把那串粘贴进去，提交。
3. 跟 Muse 说一声“填好了”，Muse 会马上试连。密钥绝不发聊天里，也别截图发出来。

### 第 5 步：验真

Muse 会依次验三样，缺一样都不算连上：

1. `list-tools`：应该列出 52 个工具。
2. `DisplayInventory`：读屏幕，实测是 1 块主屏，2560x1600，DPI 144。
3. `Screenshot`：截一张桌面图，Muse 能看到你桌面上开着什么。

三样都过了，才算真正接管。只看到 Tailscale 显示 Connected、只看到服务在听，都不算。

## 端口被占了怎么办（ComfyUI 冲突）

如果 8000 端口已经被别的程序占了，控制服务起不来，Muse 那边会拿到 502。

- 关掉占端口的程序（比如 ComfyUI），再跑 `move-mcp-to-8000.bat`，把服务搬回 8000。
- 不想关，就跑 `move-mcp-to-8001.bat`，把服务搬到 8001，Serve 也跟着改到 8001。

怎么确认服务真起来了：跑 `check-server.bat`，看 `netstat` 那行有没有 `TCP 0.0.0.0:8000 LISTENING`，有就是起来了。

## 日常使用

- 电脑开机登录后，服务自动起，Muse 就能连。不用每次重装。
- 让 Muse 干活时直接说，比如“帮我打开记事本”“截一张屏看看”“把桌面那个文件打开”。
- 做危险操作前 Muse 会先问你，比如删文件、关程序、跑长命令。
- 用完想断开：在电脑 Tailscale 里点断开，或者直接关机。想彻底拆掉，在电脑上跑 `agentic-windows-mcp uninstall`。

## 故障排查

| 现象 | 原因 | 怎么办 |
|---|---|---|
| `.ps1` 双击打不开 | 双击默认记事本打开 | 用 `run-setup.bat` 跑 |
| `.bat` 一跑全是乱码、命令找不到 | `.bat` 里写了中文 | 换纯英文版，本包的都是 |
| 装到 5/6 报找不到 `tailscale.exe` | 脚本去 `C:\Program Files\Tailscale\` 找，没找到 | 跑 `fix-tailscale.bat`，它会自己去找；或者打开开始菜单搜 Tailscale |
| 跑 `fix-tailscale.bat` 报 `NoState` | 找到的那个 `tailscale.exe` 是单独下载的，不是装好的程序 | 打开开始菜单里的 Tailscale 应用，登录后看状态 |
| Muse 看不见电脑 | 两边不在同一个 Tailscale 网（一个官方、一个 Headscale，或两个账号不一样） | 两边切到同一个官方账号 |
| Headscale 登录页要账号密码，不知道 | 那个是公司自建服务器的账号 | 别硬试，改用官方 Tailscale 重新注册 |
| 注册链接打开显示 `Gone / session has expired` | 链接过期了，一般十几分钟 | 让 Muse 重新生成一条新的，马上打开马上批 |
| `Serve is not enabled` | Serve 功能还没在账号里打开 | 打开给的那条链接，登录后点启用，再跑 `fix-tailscale.bat` |
| Muse 拿到 502 | 服务没在听，端口被占或服务掉了 | 跑 `check-server.bat` 看日志；端口被占就换端口或关掉占端口的程序；不行就重启电脑 |
| Muse 拿到 401 | 缺密钥 | 把密钥填安全表，别发聊天 |
| 日志停在启动那行，端口没监听 | 服务起起来又掉了 | 重启电脑，登录后等 1 分钟，再跑 `check-server.bat` |

详细版见 [教程.md](教程.md)。

## 来源与致谢

- 控制服务：[Agentic Windows MCP](https://github.com/homenewstar/agentic-windows-mcp)（PyPI `agentic-windows-mcp` 0.9.9，52 个工具）
- 组网：[Tailscale](https://tailscale.com/) 官方版
- 本教程的步骤、报错、绕法是 2026-12-07 真实走过的，不是照文档抄的。

## License

MIT — 见 [LICENSE](LICENSE)。

---

# Muse Controls a Local Windows PC

Let Muse operate your Windows PC directly through Agentic Windows MCP: see the screen, click, type, launch apps, run PowerShell, manage files and browsers.

Verified 2026-12-07 on Windows PC `laptop-vt2o4naa` (2560x1600). Muse verified 52 tools, display read and a screenshot.

## How it works

1. Run the control service on the PC (Agentic Windows MCP, port 8000).
2. Join the PC and Muse to the same official Tailscale tailnet.
3. Muse calls the service with a Bearer auth key.

## Quick start

1. Copy `setup-new-pc.ps1` and `run-setup.bat` to the PC desktop. Double-click `run-setup.bat` and let it run its 6 steps (install Python 3.13 if needed, install agentic-windows-mcp 0.9.9, generate an auth key, create a logon scheduled task on `0.0.0.0:8000`, install Tailscale, enable Serve). Send only the machine name it prints back to Muse, never the key.
2. Use official Tailscale (`tailscale.com`) on both sides with the same account. Do not use a self-hosted Headscale server unless you know its login.
3. If Serve reports `Serve is not enabled`, open the `login.tailscale.com/f/serve?node=...` link it shows, enable Serve, then run `fix-tailscale.bat` again.
4. Find the auth key in `C:\Users\<you>\.agentic-windows-mcp\config.toml` (`auth_key = "..."`), or open it with `open-key-file.bat`. Paste it only into the secure form Muse sends you, never into chat.
5. Muse verifies with `list-tools` (52 tools), `DisplayInventory` and `Screenshot`. All three must pass.

## If port 8000 is taken

If another app (for example ComfyUI) already uses port 8000, the service will not listen and Muse gets a 502. Either close that app and run `move-mcp-to-8000.bat`, or run `move-mcp-to-8001.bat` to move the service to port 8001. Check with `check-server.bat`: look for `TCP 0.0.0.0:8000 LISTENING`.

## Safety

- Connecting hands the whole PC to Muse. Take back control at any time with `Ctrl + Alt + Shift + Space` on the PC.
- Never expose port 8000 publicly and never enable Tailscale Funnel. Use the private Tailscale network only.
- The service must run in your interactive login session, not as a Windows service.

See [教程.md](教程.md) for the full Chinese tutorial and troubleshooting table.
