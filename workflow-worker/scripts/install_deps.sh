#!/bin/bash
# 依赖安装脚本 - 根据需要选择性安装依赖组

set -e

echo "🚀 Video Inspection Workflow - 依赖安装脚本"
echo "=============================================="
echo ""
echo "可用选项:"
echo "  all       - 安装所有可选依赖（推荐用于生产环境）"
echo "  core      - 仅核心依赖（已自动安装）"
echo "  media     - 媒体处理 (pillow, ffmpeg-normalize)"
echo "  storage   - 存储支持 (minio)"
echo "  database  - 数据库 (psycopg2-binary)"
echo "  thrift    - Thrift 支持"
echo "  dev       - 开发工具"
echo ""

# 检查参数
if [ -z "$1" ]; then
    echo "用法: $0 <选项>"
    echo ""
    echo "示例:"
    echo "  $0 all           # 安装所有可选依赖"
    echo "  $0 media storage # 安装媒体处理和存储依赖"
    echo "  $0 dev           # 安装开发工具"
    exit 1
fi

# 激活虚拟环境
if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
else
    echo "❌ 错误: 虚拟环境不存在。请先运行 'uv sync'"
    exit 1
fi

# 将依赖组转换为 uv sync 参数
UV_ARGS=()
for group in "$@"; do
    case "$group" in
        all)
            UV_ARGS+=(--extra media --extra storage --extra database --extra thrift)
            ;;
        core)
            ;;
        media|storage|database|thrift)
            UV_ARGS+=(--extra "$group")
            ;;
        dev)
            UV_ARGS+=(--dev)
            ;;
        *)
            echo "❌ 未知依赖组: $group"
            exit 1
            ;;
    esac
done

# 安装指定的依赖组
echo "📦 安装依赖组: $@"
uv sync "${UV_ARGS[@]}"

echo ""
echo "✅ 安装完成！"
echo ""
echo "激活虚拟环境:"
echo "  source .venv/bin/activate"
echo ""
echo "运行项目:"
echo "  python -m workflow_worker.interfaces.cli.main"
