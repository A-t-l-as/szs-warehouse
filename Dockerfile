FROM eclipse-temurin:21-jdk-jammy AS build-backend
ENV HOME=/usr/backend
RUN mkdir -p $HOME
WORKDIR $HOME
ADD ./backend/ $HOME
RUN --mount=type=cache,target=/root/.m2 ./mvnw -f $HOME/pom.xml clean package -DskipTests

FROM build-backend AS run-backend
ARG JAR_FILE=/usr/backend/target/*.jar
COPY --from=build-backend $JAR_FILE /app/runner.jar
EXPOSE 6767
CMD ["java", "-jar", "/app/runner.jar"]

FROM node:22 AS base

FROM base AS frontend-base
ENV HOME=/usr/frontend
RUN mkdir -p $HOME
WORKDIR $HOME
ADD ./frontend/ $HOME
RUN npm install
RUN npm run build

FROM frontend-base AS run-frontend-dev
ENV HOME=/usr/frontend
WORKDIR $HOME
EXPOSE 5173
CMD ["npm", "run", "dev"]
