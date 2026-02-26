# 第一阶段：基于官方 AIO Sandbox 镜像
# 注意：该镜像基于 Ubuntu，包含 Node.js, Python, Chrome, VSCode Server 等
FROM enterprise-public-cn-beijing.cr.volces.com/vefaas-public/all-in-one-sandbox:latest

# 维护者信息
LABEL maintainer="yuezhao"
LABEL description="AIO Sandbox with esa-cli"

# 切换到 root 用户以便安装全局包
# AIO Sandbox 默认可能以 'user' 或 'vscode' 运行，我们需要 root 权限写入 /usr/local
USER root

# 【可选】配置 npm 内网镜像源（仅影响后续未指定 registry 的 install）
# RUN npm config set registry https://registry.anpm.alibaba-inc.com

# 安装 esa-cli
# - 若为公网 npm 包：保留 --registry https://registry.npmjs.org/
# - 若为内网包（在 anpm 上）：去掉 --registry 整段，使用上面配置的内网源
# - 若实际要装的是 Expo 的 eas-cli，请将包名改为 eas-cli
RUN npm install -g esa-cli@latest --registry https://registry.npmjs.org/

# 安装完成后打印 esa-cli 版本（构建日志中可见）
RUN esa-cli --version

# 【重要】修复权限问题
# 使用 npm root -g 获取实际全局 node_modules 路径（不同架构/镜像可能不同）
# 仅当目录存在时修改权限，避免 arm64 等环境下路径不存在报错
RUN NODE_MODULES="$(npm root -g)" && \
    if [ -d "$NODE_MODULES" ]; then chmod -R 755 "$NODE_MODULES" && chown -R 1000:1000 "$NODE_MODULES"; fi

# 【可选】清理 npm 缓存以减小镜像体积
RUN npm cache clean --force

# 切换回非 root 用户
# 注意：AIO Sandbox 原镜像的启动脚本可能依赖特定用户环境变量。
# 如果不确定原镜像默认用户是谁，可以注释掉下一行，让入口脚本自行处理，
# 但通常显式指定更安全。根据开源资料，AIO Sandbox 常用用户为 'user'。
USER user

# 暴露端口（保持原镜像设置，通常为 8080）
EXPOSE 8080

# 入口点保持不变，继承自父镜像
# 不要覆盖 CMD 或 ENTRYPOINT，除非你明确知道原镜像的启动逻辑
# 原镜像通常有一个复杂的启动脚本来拉起 VSCode, Jupyter, Browser 等服务