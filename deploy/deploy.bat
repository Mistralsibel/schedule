@echo off
chcp 65001 >nul
REM ============================================
REM  曦序日程 - 一键部署到阿里云 ECS (宝塔面板环境)
REM  用法: 双击运行即可, 服务器信息已按实况填好
REM  前置: 本机 ~/.ssh/id_ed25519 已对该服务器授权免密
REM
REM  线上地址: http://8.136.159.232/
REM    由 vhost /www/server/panel/vhost/nginx/8.136.159.232.conf 提供服务
REM    (站点目录名是 Alano-schedule, 不是 schedule)
REM ============================================

set SERVER_IP=8.136.159.232
set SERVER_USER=root
set SITE_NAME=Alano-schedule

set REMOTE_DIR=/www/wwwroot/%SITE_NAME%
set ARCHIVE=%TEMP%\newshow-deploy.tar.gz

echo [1/4] 本地打包 ...
REM 打包而非逐个 scp: 避免 scp -r assets 在远端已存在 assets 时套出 assets/assets
tar -czf "%ARCHIVE%" index.html three.min.js xlsx.full.min.js assets
if errorlevel 1 goto fail

echo [2/4] 上传到服务器 /tmp ...
scp "%ARCHIVE%" "%SERVER_USER%@%SERVER_IP%:/tmp/"
if errorlevel 1 goto fail

echo [3/4] 解压到 %REMOTE_DIR% ...
ssh %SERVER_USER%@%SERVER_IP% "mkdir -p %REMOTE_DIR% && tar -xzf /tmp/newshow-deploy.tar.gz -C %REMOTE_DIR% && rm -f /tmp/newshow-deploy.tar.gz"
if errorlevel 1 goto fail

echo [4/4] 修正属主与权限 (宝塔站点须为 www:www) ...
REM 注意: .user.ini 被宝塔 chattr +i 锁定, chown/chmod 它必然失败;
REM       必须排除, 否则会中断整条命令链 (已踩过), 末尾 true 保证退出码为 0
ssh %SERVER_USER%@%SERVER_IP% "cd %REMOTE_DIR% && find . -not -name '.user.ini' -not -name '.htaccess' -exec chown www:www {} + ; find . -type d -exec chmod 755 {} + ; find . -type f -not -name '.user.ini' -exec chmod 644 {} + ; true"
if errorlevel 1 goto fail

del "%ARCHIVE%" >nul 2>&1
echo.
echo ✅ 部署完成! 访问 http://%SERVER_IP%/
echo    浏览器强刷 Ctrl+Shift+R 避免旧缓存
echo.
pause
exit /b 0

:fail
del "%ARCHIVE%" >nul 2>&1
echo.
echo ❌ 部署失败: 检查网络 / 免密授权 / 站点目录是否存在
echo    手动验证连通性: ssh %SERVER_USER%@%SERVER_IP%
echo    线上版本备份在服务器 /root/index.html.bak-YYYYMMDD
echo.
pause
exit /b 1
