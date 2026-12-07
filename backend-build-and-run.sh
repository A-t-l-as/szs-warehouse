#!/bin/bash

JAR_FILE=/usr/backend/target/*.jar
HOME=/usr/backend

cd $HOME
./mvnw -f $HOME/pom.xml clean package -DskipTests
mkdir -p /app/
cp $JAR_FILE /app/runner.jar
java -jar /app/runner.jar
