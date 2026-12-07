From eclipse-temurin:17-jre
RUN apt update && apt install maven git -y
RUN git clone https://github.com/devopsdash420/java-webapp-new.git
RUN cd java-webapp-new && mvn clean install

WORKDIR /app
COPY target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","app.jar"]
