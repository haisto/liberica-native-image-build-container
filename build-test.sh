#！/bin/sh
docker buildx build \
  --platform linux/amd64 \
  --no-cache \
  --progress=plain \
  --target builder \
  -f Dockerfile.test.dockerfile .
