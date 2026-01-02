# ---------- build stage ----------
FROM maven:3.9.7-eclipse-temurin-21-alpine AS build
WORKDIR /workspace/app

# copy POM first – leverages Docker‑layer cache
COPY pom.xml .
RUN mvn -q dependency:go-offline

# copy sources and build
COPY src ./src
RUN mvn -q -DskipTests package

# ---------- runtime stage ----------
FROM eclipse-temurin:21-jre-jammy
WORKDIR /app
COPY --from=build /workspace/app/target/userService-*.jar user-service.jar

EXPOSE 8081
ENV JAVA_TOOL_OPTIONS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=70"
ENTRYPOINT ["java","-jar","/app/user-service.jar"]
