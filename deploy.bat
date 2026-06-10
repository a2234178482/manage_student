@echo off
setlocal enabledelayedexpansion

set "PROJECT_DIR=%~dp0"
set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"
set "SRC_DIR=%PROJECT_DIR%\src"
set "WEB_DIR=%PROJECT_DIR%\web"
set "OUT_DIR=%WEB_DIR%\WEB-INF\classes"
set "LIB_DIR=%WEB_DIR%\WEB-INF\lib"
set "CATALINA_BASE=%PROJECT_DIR%\tomcat-base"
set "CONTEXT_XML=%CATALINA_BASE%\conf\Catalina\localhost\UserManage.xml"
set "MYSQL_JAR=%LIB_DIR%\mysql-connector-java-8.0.28.jar"
set "HTTP_PORT=8080"

if not defined JAVA_HOME set "JAVA_HOME=C:\Program Files\Java\jdk-17"
if not defined CATALINA_HOME set "CATALINA_HOME=D:\tomcat\apache-tomcat-10.1.53"
if not defined MYSQL_BIN set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
if not defined MYSQL_USER set "MYSQL_USER=root"
if not defined MYSQL_PASS set "MYSQL_PASS=2234178482"

call :load_config
for %%I in ("%JAVA_HOME%") do set "JAVA_HOME=%%~fI"
for %%I in ("%CATALINA_HOME%") do set "CATALINA_HOME=%%~fI"
for %%I in ("%MYSQL_BIN%") do set "MYSQL_BIN=%%~fI"

set "TOMCAT_SERVLET=%CATALINA_HOME%\lib\servlet-api.jar"
set "TOMCAT_JSP=%CATALINA_HOME%\lib\jsp-api.jar"
set "APP_URL=http://localhost:%HTTP_PORT%/UserManage/"

if "%~1"=="" goto show_menu
if /i "%~1"=="auto" goto full_deploy
if /i "%~1"=="full" goto full_deploy
if /i "%~1"=="compile" goto do_compile
if /i "%~1"=="db" goto do_init_db
if /i "%~1"=="passwords" goto do_init_passwords
if /i "%~1"=="start" goto do_start_tomcat
if /i "%~1"=="stop" goto do_stop_tomcat
if /i "%~1"=="restart" goto do_restart
echo Unknown command: %~1
goto show_usage

:show_menu
echo ============================================
echo   User Management System - Deploy
echo ============================================
echo.
echo [1] auto      Full deploy
echo [2] compile   Compile only
echo [3] db        Init database
echo [4] passwords Init passwords
echo [5] start     Start Tomcat
echo [6] stop      Stop Tomcat
echo [7] restart   Recompile and restart
echo [0] Exit
echo.
set /p choice=Select: 
if "%choice%"=="1" goto full_deploy
if "%choice%"=="2" goto do_compile
if "%choice%"=="3" goto do_init_db
if "%choice%"=="4" goto do_init_passwords
if "%choice%"=="5" goto do_start_tomcat
if "%choice%"=="6" goto do_stop_tomcat
if "%choice%"=="7" goto do_restart
if "%choice%"=="0" exit /b 0
goto show_menu

:full_deploy
echo.
echo ===== Full Deploy Start =====
call :check_env
if errorlevel 1 exit /b 1
call :write_context
call :ensure_mysql_jar
if errorlevel 1 exit /b 1
call :do_compile
if errorlevel 1 exit /b 1
call :do_init_db
call :do_init_passwords
call :do_start_tomcat
echo.
echo ===== Deploy Done =====
echo URL: %APP_URL%
echo Login: admin / admin123
exit /b 0

:do_compile
call :check_env
if errorlevel 1 exit /b 1
call :ensure_mysql_jar
if errorlevel 1 exit /b 1
echo [compile] clean...
if exist "%OUT_DIR%" rd /s /q "%OUT_DIR%"
mkdir "%OUT_DIR%"
echo [compile] javac...
set "SRC_LIST=%TEMP%\usermanage-sources.txt"
set "BUILD_DRIVE=Z:"
subst %BUILD_DRIVE% "%PROJECT_DIR%" >nul 2>&1
if errorlevel 1 (
    echo [FAIL] cannot map drive, run as admin or free drive Z:
    exit /b 1
)
%BUILD_DRIVE%
del "%SRC_LIST%" 2>nul
for /r src %%f in (*.java) do @echo %%f>> "%SRC_LIST%"
for %%A in ("%SRC_LIST%") do if %%~zA equ 0 (
    %BUILD_DRIVE%
    subst %BUILD_DRIVE% /d >nul
    echo [FAIL] no java source files found
    exit /b 1
)
set "CP=%BUILD_DRIVE%\web\WEB-INF\lib\mysql-connector-java-8.0.28.jar;%TOMCAT_SERVLET%;%TOMCAT_JSP%"
"%JAVA_HOME%\bin\javac" -encoding UTF-8 -cp "%CP%" -d %BUILD_DRIVE%\web\WEB-INF\classes @%SRC_LIST%
set "COMPILE_ERR=!errorlevel!"
subst %BUILD_DRIVE% /d >nul
cd /d "%PROJECT_DIR%"
if !COMPILE_ERR! neq 0 (
    echo [FAIL] compile error
    exit /b 1
)
echo [OK] compile success
exit /b 0

:do_init_db
if not exist "%MYSQL_BIN%" (
    echo [SKIP] mysql not found
    exit /b 0
)
echo [db] run user.sql ...
"%MYSQL_BIN%" -u%MYSQL_USER% -p%MYSQL_PASS% < "%PROJECT_DIR%\user.sql"
if errorlevel 1 (
    echo [FAIL] database init error
    exit /b 1
)
echo [OK] database ready
exit /b 0

