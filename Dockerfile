# Thin wrapper around the official image. It only adds render-start.sh, which
# turns Render's service addresses into the URLs Open Archiver expects.
FROM docker.io/logiclabshq/open-archiver:latest
COPY --chmod=755 render-start.sh /usr/local/bin/render-start.sh
ENTRYPOINT ["render-start.sh"]
CMD ["pnpm", "docker-start:oss"]
