###############################################################################
#                              ── build stage ──                              #
###############################################################################
FROM maven:3.9.7-eclipse-temurin-21-alpine AS build
WORKDIR /workspace/app

# 1. копируем POM отдельно, чтобы кэшировались зависимости
COPY pom.xml .
RUN mvn -q dependency:go-offline

# 2. копируем исходники и собираем (тесты пропускаем)
COPY src ./src
RUN mvn -q -DskipTests package      # создаст target/article-service-<ver>.jar
                                     # └── благодаря spring-boot-maven-plugin

###############################################################################
#                            ── runtime stage ──                              #
###############################################################################
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# 3. копируем JAR из предыдущего слоя;
#    * — wildcard, поэтому версия в имени JAR не важна
COPY --from=build /workspace/app/target/articleservice-*.jar app.jar

# 4. настройки JVM для контейнера
ENV JAVA_TOOL_OPTIONS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=70"

# 5. порт и точка входа
EXPOSE 8082
ENTRYPOINT ["java","-jar","/app/app.jar"]
