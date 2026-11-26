FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /src
COPY . .
RUN mkdir -p calculadora/db \
 && mvn -B flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --errors \
 && mvn -B -DskipTests package

FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /src/target/api-regime-geral.jar app.jar
COPY --from=build /src/calculadora/db ./calculadora/db
ENV SERVER_PORT=8080
EXPOSE 8080
ENTRYPOINT ["java", "-XX:-UseBASE64Intrinsics", "-Dspring.profiles.active=offline", "-jar", "app.jar"]
