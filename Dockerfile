FROM node:22-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

ARG VITE_KAKAO_JS_KEY=""
ENV VITE_API_BASE_URL=""
ENV VITE_KAKAO_JS_KEY=${VITE_KAKAO_JS_KEY}

RUN npm run build

FROM nginx:1.27-alpine

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=5s --timeout=3s --start-period=5s --retries=20 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1
