# Cron image for the code-tiles/accounted fork: the upstream cron sidecar
# (docker/cron.Dockerfile) with the crontab baked in.
#
# docker-compose.yml bind-mounts docker/crontab.self-hosted into the cron
# container; a platform that runs one image per service (ShipTile) cannot mount
# a repo file, so this layer copies it in instead. Everything else, supercronic
# and its checksums, the unprivileged user, the entrypoint, comes from the base
# image, so an upstream bump of cron.Dockerfile needs no change here.
#
# Built by .github/workflows/docker-publish-codetiles-cron.yml, which builds
# docker/cron.Dockerfile first and passes it as BASE. Build context: docker/.
#
# Runtime environment: CRON_SECRET (the same value as the app's) and APP_URL
# (the app's in-cluster address, e.g. http://accounted:3000).

ARG BASE
FROM ${BASE}

COPY crontab.self-hosted /etc/supercronic/crontab

# Absolute path, unlike the base image's ENTRYPOINT ["supercronic"].
# docker-compose.yml runs the cron service with `init: true`; Kubernetes has no
# such init, so supercronic runs as PID 1 and turns on process reaping, which
# re-executes argv[0] without a PATH lookup. A bare "supercronic" then fails
# with "Failed to fork exec: no such file or directory".
ENTRYPOINT ["/usr/local/bin/supercronic"]
CMD ["/etc/supercronic/crontab"]
