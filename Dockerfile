From eclipse-temurin:17-jdk AS builder
RUN apt update && apt install maven git -y
RUN git clone https://github.com/devopsdash420/java-webapp-new.git /build

WORKDIR /build
RUN mvn clean install

From eclipse-temurin:17-jre
WORKDIR /app
COPY --from=builder /build/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","app.jar"]
