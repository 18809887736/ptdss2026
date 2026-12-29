#!/usr/bin/env bash
# Cgn-Ptds 短信服务一键部署：在开发机上构建镜像，传到目标机并启动。
#   deploy.sh init                 生成本机的 .env，Redis 密码和管理令牌自动填入随机值
#   deploy.sh build  [标签]         构建短信服务镜像，标签默认取 git 短提交号
#   deploy.sh prepare              在目标机上建目录，首次使用时执行一次
#   deploy.sh push   [标签]         把镜像、compose.yml、.env 传到目标机并加载
#   deploy.sh up                   在目标机上启动或更新
#   deploy.sh release [标签]        build + push + up
#   deploy.sh verify               检查发送接口是否正常、管理接口是否受保护
#   deploy.sh ps | logs [服务] | restart [服务] | down
# 目标机用环境变量 TARGET（默认 syth@100.110.195.39）和 REMOTE_DIR（默认 /data/ptdss-sms）指定。
set -euo pipefail

DEPLOY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${TARGET:-syth@100.110.195.39}"
REMOTE_DIR="${REMOTE_DIR:-/data/ptdss-sms}"
SSH_OPTS=(-o ConnectTimeout=20)
SSH_CMD=(ssh "${SSH_OPTS[@]}")
IMAGE="cgn-ptds/sms"

die() { printf '错误：%s\n' "$*" >&2; exit 1; }
info() { printf '==> %s\n' "$*"; }
usage() { sed -n '2,11p' "${BASH_SOURCE[0]}" | sed -E 's/^# ?//'; }
remote() { "${SSH_CMD[@]}" "$TARGET" "$@"; }

need_env() {
    if [ ! -f "$DEPLOY_DIR/.env" ]; then die "找不到 deploy/.env，先执行 deploy.sh init"; fi
    if grep -q 'CHANGE_ME' "$DEPLOY_DIR/.env"; then die "deploy/.env 里还有 CHANGE_ME，请先填写"; fi
}

# 解析镜像标签：参数优先；没给参数时取 git 短提交号，Sms/ 目录里有未提交改动时加 -dirty
resolve_tag() {
    local tag="$1"
    if [ -z "$tag" ]; then
        tag="$(git -C "$DEPLOY_DIR" rev-parse --short HEAD 2>/dev/null || true)"
        [ -n "$tag" ] || tag="local"
        # 本仓库里还有别的项目，只看 Sms/ 目录有没有改动
        if [ -n "$(git -C "$DEPLOY_DIR/.." status --porcelain -- . 2>/dev/null)" ]; then tag="${tag}-dirty"; fi
    fi
    printf '%s\n' "$tag"
}

# 在开发机上以指定标签运行 compose；其余参数原样传给 docker compose
compose_local() {
    local tag="$1"
    shift
    SMS_IMAGE="$IMAGE:$tag" docker compose --project-directory "$DEPLOY_DIR" "$@"
}

cmd_init() {
    if [ -e "$DEPLOY_DIR/.env" ]; then die "deploy/.env 已存在，不覆盖"; fi
    sed -e "s|^REDIS_PASSWORD=.*|REDIS_PASSWORD=$(openssl rand -hex 16)|" \
        -e "s|^SMS_ADMIN_TOKEN=.*|SMS_ADMIN_TOKEN=$(openssl rand -hex 32)|" \
        "$DEPLOY_DIR/.env.example" > "$DEPLOY_DIR/.env"
    chmod 600 "$DEPLOY_DIR/.env"
    info "已生成 deploy/.env，Redis 密码和管理令牌已填入随机值。要发送短信，还需要填写 SMS_* 的腾讯云参数，并把 SMS_ENABLED 改为 true"
}

cmd_build() {
    local tag
    tag="$(resolve_tag "$1")"
    info "构建 $IMAGE:$tag"
    compose_local "$tag" -f compose.yml -f compose.build.yml build
}

cmd_prepare() {
    info "在 $TARGET 上创建 $REMOTE_DIR（需要输入 sudo 密码）"
    "${SSH_CMD[@]}" -t "$TARGET" "sudo mkdir -p '$REMOTE_DIR' && sudo chown \"\$(id -un):\$(id -gn)\" '$REMOTE_DIR' && ls -ld '$REMOTE_DIR'"
}

