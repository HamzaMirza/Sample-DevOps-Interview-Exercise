# Multi-stage Dockerfile for Java Spring Boot Application with New Relic Integration

#Stage 1: Download New Relic Java Agent

FROM busybox:stable AS newrelic

ARG NEWRELIC_VERSION=8.12.0

ADD -chmod=644 https://download.newrelic.com/newrelic/java-agent/newrelic-agent/SNEWRELIC_VERSION/newrelic-java.zip/tmp/newrelic-java.zip RUN unzip/tmp/newrelic-java.zip -d /tmp

# Stage 2: Build stage Compile the application

FROM maven:3.9-amazoncorretto-21 AS build

# Set working directory
WORKDIR /app

#Copy pom.xml first
COPY pom.xml.

# Download dependencies
RUN mvn dependency:go-offline -B

# Copy source code
COPY src./src

# Build the application (-DskipTests is used for skipping tests and not recommended for prod setup)
RUN mvn clean package -DskipTests

#Stage 3: Runtime

FROM amazoncorretto: 21-alpine3.22

#Install required utilities for health check
RUN apk add -no-cache wget

#Create a non-root user for security
RUN addgroup -5 spring && adduser -5 spring-6 spring

#Set working directory
WORKDIR /app

# Copy New Relic agent from newrelic stage
COPY -from-newrelic/tmp/newrelic/newrelic.jar/app/newrelic.jar

# Copy New Relic configuration file
COPY newrelic.yml/app/newrelic.yml

# Copy entrypoint script
COPY entrypoint.sh/app/entrypoint.sh

# Copy the JAR file from build stage
COPY -from-build/app/target/*.jar app.jar

#Make entrypoint script executable
RUN chmod +x /app/entrypoint.sh && \

#change ownership to non-root user
chown -R spring:spring/app

#Switch to non-root user
USER spring

# Expose port 8080
EXPOSE 8080

# Health check execution
HEALTHCHECK -interval=38s -timeout 3s -start-period-40s -retries=3\ CHD wget -no-verbose -tries-1-spider http://localhost:8080/health || exit 1

#Run the application
ENTRYPOINT ["/app/entrypoint.sh"]