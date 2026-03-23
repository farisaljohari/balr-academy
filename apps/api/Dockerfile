FROM node:20-alpine

# Native dependencies for canvas (notification banner generation) + fonts
RUN apk add --no-cache build-base g++ cairo-dev jpeg-dev pango-dev giflib-dev pixman-dev \
    fontconfig font-noto font-noto-emoji ttf-dejavu ttf-freefont ttf-liberation \
    && fc-cache -fv

WORKDIR /app

COPY package*.json ./

RUN npm install
RUN npm install -g @nestjs/cli

COPY . .

RUN npm run build

EXPOSE 4000

CMD ["npm", "run", "start"]
