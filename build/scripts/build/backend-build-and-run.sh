#!/bin/bash

set -euo pipefail

JAR_FILE=/usr/backend/target/*.jar
HOME=/usr/backend

cd $HOME
./mvnw -f $HOME/pom.xml clean 
./mvnw -f $HOME/pom.xml compile
cp -r $HOME/target/* $HOME/target-out/
./mvnw -f $HOME/pom.xml package
mkdir -p /app/
cp $JAR_FILE /app/runner.jar
exec java -jar /app/runner.jar
