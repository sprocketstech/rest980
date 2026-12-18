FROM node:24-alpine

LABEL org.opencontainers.image.source="https://github.com/sprocketstech/rest980"
LABEL org.opencontainers.image.description="dorita980 REST interface to control iRobot Roomba"

# Pick up Alpine security fixes newer than the base image.
RUN apk upgrade --no-cache

WORKDIR /usr/src/app

# Only production dependencies in the image, exactly as locked.
ENV NODE_ENV=production
COPY package.json package-lock.json ./
# npm and corepack are only needed to install; the server runs on node alone,
# so they are removed (with their own dependencies) from the image.
RUN npm ci --omit=dev \
 && rm -rf /root/.npm /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
      /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack

COPY . .
# The map page saves its settings to config/mapvalues.json.
RUN chown -R node:node config

# Set default env
ENV BLID=
ENV PASSWORD=
ENV ROBOT_IP=
ENV FIRMWARE_VERSION=
ENV ENABLE_LOCAL=
ENV ENABLE_CLOUD=
ENV KEEP_ALIVE=
ENV SSL_KEY_FILE=
ENV SSL_CERT_FILE=
ENV PORT=3000
ENV DEBUG=rest980:*

EXPOSE ${PORT}
USER node

# node directly (not npm start) so docker stop's SIGTERM reaches the server.
CMD [ "node", "./bin/www" ]