cmd_push() {
    need_env
    local tag image
    tag="$(resolve_tag "$1")"
    image="$IMAGE:$tag"
    if ! docker image inspect "$image" >/dev/null 2>&1; then die "找不到镜像 $image，先执行 deploy.sh build $tag"; fi
    info "传输镜像 $image 到 $TARGET"
    docker save "$image" | gzip -1 | remote "gunzip | docker load"
    info "同步 compose.yml 到 $REMOTE_DIR"
    remote "mkdir -p '$REMOTE_DIR'"
    rsync -a --checksum -e "${SSH_CMD[*]}" "$DEPLOY_DIR/compose.yml" "$TARGET:$REMOTE_DIR/"
    # .env 只在目标机上还没有时传一次，之后以目标机上的为准
    if ! remote "test -f '$REMOTE_DIR/.env'"; then
        rsync -a --checksum -e "${SSH_CMD[*]}" "$DEPLOY_DIR/.env" "$TARGET:$REMOTE_DIR/"
    fi
    remote "cd '$REMOTE_DIR' && sed -i -E 's|^SMS_IMAGE=.*|SMS_IMAGE=$image|' .env"
    info "目标机上的 .env 已指向本次镜像。接下来执行 deploy.sh up"
}

cmd_up() {
    remote "cd '$REMOTE_DIR' && docker compose up -d --remove-orphans && docker compose ps"
    info "短信服务启动需要十几秒，之后执行 deploy.sh verify 检查"
}

cmd_verify() {
    need_env
    local port bind base code
    port="$({ grep -E '^SMS_PORT=' "$DEPLOY_DIR/.env" || true; } | tail -1 | cut -d= -f2-)"
    bind="$({ grep -E '^SMS_BIND=' "$DEPLOY_DIR/.env" || true; } | tail -1 | cut -d= -f2-)"
    if [ "$bind" != "0.0.0.0" ]; then
        info "SMS_BIND 是 $bind，服务没有对外发布，请在能访问 $bind 的机器上检查 http://$bind:${port:-8081}/sms"
        return
    fi
    base="http://${TARGET##*@}:${port:-8081}"
    # 故意用不合法的手机号：接口在校验手机号格式时就会拒绝，不会真的发出短信
    code="$(curl --noproxy '*' -s -o /dev/null --max-time 20 -w '%{http_code}' -X POST -H 'Content-Type: application/json' \
        -d '{"phonenumber":"0000000000"}' "$base/sms/sendCode" || true)"
    printf '%-44s HTTP %s（应为 200）\n' "POST $base/sms/sendCode" "${code:-000}"
    # 不带管理令牌访问，应该被拒绝
    code="$(curl --noproxy '*' -s -o /dev/null --max-time 20 -w '%{http_code}' "$base/sms/remainCount" || true)"
    printf '%-44s HTTP %s（不带令牌，应为 401）\n' "GET  $base/sms/remainCount" "${code:-000}"
}

cmd_remote() {
    need_env
    local sub="$1" service="${2:-}"
    case "$sub" in
        logs) "${SSH_CMD[@]}" -t "$TARGET" "cd '$REMOTE_DIR' && docker compose logs -f $service" ;;
        restart) remote "cd '$REMOTE_DIR' && docker compose restart $service" ;;
        *) remote "cd '$REMOTE_DIR' && docker compose $sub" ;;
    esac
}

cmd="${1:-}"
if [ -z "$cmd" ]; then usage; exit 1; fi
shift
case "$cmd" in
    init) cmd_init ;;
    build) cmd_build "${1:-}" ;;
    prepare) cmd_prepare ;;
    push) cmd_push "${1:-}" ;;
    up) cmd_up ;;
    release) tag="$(resolve_tag "${1:-}")"; cmd_build "$tag"; cmd_push "$tag"; cmd_up ;;
    verify) cmd_verify ;;
    ps|down|logs|restart) cmd_remote "$cmd" "${1:-}" ;;
    -h|--help|help) usage ;;
    *) usage; die "未知命令：$cmd" ;;
esac
