## Podman:

### Install and start:
- https://podman.io/docs/installation - suits ideal for Mac and Linux
- https://podman-desktop.io/docs/installation - Windows and others...

```bash
# follow instructions linked above to install Podman

podman machine init
podman machine start

podman info

# to set Podman as system service and start it after reboot:
service podman enable
```

### Build image:
https://docs.podman.io/en/latest/markdown/podman-build.1.html

```bash
podman build --platform=linux/amd64 \
-t "docker-caching:latest" \
-t "docker-caching:$(date +"%Y.%m.%d-%H.%M.%S")" \
-f Dockerfile .
```

### Run container:
https://docs.podman.io/en/latest/markdown/podman-run.1.html

only run bare image, with no volumes:
```bash
podman run --rm -it --name docker-caching \
--workdir="/docker-caching" \
docker-caching:latest /bin/bash
```

**Note** On windows, set `MSYS_NO_PATHCONV=1` in env variables:
```bash
export MSYS_NO_PATHCONV=1

# or in Windows CMD:
# SET MSYS_NO_PATHCONV=1
```

bind-mount current project's folder and run solution:
```bash
podman run --rm -it --name docker-caching \
--workdir="/docker-caching" \
--env BLAH=blah.blah.blah \
--volume="$(pwd):/docker-caching" \
docker-caching:latest /bin/bash
```
when running, it'll re-index python `.venv` and update dependencies in there. \
this is kinda expected, but it creates `./.venv` in our project as host with all rubbish in it.

if, we want to run container with its filesystem completely isolated from host, \
we would need to add `COPY . .` as last step in [Dockerfile](../Dockerfile)

otherwise, to keep dependencies isolated to the container add volumes for them.
run `bash scripts/clean.sh` to remove local rubbish, and then:
```bash
podman run --rm -it --name docker-caching \
--workdir="/docker-caching" \
--env BLAH=blah.blah.blah \
--volume="$(pwd):/docker-caching" \
--volume="venv:/docker-caching/.venv" \
--volume="pytest_cache:/docker-caching/.pytest_cache" \
--volume="node_modules:/docker-caching/tests/e2e/node_modules" \
docker-caching:latest /bin/bash
```
explore filesystem in the container, 
to make sure dependencies are still in the container:
```bash
ls -la
ls -la .venv
ls -la tests/e2e/node_modules
```
they were taken from our `docker-caching` image.

now, with volumes, the same dependencies could also be reused by other containers within multiple steps in a CI pipeline, 
in case if anything chnages in there at container's runtime, so we do not need to update our image constantly.
**Note**: it's ok for development, but not a common practice for production CI/CD.

the same, with more verbose way to mount volumes:
```bash
podman run --rm -it --name docker-caching \
--workdir=/docker-caching \
--env BLAH=blah.blah.blah \
--mount type=bind,src="$(pwd)",target=/docker-caching \
--mount type=volume,src=venv,target=/docker-caching/.venv \
--mount type=volume,src=pytest_cache,target=/docker-caching/.pytest_cache \
--mount type=volume,src=node_modules,target=/docker-caching/tests/e2e/node_modules \
docker-caching:latest /bin/bash
```

once in the container, run:
```bash
bash dummy-test.sh
```

### Clean up image builds:
```bash
podman image prune -a
# !!! ACHTUNG !!!
# this removes all images that are currently not use by any containers
```

