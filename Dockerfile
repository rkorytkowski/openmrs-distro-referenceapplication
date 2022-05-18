# syntax=docker/dockerfile:1

### Build Stage
FROM maven:3.8-jdk-11 as maven_build
WORKDIR /app

# Copy source
COPY openmrs-distro.properties .

# Setup SDK
RUN --mount=type=cache,target=/root/.m2 mvn org.openmrs.maven.plugins:openmrs-sdk-maven-plugin:setup-sdk  \
    -DbatchAnswers=n -B

# Build the distro
RUN --mount=type=cache,target=/root/.m2 mvn org.openmrs.maven.plugins:openmrs-sdk-maven-plugin:build-distro \
    -Ddistro=openmrs-distro.properties -Ddir=docker -B

# Run Stage
FROM openmrs-core:latest

COPY --from=maven_build /app/docker/web/modules /openmrs/data/modules
COPY --from=maven_build /app/docker/web/owa     /openmrs/data/owa
