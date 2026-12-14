FROM buildpack-deps:bullseye@sha256:30d62be8c0d1960899261429cd3960bccffbd075f324adae967c79f410bde24f

ARG DEV_UID=1000
ARG DEV_GID=1000

RUN git clone --depth 1 --branch v1.3.2 https://github.com/rbenv/rbenv.git /opt/rbenv \
    && git clone --depth 1 --branch v20261209 https://github.com/rbenv/ruby-build.git /opt/ruby-build \
    && (getent group "${DEV_GID}" || groupadd --gid "${DEV_GID}" developer) \
    && useradd --uid "${DEV_UID}" --gid "${DEV_GID}" --create-home --shell /bin/bash developer \
    && mkdir -p /home/developer/.rbenv/plugins /workspace \
    && ln -s /opt/ruby-build /home/developer/.rbenv/plugins/ruby-build \
    && printf '%s\n' 'eval "$(rbenv init - --no-rehash bash)"' >> /home/developer/.bashrc \
    && chown -R "${DEV_UID}:${DEV_GID}" /home/developer /workspace

ENV RBENV_ROOT=/home/developer/.rbenv \
    RUBY_BUILD_CACHE_PATH=/home/developer/.rbenv/cache \
    MAKE_OPTS=-j2 \
    PATH=/home/developer/.rbenv/shims:/opt/rbenv/bin:$PATH

COPY --chmod=755 docker/entrypoint /usr/local/bin/development-entrypoint

USER developer
WORKDIR /workspace

ENTRYPOINT ["development-entrypoint"]
CMD ["bash"]