:do_init_passwords
if not exist "%OUT_DIR%\util\InitPasswords.class" (
    echo [SKIP] compile first
    exit /b 0
)
echo [pwd] init passwords...
"%JAVA_HOME%\bin\java" -cp "%OUT_DIR%;%MYSQL_JAR%" util.InitPasswords
if errorlevel 1 (
    echo [FAIL] password init error
    exit /b 1
)
echo [OK] passwords ready
exit /b 0

:do_start_tomcat
call :write_context
if not exist "%CATALINA_BASE%\logs" mkdir "%CATALINA_BASE%\logs"
if not exist "%CATALINA_BASE%\temp" mkdir "%CATALINA_BASE%\temp"
if not exist "%CATALINA_BASE%\work" mkdir "%CATALINA_BASE%\work"
echo [start] Tomcat...
start "Tomcat-UserManage" cmd /c "cd /d "%PROJECT_DIR%" && set JAVA_HOME=%JAVA_HOME%&& set CATALINA_BASE=%CATALINA_BASE%&& set CATALINA_HOME=%CATALINA_HOME%&& call "%CATALINA_HOME%\bin\catalina.bat" run"
timeout /t 4 /nobreak >nul
echo [OK] Tomcat started in new window
echo URL: %APP_URL%
exit /b 0

:do_stop_tomcat
echo [stop] Tomcat...
set "CATALINA_BASE=%CATALINA_BASE%"
set "CATALINA_HOME=%CATALINA_HOME%"
call "%CATALINA_HOME%\bin\catalina.bat" stop
timeout /t 3 /nobreak >nul
echo [OK] Tomcat stopped
exit /b 0

:do_restart
call :do_stop_tomcat
call :write_context
call :ensure_mysql_jar
if errorlevel 1 exit /b 1
call :do_compile
if errorlevel 1 exit /b 1
call :do_start_tomcat
exit /b 0

:check_env
if not exist "%JAVA_HOME%\bin\javac.exe" (
    echo [FAIL] JDK not found: %JAVA_HOME%
    echo Copy deploy.config.example to deploy.config and set JAVA_HOME
    exit /b 1
)
if not exist "%CATALINA_HOME%\bin\catalina.bat" (
    echo [FAIL] Tomcat not found: %CATALINA_HOME%
    exit /b 1
)
if not exist "%TOMCAT_SERVLET%" (
    echo [FAIL] servlet-api.jar not found
    exit /b 1
)
exit /b 0

:ensure_mysql_jar
if exist "%MYSQL_JAR%" exit /b 0
if not exist "%LIB_DIR%" mkdir "%LIB_DIR%"
set "M2JAR=%USERPROFILE%\.m2\repository\mysql\mysql-connector-java\8.0.28\mysql-connector-java-8.0.28.jar"
if exist "%M2JAR%" (
    copy /y "%M2JAR%" "%MYSQL_JAR%" >nul
    echo [OK] copied mysql jar from .m2
    exit /b 0
)
set "M2JAR2=%USERPROFILE%\.m2\repository\com\mysql\mysql-connector-j\8.0.33\mysql-connector-j-8.0.33.jar"
if exist "%M2JAR2%" (
    copy /y "%M2JAR2%" "%MYSQL_JAR%" >nul
    echo [OK] copied mysql jar from .m2
    exit /b 0
)
echo [FAIL] missing %MYSQL_JAR%
echo Put mysql-connector-java-8.0.28.jar in web\WEB-INF\lib\
exit /b 1

:write_context
set "DOC_BASE=%WEB_DIR:\=/%"
if not exist "%CATALINA_BASE%\conf\Catalina\localhost" mkdir "%CATALINA_BASE%\conf\Catalina\localhost"
echo ^<?xml version="1.0" encoding="UTF-8"?^> > "%CONTEXT_XML%"
echo ^<Context docBase="%DOC_BASE%" path="/UserManage" reloadable="true" /^> >> "%CONTEXT_XML%"
echo [OK] context: %CONTEXT_XML%
exit /b 0

:load_config
set "CFG=%PROJECT_DIR%\deploy.config"
if not exist "%CFG%" exit /b 0
for /f "usebackq eol=# tokens=1,* delims==" %%a in ("%CFG%") do (
    set "cfgkey=%%a"
    set "cfgval=%%b"
    if defined cfgkey (
        for /f "tokens=*" %%k in ("!cfgkey!") do set "cfgkey=%%k"
        for /f "tokens=*" %%v in ("!cfgval!") do set "cfgval=%%v"
        if /i "!cfgkey!"=="JAVA_HOME" set "JAVA_HOME=!cfgval!"
        if /i "!cfgkey!"=="CATALINA_HOME" set "CATALINA_HOME=!cfgval!"
        if /i "!cfgkey!"=="MYSQL_BIN" set "MYSQL_BIN=!cfgval!"
        if /i "!cfgkey!"=="MYSQL_USER" set "MYSQL_USER=!cfgval!"
        if /i "!cfgkey!"=="MYSQL_PASS" set "MYSQL_PASS=!cfgval!"
        if /i "!cfgkey!"=="HTTP_PORT" set "HTTP_PORT=!cfgval!"
    )
)
exit /b 0

:show_usage
echo.
echo Usage: deploy.bat [auto^|compile^|db^|passwords^|start^|stop^|restart]
echo First time: copy deploy.config.example to deploy.config
exit /b 1
