#！/bin/sh

while true; do
    docker build \
      --progress plain \
      -t xcould/liberica-native-image-build-container:25 \
      . \
      --platform linux/amd64,linux/arm64 \
      --builder container-builder \
      --push
    read -p "按回车键执行下一次循环 (Ctrl+C 退出)..."
done
##--no-cache \
#docker buildx build \
#  --progress plain \
#  --output type=local,dest=. \
#  --target builder . \
#  --platform linux/amd64
#
#
