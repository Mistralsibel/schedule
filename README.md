# 曦序日程
简约文艺风静态前端日程管理网页，数据本地存储，开箱即用。

## ✨ 功能清单
### 基础功能
- 日程新建、编辑、标记完成、删除
- 跨天任务存续期间每天可见，支持一键延长截止时间
- 任务分类筛选，卡片式日程展示
- 数据导出、一键清理已完成任务
- 浏览器本地持久化存储

### 创意特色
- 昼夜双主题切换：晨光日间 / 星空夜景两套场景
- 自定义页面名称，支持15字限制文艺励志铭
- Three.js 3D许愿灵树，完成任务生成发光果实
- 本周任务花园：7 天枝干时间轴可视化，发光果实 = 已完成、空心 = 未完成，一眼看清每天安排
- 本周每日详情：按天折叠的任务明细，与花园联动展开
- 已完成任务灰度细条沉底：点击或左滑展开操作，悬停浮现完成时间
- 完成彩蛋：每条任务完成时星尘闪烁，今日任务全部完成时全屏蓝黑流星雨划破夜幕
- 灵树养成：按本周完成任务数成长——3 项成长、8 项参天大树、15 项开花，每周一重新开始
- 按时间问候 + 随机诗意寄语，每次打开轮换
- WebAudio 合成音效：完成时风铃清响，全部完成时流星雨琶音（昼夜不同调，无需音频文件）
- 昼夜环境音：白天风声伴偶发鸟鸣、夜晚沉风伴阵阵虫鸣，全部程序实时合成，切主题时交叉淡变（后台标签页自动挂起省 CPU）
- 日程数据统计：本周任务概况、分类分布、优先级分布
- 沉浸式专注模式：输入专注任务、可选匹配本周任务显示截止倒计时；自由专注则为可设时长的番茄钟
- 莫兰迪磨砂玻璃UI，细腻微交互动效

## 🚀 运行部署
1. **本地使用**：浏览器直接打开 `index.html`
2. **公网分享**：支持部署 Vercel / 阿里云OSS / Gitee Pages 等静态平台
3. **阿里云 ECS（已上线）**：
   - 域名入口：**https://schedule.alano.homes**（推荐，带有效 HTTPS 证书）
   - 裸 IP 入口：http://8.136.159.232/（同一份文件，无 HTTPS）
   - 站点目录 `/www/wwwroot/Alano-schedule`（注意目录名不是 `schedule`）
   - 项目为纯静态，只需 Nginx，无需 Node/数据库
   - 日常更新：双击 `deploy/deploy.bat`（服务器信息已填好，免密 SSH 已配）
   - 服务器实况与 vhost 分布见下节

> ✅ **零外链**：全部资源已本地化（three.js / xlsx / 背景图 / logo），音效与环境音均由 WebAudio
> 实时合成，不依赖任何 CDN 或外部音频文件，断网也能完整运行。
>
> 历史上两个主题环境音曾外链阿里云 OSS（`audio-day.mp3` / `audio-night.mp3`），
> 该地址已失效，现改为程序合成，不再有外部依赖。

## ☁️ 服务器实况（2026-11-30 核实，勿凭记忆改）

**站点已上线：http://8.136.159.232/**

| 项目 | 实际值 |
|---|---|
| 服务器 | 8.136.159.232（阿里云 ECS · Alibaba Cloud Linux 3 · 宝塔面板） |
| nginx | 1.30.6，宝塔提供，位于 `/www/server/nginx` |
| 站点目录 | `/www/wwwroot/Alano-schedule`（**不是** `schedule`） |
| 生效 vhost | `/www/server/panel/vhost/nginx/8.136.159.232.conf` |
| 属主 / 权限 | `www:www`，目录 755 / 文件 644 |
| SSH | `root@8.136.159.232`，本机 `~/.ssh/id_ed25519` 免密可用 |
| 磁盘 | 40G，已用 11G，余 27G |

> ⚠️ `/usr/bin/nginx` 是系统自带、不服务任何站点 —— **不要 `apt install nginx`，
> 也不要 `systemctl reload nginx`**，会装出第二个 nginx 抢 80 端口。
> 校验与重载只用这一条：`/www/server/nginx/sbin/nginx -t && /etc/init.d/nginx reload`

