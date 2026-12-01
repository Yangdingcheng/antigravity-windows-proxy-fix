# 反重力（Google Antigravity）登录超时与模型加载失败修复 | Google Antigravity Sign-in and Model Loading Fix for Windows

一个 Windows 代理启动器，适用于 Antigravity 直连 Google 接口超时、本地 HTTP 代理能访问同一接口的情况。脚本将代理传给本次启动的应用和继承其环境的子进程。默认使用 Clash Verge 的本地端口 `127.0.0.1:7897`。

## 两种故障表现

| 现象 | 常见报错 | 出错阶段 |
| --- | --- | --- |
| 浏览器授权后，桌面端账号设置失败 | `oauth2.googleapis.com/token`、`connectex` | 桌面端连接 Google 交换登录令牌 |
| 能进入主界面，但模型列表为空 | `Error Loading Models`、`context deadline exceeded` | 应用请求 `daily-cloudcode-pa.googleapis.com/v1internal:loadCodeAssist` |

浏览器和桌面应用可能使用不同的网络设置。在记录这份教程的 Windows 环境里，模型接口直连超时，经本地代理则能收到 HTTP 响应。该案例中，开启 Windows 系统代理后仍出现模型加载超时，因此脚本同时传入 `HTTP_PROXY`、`HTTPS_PROXY` 和应用启动参数 `--proxy-server`。`NO_PROXY` 保留本机回环地址供本地授权回调用。

## 1. 确认 Clash Verge 和端口

1. 打开 Clash Verge，启用可用的配置。
2. 在设置里查看提供 HTTP 代理的混合端口，记录实际数值。本文示例为 `7897`。
3. 在 PowerShell 运行以下命令。端口不同就替换命令里的 `7897`。

```powershell
curl.exe --noproxy '*' --connect-timeout 5 --max-time 8 -sS -o NUL -w '%{http_code}\n' https://oauth2.googleapis.com/token
curl.exe -x http://127.0.0.1:7897 --connect-timeout 5 --max-time 8 -sS -o NUL -w '%{http_code}\n' https://oauth2.googleapis.com/token
curl.exe -x http://127.0.0.1:7897 --connect-timeout 5 --max-time 8 -sS -o NUL -w '%{http_code}\n' https://daily-cloudcode-pa.googleapis.com/v1internal:loadCodeAssist
```

这些请求用于验证连通性，未提交授权码或凭据。Google 返回的 HTTP 错误如 404 或 405 也可说明收到了接口响应。若代理返回 407、502 或 503，检查代理认证、节点和路由。如果直连返回 `000` 且提示超时，而代理请求有 Google 响应，就适合继续用启动器测试。

## 2. 用脚本启动 Antigravity

1. 下载 [Antigravity-Proxy.cmd](Antigravity-Proxy.cmd)，放到固定目录。
2. 默认脚本路径匹配按当前用户安装的 Antigravity。若安装目录不同，用记事本打开脚本，把最后一行中的可执行文件路径改成实际路径。端口不同则修改 `HTTPS_PROXY` 和最后一行里的 `7897`。
3. 保存工作并完全退出 Antigravity。若重新打开后仍复用旧窗口，请在任务管理器确认旧实例已退出。
4. 双击脚本。登录失败时，从应用重新发起 Google 授权。模型加载失败时，进入主界面并检查模型选择器是否出现选项。

## 3. 以后从图标直接打开

1. 在 Clash Verge 中启用开机启动。登录 Windows 后，等托盘中的 Clash Verge 启动完成。
2. 在桌面右键新建快捷方式，将目标设为下列示例。把脚本路径改为实际位置，并保留双层引号。

```text
C:\Windows\System32\cmd.exe /d /c ""C:\Tools\Antigravity-Proxy.cmd""
```

3. 将快捷方式命名为 `Antigravity（代理）`。在属性中将「运行方式」设为「最小化」。也可以在「更改图标」中选择 Antigravity.exe。
4. 以后使用这个图标。原来固定在任务栏的图标可能仍直接启动应用，可取消固定旧入口。

## 仍然失败时

- **本地端口拒绝连接**。先确认 Clash Verge 已运行，端口值与脚本一致。
- **通过代理也超时**。检查当前节点及两条 Google 域名的路由，同时排查本地网络或代理客户端本身。
- **接口可达但应用仍超时**。关闭旧实例后再用脚本打开。在 PowerShell 执行下列命令，检查最初启动的应用进程参数中是否带有 `--proxy-server`。
- **出现 401、403、账号资格或证书错误**。根据实际错误排查账号授权或证书链。本文的连通性测试无法验证账号权限或模型列表。

```powershell
Get-CimInstance Win32_Process -Filter "Name='Antigravity.exe'" |
  Where-Object CommandLine -NotMatch '--type=' |
  Select-Object ProcessId, CommandLine
```

## English quick start

1. Start Clash Verge and check its local HTTP or mixed port. The launcher defaults to port 7897.
2. Compare direct access and proxied access to the two Google endpoints using the commands above.
3. Fully quit Antigravity and run [Antigravity-Proxy.cmd](Antigravity-Proxy.cmd). Adjust the executable path and port if needed.
4. Start a fresh sign-in from the app or open the model picker again. An HTTP response from a diagnostic probe confirms reachability, while successful sign-in and model loading must be checked in the app.
5. For everyday use, enable Clash Verge at Windows login and create a desktop shortcut to the launcher.

卸载时删除自己创建的快捷方式和脚本即可。需要关闭 Clash Verge 开机启动时，在其设置里关闭相应选项。
