## Docker:

below are the same as Podmam. 
see [podman commands](podman.md) for detailed explanation of what's going on.

```bash
docker buildx build \
-t docker-caching:latest \
-t "docker-caching:$(date +"%Y.%m.%d-%H.%M.%S")" \
-f Dockerfile .
```


```bash
docker run --rm -it --name docker-caching \
--workdir=/docker-caching \
--env BLAH=blah.blah.blah \
--mount type=bind,source="$(pwd)",target=/docker-caching \
--mount type=volume,source=venv,target=/docker-caching/.venv \
--mount type=volume,source=pytest_cache,target=/docker-caching/.pytest_cache \
--mount type=volume,source=node_modules,target=/docker-caching/tests/e2e/node_modules \
docker-caching:latest /bin/bash
```

```bash
bash dummy-test.sh
```