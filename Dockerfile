FROM eclipse-temurin:21-jdk-jammy AS prepare-backend
ENV HOME=/usr/backend
RUN mkdir -p $HOME
WORKDIR $HOME
ADD backend/ $HOME
ADD build/scripts/build/backend-build-and-run.sh $HOME
EXPOSE 6767

FROM prepare-backend AS run-backend
CMD ["sh", "-c", "/usr/backend/backend-build-and-run.sh"]

FROM node:22 AS base

FROM base AS frontend-base
ENV HOME=/usr/frontend
RUN mkdir -p $HOME
WORKDIR $HOME
ADD frontend/ $HOME
RUN npm install
RUN npm run build

FROM frontend-base AS run-frontend-dev
ENV HOME=/usr/frontend
WORKDIR $HOME
EXPOSE 5173
CMD ["npm", "run", "dev"]
