FROM node:20-alpine
WORKDIR /usr/src/app

COPY package*.json ./
RUN npm ci --omit=dev

COPY src ./src
EXPOSE 5001

CMD ["node", "src/server.js"]