### 同机 vhost 分布（改动前务必看清）
```
0.default.conf             server_name _                     → /www/server/nginx/html       宝塔默认页
8.136.159.232.conf         server_name 8.136.159.232         → /www/wwwroot/Alano-schedule  本项目(裸IP入口)
schedule.alano.homes.conf  server_name schedule.alano.homes  → /www/wwwroot/Alano-schedule  本项目(HTTPS)
alano.homes.conf           server_name alano.homes www.…     → /www/wwwroot/alano.homes     花笺四季(勿动)
```
`alano.homes.conf` **没有泛解析**（只有 `alano.homes` 和 `www.alano.homes`），
所以 `schedule.alano.homes` 不会被花笺四季接走。它含严格防盗链（校验 Referer），改动前先备份。

### 日常更新（一键）
双击 `deploy/deploy.bat` 即可，服务器信息已按实况填好。
流程 = 本地 tar 打包 → scp 到 `/tmp` → 解压到站点根 → 修正属主与权限。

> 💡 用 tar 而非 `scp -r assets`：后者在远端已存在 `assets/` 时会套出 `assets/assets`，二次部署即出错。
>
> 💡 `.user.ini` 被宝塔 `chattr +i` 锁定，`chown`/`chmod` 它**必然失败**。脚本已排除该文件、
> 并用 `;` 而非 `&&` 串联权限命令，否则整条链会在这里中断（已踩过）。
>
> 💡 脚本不自动备份；线上历史版本备份在服务器 `/root/index.html.bak-YYYYMMDD`。

### 域名入口 schedule.alano.homes（已上线）

**https://schedule.alano.homes**

| 项目 | 实际值 |
|---|---|
| 线上地址 | **https://schedule.alano.homes**（HTTP 自动 301 跳 HTTPS） |
| DNS | 万网 A 记录 `schedule` → `8.136.159.232`，已在阿里/Google DNS 生效 |
| vhost | `/www/server/panel/vhost/nginx/schedule.alano.homes.conf`（源文件 `deploy/nginx.conf`） |
| 证书 | Let's Encrypt ECC(ec-256)，2026-11-30 ~ 2027-02-28 |
| 证书路径 | `/www/server/panel/vhost/cert/schedule.alano.homes/{fullchain.pem,privkey.pem}` |
| 自动续期 | acme.sh cron 每日 4 次（2:30/8:30/14:30/20:30），下次续期 2027-01-29，续期后自动 reload |
| 站点文件 | 复用 `/www/wwwroot/Alano-schedule`，与裸 IP 入口同一份，不占额外磁盘 |

改 vhost 的流程（**务必先 `-t` 再 reload**，同机还跑着花笺四季）：
```bash
scp deploy/nginx.conf root@8.136.159.232:/www/server/panel/vhost/nginx/schedule.alano.homes.conf
ssh root@8.136.159.232 "/www/server/nginx/sbin/nginx -t && /etc/init.d/nginx reload"
```

> ⚠️ **不要删掉 80 端口里的 `location ^~ /.well-known/acme-challenge/`**。
> 证书续期走 http-01 webroot 验证，这个 location 必须排在 `return 301` 之前，
> 删了或被跳转拦截会导致续期失败、证书到期后站点直接不可访问。
>
> ⚠️ **`server_name` 不要写 `8.136.159.232`**：该 IP 已有独立 vhost，重复会触发
> `conflicting server name` 告警，并可能抢走现有裸 IP 入口。
>
> ⚠️ 子域名**不需要单独备案**（主域名 `alano.homes` 已备案，实测 HTTPS 返回 200）。
> 只有注册全新顶级域名才需新增备案（管局发新后缀编号，需数周）。
>
> ⚠️ **部分公司/校园网 DNS 会把 `alano.homes` 及子域解析成 NXDOMAIN**（本机实测遇到过，
> 用 `223.5.5.5` / `8.8.8.8` 查则正常）。打不开时先换公共 DNS 或临时写 hosts，
> 别误判成服务器配置问题：
> ```
> # C:\Windows\System32\drivers\etc\hosts
> 8.136.159.232 schedule.alano.homes alano.homes
> ```

## 🛠 技术栈
HTML + CSS + 原生JavaScript + Three.js
纯前端项目，无需后端服务

## 📌 使用须知
- 数据保存在浏览器本地：换浏览器、换设备、或从不同域名打开，数据互不相通
- 跨浏览器迁移：在原浏览器点「导出备份」下载 JSON 文件，新浏览器点「导入备份」选择该文件
- 清理浏览器缓存会丢失日程，请定期导出备份
- 浏览器无痕模式关闭后不会保留任何数据
- 仅限个人非商用使用
