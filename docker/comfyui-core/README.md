# ComfyUI core image (setagayaman/comfyui-10eros-core)

## このディレクトリについて

このセッションは RunPod ポッドではなく、GitHub リポジトリ `imonbin/10eros` に紐づいた
隔離されたリモート実行環境（ephemeral container）です。`/workspace/runpod-slim/ComfyUI/` の
実ファイル（ComfyUI 本体・venv・custom_nodes）にはアクセスできず、GPU も存在しないため、
ビルド・push・動作確認を実行することはできません。

そのため、Docker 化に必要な `Dockerfile` と `start_comfyui.sh` のみをここに用意しました。
実際のビルドと push は、RunPod ポッド上（JupyterLab Terminal 経由で Claude Code を起動して
いる環境）で以下の手順を実行してください。

## ベースイメージについて（要確認）

指示にあった `runpod/pytorch:2.4.0-py3.11-cuda12.8.0-devel-ubuntu22.04` は Docker Hub 上に
存在しないことを確認済みです（`runpod/pytorch` の現行タグはすべて
`1.1.0-cu1281-torch280-ubuntu2204` のような命名規則で、`py3.11` や `devel` を含むタグは
1件もありません）。

`Dockerfile` では暫定的に `runpod/pytorch:1.1.0-cu1281-torch280-ubuntu2204`
（CUDA 12.8.1 / torch 2.8.0 / Ubuntu 22.04）に差し替えています。ポッド上で実行する際は、
必ず現在ポッドで使っているベースイメージと突き合わせて、必要なら Dockerfile 1行目を
修正してください。

```bash
# ポッド上で現在使っているイメージのタグ・CUDAバージョンを確認
cat /etc/os-release
python3 --version
nvcc --version 2>/dev/null || cat /usr/local/cuda/version.json 2>/dev/null

# 候補タグが実在するか確認
docker manifest inspect runpod/pytorch:<tag>
```

## RunPod ポッド上での実行手順

### 1. ビルド用ディレクトリ準備とファイルコピー

```bash
mkdir -p ~/comfyui-docker-build
cd ~/comfyui-docker-build
rsync -av --exclude='models/' --exclude='__pycache__/' \
  /workspace/runpod-slim/ComfyUI/ ./ComfyUI/

ls ./ComfyUI/
ls ./ComfyUI/models 2>/dev/null && echo "NG: models が含まれている" || echo "OK: models なし"
```

### 2. Dockerfile / start_comfyui.sh の配置

このリポジトリの `docker/comfyui-core/Dockerfile` と
`docker/comfyui-core/start_comfyui.sh` を `~/comfyui-docker-build/` にコピーしてください
（ベースイメージのタグは上記の確認結果に合わせて修正すること）。

```bash
chmod +x ~/comfyui-docker-build/start_comfyui.sh
```

### 3. Docker が使えるか確認

```bash
docker --version
```

使えない場合、RunPod のポッドはデフォルトで Docker-in-Docker が有効でないことがあります。
その場合は次のいずれかを検討してください。

- RunPod の「Docker Build」機能付きテンプレートに切り替える
- 別マシン（ローカル PC 等）でビルドする方針に切り替える

### 4. イメージビルド

```bash
cd ~/comfyui-docker-build
docker build -t setagayaman/comfyui-10eros-core:latest .
```

ビルドログでは以下のエラーが起きやすいので注意してください。

- `requirements.txt` のパッケージが解決できない
- custom_nodes の依存関係の競合で失敗する

### 5. Docker Hub へのログインと push

```bash
docker login
```

ユーザー名は `Setagayaman`。パスワード/アクセストークンは手動入力が必要なので、
このステップは自動化せず、ユーザーに確認を求めてから進めること。

```bash
docker push setagayaman/comfyui-10eros-core:latest
```

イメージサイズは 10〜15GB 程度を想定。push には時間がかかる。

### 6. RunPod テンプレート設定（push 完了後）

- Container Image: `setagayaman/comfyui-10eros-core:latest`
- Volume Mount Path: `/workspace/models_volume`（Network Volume: US-TX-3）
- Expose Port: `8188`
