FROM placeos/crystal:latest

WORKDIR /app

COPY spec/migration/ /app/
RUN shards build

COPY shard.lock /tmp/frontend-loader.lock
RUN version="$(crystal eval 'require "yaml"; puts YAML.parse(File.read("/tmp/frontend-loader.lock"))["shards"]["placeos-models"]["version"].as_s')" && \
    git clone --depth 1 --branch "v${version}" https://github.com/PlaceOS/models && \
    mv ./models/migration/db ./db

ENTRYPOINT [ "/app/run.sh" ]
