# 从源码构建

需要 macOS 13+、Apple Command Line Tools、Swift 5.9+；首次构建需联网获取固定版本的官方 Lottie。Apple Silicon 与 Intel 均可构建；默认分别编译 arm64、x86_64，并合并为 Universal 应用，最低系统均为 macOS 13。内置 Lottie 同时包含两种架构。

```sh
git clone https://github.com/wsgggws/RestFlow.git
cd RestFlow
./scripts/test.sh
./scripts/build-app.sh
open dist/RestFlow.app
```

`./scripts/package-release.sh` 根据主程序实际架构命名归档；双架构输出 `RestFlow-VERSION-universal.app.zip`，不依赖构建机器的芯片。

Universal 需要工具链同时提供两种架构的 Swift 兼容库（建议使用完整 Xcode）。部分新版 Command Line Tools 仅提供本机架构兼容库，开发时可用 `RESTFLOW_ARCHS="$(uname -m)" ./scripts/build-app.sh`；公开发行使用 CI 的 Universal 产物，不将单架构包标记为通用包。

本地 Homebrew 构建安装使用 `./scripts/install-brew.sh`，详见 [Homebrew](../Homebrew/README.md)。

内置音频位于 `Resources/Audio`，构建时直接打包；如需重新生成，运行 `python3 scripts/generate-noise.py`（仅用标准库，无外部素材）。

[开发约定](../AGENTS.md) · [验证范围](TESTING.md) · [发行流程](RELEASING.md)
