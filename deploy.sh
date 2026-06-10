#!/usr/bin/env bash
# 用户综合管理系统 - 自动部署脚本 (Linux/macOS)

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="$PROJECT_DIR/src"
WEB_DIR="$PROJECT_DIR/web"
OUT_DIR="$WEB_DIR/WEB-INF/classes"
LIB_DIR="$WEB_DIR/WEB-INF/lib"
CATALINA_BASE="$PROJECT_DIR/tomcat-base"
CONTEXT_XML="$CATALINA_BASE/conf/Catalina/localhost/UserManage.xml"
MYSQL_JAR="$LIB_DIR/mysql-connector-java-8.0.28.jar"
HTTP_PORT="${HTTP_PORT:-8080}"

# 默认配置
JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk}"
CATALINA_HOME="${CATALINA_HOME:-/opt/tomcat}"
MYSQL_USER="${MYSQL_USER:-root}"
MYSQL_PASS="${MYSQL_PASS:-2234178482}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_ok()   { echo -e "${GREEN}[成功]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[提示]${NC} $*"; }
log_fail() { echo -e "${RED}[失败]${NC} $*"; exit 1; }
log_step() { echo -e "${YELLOW}$*${NC}"; }

load_config() {
    local cfg="$PROJECT_DIR/deploy.config"
    [[ -f "$cfg" ]] || return 0
    while IFS='=' read -r key val; do
        [[ "$key" =~ ^#.*$ ]] && continue
        [[ -z "$key" ]] && continue
        key="$(echo "$key" | xargs)"
        val="$(echo "$val" | xargs)"
        case "$key" in
            JAVA_HOME)     JAVA_HOME="$val" ;;
            CATALINA_HOME) CATALINA_HOME="$val" ;;
            MYSQL_USER)    MYSQL_USER="$val" ;;
            MYSQL_PASS)    MYSQL_PASS="$val" ;;
            HTTP_PORT)     HTTP_PORT="$val" ;;
        esac
    done < <(grep -v '^\s*#' "$cfg" | grep '=')
}

write_context() {
    mkdir -p "$(dirname "$CONTEXT_XML")"
    cat > "$CONTEXT_XML" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<Context docBase="$WEB_DIR" path="/UserManage" reloadable="true" />
EOF
    log_ok "已更新 Tomcat 上下文"
}

ensure_mysql_jar() {
    [[ -f "$MYSQL_JAR" ]] && return 0
    mkdir -p "$LIB_DIR"
    local m2="$HOME/.m2/repository/mysql/mysql-connector-java/8.0.28/mysql-connector-java-8.0.28.jar"
    [[ -f "$m2" ]] && cp "$m2" "$MYSQL_JAR" && log_ok "已从 Maven 本地仓库复制 MySQL 驱动" && return 0
    m2="$HOME/.m2/repository/com/mysql/mysql-connector-j/8.0.33/mysql-connector-j-8.0.33.jar"
    [[ -f "$m2" ]] && cp "$m2" "$MYSQL_JAR" && log_ok "已从 Maven 本地仓库复制 MySQL 驱动" && return 0
    log_fail "缺少 $MYSQL_JAR，请手动下载后放入 web/WEB-INF/lib/"
}

preflight() {
    log_step "[检查] 环境依赖..."
    [[ -x "$JAVA_HOME/bin/javac" ]] || log_fail "未找到 JDK: $JAVA_HOME"
    [[ -f "$CATALINA_HOME/lib/servlet-api.jar" ]] || log_fail "未找到 Tomcat: $CATALINA_HOME"
    log_ok "JDK 与 Tomcat 检查通过"
}

compile() {
    preflight
    ensure_mysql_jar
    log_step "[编译] 清理并编译..."
    rm -rf "$OUT_DIR"
    mkdir -p "$OUT_DIR"
    find "$SRC_DIR" -name "*.java" > /tmp/usermanage-sources.txt
    "$JAVA_HOME/bin/javac" -encoding UTF-8 \
        -cp "$MYSQL_JAR:$CATALINA_HOME/lib/servlet-api.jar:$CATALINA_HOME/lib/jsp-api.jar:$OUT_DIR" \
        -d "$OUT_DIR" \
        @/tmp/usermanage-sources.txt
    log_ok "编译完成"
}

init_db() {
    log_step "[数据库] 执行 user.sql ..."
    if ! command -v mysql &>/dev/null; then
        log_warn "未找到 mysql 命令，跳过数据库初始化"
        return 0
    fi
    mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" < "$PROJECT_DIR/user.sql"
    log_ok "数据库初始化完成"
}

init_passwords() {
    [[ -f "$OUT_DIR/util/InitPasswords.class" ]] || log_warn "请先编译，跳过密码初始化" && return 0
    log_step "[密码] 初始化用户密码..."
    "$JAVA_HOME/bin/java" -cp "$OUT_DIR:$MYSQL_JAR" util.InitPasswords
    log_ok "密码初始化完成"
}

ensure_tomcat_dirs() {
    mkdir -p "$CATALINA_BASE/conf/Catalina/localhost"
    mkdir -p "$CATALINA_BASE/logs" "$CATALINA_BASE/temp" "$CATALINA_BASE/work"
}

start_tomcat() {
    write_context
    ensure_tomcat_dirs
    export CATALINA_BASE CATALINA_HOME
    log_ok "Tomcat 启动中..."
    echo "============================================"
    echo "  访问: http://localhost:${HTTP_PORT}/UserManage/"
    echo "  账号: admin / admin123"
    echo "============================================"
    "$CATALINA_HOME/bin/catalina.sh" run
}

stop_tomcat() {
    export CATALINA_BASE CATALINA_HOME
    log_step "[停止] Tomcat..."
    "$CATALINA_HOME/bin/catalina.sh" stop || true
    sleep 2
    log_ok "Tomcat 已停止"
}

full_deploy() {
    echo "========== 开始一键部署 =========="
    preflight
    write_context
    ensure_mysql_jar
    compile
    init_db || true
    init_passwords || true
    ensure_tomcat_dirs
    export CATALINA_BASE CATALINA_HOME
    log_ok "部署完成，正在前台启动 Tomcat..."
    echo "访问: http://localhost:${HTTP_PORT}/UserManage/"
    "$CATALINA_HOME/bin/catalina.sh" run
}

usage() {
    echo "用法: $0 {auto|full|compile|db|passwords|start|stop|restart}"
    echo "  auto/full  - 一键部署"
    echo "  compile    - 仅编译"
    echo "  db         - 仅初始化数据库"
    echo "  passwords  - 仅初始化密码"
    echo "  start      - 启动 Tomcat"
    echo "  stop       - 停止 Tomcat"
    echo "  restart    - 重新编译并重启"
    echo ""
    echo "配置: 复制 deploy.config.example 为 deploy.config"
}

load_config

CMD="${1:-}"
case "$CMD" in
    auto|full)   full_deploy ;;
    compile)     compile ;;
    db)          init_db ;;
    passwords)   init_passwords ;;
    start)       write_context; ensure_tomcat_dirs; export CATALINA_BASE CATALINA_HOME; "$CATALINA_HOME/bin/catalina.sh" run ;;
    stop)        stop_tomcat ;;
    restart)     stop_tomcat; write_context; compile; ensure_tomcat_dirs; export CATALINA_BASE CATALINA_HOME; "$CATALINA_HOME/bin/catalina.sh" run ;;
    "")          usage ;;
    *)           usage; exit 1 ;;
esac
