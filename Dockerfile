FROM alpine:3.19

# Github Actions
LABEL "com.github.actions.name"="Hugo Notes"
LABEL "com.github.actions.description"="Convert my notes into Hugo content"
LABEL "com.github.actions.icon"="file-text"
LABEL "com.github.actions.color"="blue"

COPY entrypoint.sh /entrypoint.sh

RUN apk add --no-cache rsync

ENTRYPOINT ["/entrypoint.sh"]

