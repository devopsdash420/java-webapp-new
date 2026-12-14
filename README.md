# Java Web Application -- End-to-End CI/CD Pipeline

An automated CI/CD project that builds, tests, analyzes, containerizes,
and deploys a Java Spring Boot application to a Kubernetes cluster
whenever code is pushed to GitHub.

## Project Overview

This repository demonstrates an end-to-end DevOps workflow using
Jenkins, Maven, SonarQube, Docker, Docker Hub, Ansible, and Kubernetes
(Minikube).

The sample application is a Spring Boot REST application running on port
`8080`.

### Application endpoints

  Endpoint        Description
  --------------- -------------------------------------------
  `/`             Returns a welcome message
  `/about`        Returns information about the application
  `/api/health`   Returns the application health message

## CI/CD Architecture

``` text
Developer
   |
   | Git push
   v
GitHub Repository
   |
   | Webhook triggers pipeline
   v
Jenkins (CI/CD Orchestration)
   |
   +--> Maven: Build and unit tests
   |
   +--> SonarQube: Static code analysis
   |       |
   |       +--> Quality Gate
   |
   +--> Docker: Build container image
   |
   +--> Docker Hub: Push versioned image
   |
   +--> Ansible: Connect to Kubernetes host over SSH
           |
           +--> Apply Kubernetes manifests
           |
           v
       Kubernetes / Minikube
           |
           v
       Java Spring Boot application
```

## Technology Stack

  -----------------------------------------------------------------------
  Technology                          Purpose
  ----------------------------------- -----------------------------------
  Java 17                             Application runtime and development

  Spring Boot                         Java web application framework

  Maven                               Build and test automation

  Git and GitHub                      Source control and repository
                                      hosting

  GitHub Webhook                      Triggers Jenkins after repository
                                      updates

  Jenkins                             CI/CD pipeline orchestration

  SonarQube                           Static code analysis and quality
                                      gate

  Docker                              Application containerization

  Docker Hub                          Container image registry

  Ansible                             Remote deployment automation

  Kubernetes (Minikube)               Container orchestration and
                                      application deployment
  -----------------------------------------------------------------------

## Pipeline Workflow

1.  **Source code management** -- Developers commit and push changes to
    GitHub.
2.  **Pipeline trigger** -- A GitHub webhook notifies Jenkins and starts
    the pipeline.
3.  **Build and test** -- Jenkins checks out the repository and runs the
    Maven build and tests.
4.  **Code quality** -- SonarQube analyzes the source code. The pipeline
    waits for the configured quality gate.
5.  **Container image creation** -- Jenkins builds a Docker image using
    the project Dockerfile.
6.  **Image publishing** -- Jenkins tags and pushes the image to Docker
    Hub. The pipeline can use a commit-based image tag so deployments
    can identify a specific source revision.
7.  **Deployment automation** -- Jenkins runs the Ansible playbook.
    Ansible connects to the Kubernetes host over SSH and applies the
    Kubernetes manifests.
8.  **Kubernetes rollout** -- Kubernetes updates the application
    Deployment and Jenkins waits for the rollout to complete.

## Repository Structure

The layout below describes the expected project organization. Some
configuration filenames may differ in your working copy.

``` text
java-webapp-new/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/itwizard/javawebapp/
│   │   │       ├── JavaWebappApplication.java
│   │   │       └── controller/
│   │   │           └── HomeController.java
│   │   └── resources/
│   │       └── application.properties
│   └── test/
├── ansible/
│   └── deploy.yaml
├── k8s/
│   ├── deployment.yaml.j2
│   └── service.yaml
├── Dockerfile
├── Jenkinsfile
├── pom.xml
└── README.md
```

## Run the Application Locally

### Prerequisites

-   JDK 17
-   Git
-   Maven, or the Maven Wrapper if included in the repository

### Clone the repository

``` bash
git clone https://github.com/devopsdash420/java-webapp-new.git
cd java-webapp-new
```

### Build and test

If the repository includes the Maven Wrapper:

``` bash
./mvnw clean verify
```

On Windows Command Prompt:

``` bat
mvnw.cmd clean verify
```

If Maven is installed globally:

``` bash
mvn clean verify
```

### Run the application

``` bash
./mvnw spring-boot:run
```

Or run the packaged JAR after building:

``` bash
java -jar target/*.jar
```

Open these URLs:

-   http://localhost:8080/
-   http://localhost:8080/about
-   http://localhost:8080/api/health

## Build and Run with Docker

Build the application JAR first, then build the runtime image from the
project root:

``` bash
./mvnw clean package
docker build -t javawebapp:local .
```

Run the container:

``` bash
docker run --rm -p 8080:8080 javawebapp:local
```

Test the application at `http://localhost:8080/`.

The Dockerfile uses a Java 17 runtime image, copies the packaged JAR
into the image, exposes port `8080`, and starts the application with
`java -jar`.

## Jenkins Configuration

The Jenkins pipeline requires the relevant tools and credentials to be
configured on the Jenkins server.

### Required tools and integrations

-   JDK 17
-   Maven (or the repository's Maven Wrapper)
-   Git
-   Docker Engine
-   Ansible
-   SonarQube server configured in Jenkins
-   GitHub integration/webhook configured to trigger the pipeline

### Jenkins credentials

Configure credentials in Jenkins rather than storing secrets in the
repository.

  -----------------------------------------------------------------------
  Credential              Suggested Jenkins       Use
                          credential type         
  ----------------------- ----------------------- -----------------------
  Docker Hub credentials  Username with password  Authenticate before
                                                  pushing images

  SonarQube token         Secret text             Authenticate code
                                                  analysis

  Kubernetes SSH private  SSH private key or      Allow Ansible to
  key                     secured file on Jenkins connect to the
                          host                    Kubernetes host
  -----------------------------------------------------------------------

The pipeline and Ansible inventory must refer to the credential IDs and
key paths configured in your Jenkins environment. Do not commit
passwords, access tokens, private keys, or sensitive inventory data.

### Pipeline stages

The pipeline is designed to perform the following operations:

-   Check out the source code.
-   Build and test the application with Maven.
-   Run SonarQube analysis and enforce the configured quality gate.
-   Build and push the Docker image.
-   Run the Ansible deployment playbook with the image name and tag.
-   Wait for the Kubernetes Deployment rollout.

## Ansible and Kubernetes Deployment

Ansible is used by Jenkins to connect to the Kubernetes host over SSH.
The playbook applies the Kubernetes Deployment and Service manifests.

The deployment manifest should use the image name and tag supplied by
the Jenkins pipeline, for example:

``` yaml
image: "{{ image_name }}:{{ image_tag }}"
imagePullPolicy: Always
```

The Kubernetes Deployment name used by the rollout check must match the
`metadata.name` in the Deployment manifest.

### Example Kubernetes Service

The project configuration uses a NodePort Service pattern. Confirm that
the values in your own manifest match your cluster configuration.

``` yaml
apiVersion: v1
kind: Service
metadata:
  name: java-webapp-service
spec:
  type: NodePort
  selector:
    app: java-webapp
  ports:
    - protocol: TCP
      port: 8080
      targetPort: 8080
      nodePort: 30080
```

Useful commands to inspect the deployment on the Kubernetes host:

``` bash
minikube kubectl -- get nodes
minikube kubectl -- get deployments
minikube kubectl -- get pods
minikube kubectl -- get services
minikube kubectl -- rollout status deployment/java-webapp
```

To inspect application logs:

``` bash
minikube kubectl -- logs deployment/java-webapp
```

To test the Service locally from the Kubernetes host, you can use port
forwarding:

``` bash
minikube kubectl -- port-forward service/java-webapp-service 8081:8080
```

Then open `http://localhost:8081/` from that host.

> **Note:** Minikube networking and external access depend on the
> Minikube driver and host networking. Opening a cloud
> firewall/security-group port alone does not guarantee that a NodePort
> on a Minikube Docker network is publicly reachable. Configure and
> verify the required routing or access method for your environment.

## Configuration Checklist

Before running the complete pipeline, verify the following:

-   [ ] GitHub repository is configured in the Jenkins job.
-   [ ] GitHub webhook points to the correct Jenkins webhook endpoint.
-   [ ] Jenkins can check out the repository.
-   [ ] JDK 17 and Maven build successfully.
-   [ ] SonarQube is reachable from Jenkins.
-   [ ] SonarQube webhook is configured so Jenkins can receive
    quality-gate results.
-   [ ] Docker is available to the Jenkins user.
-   [ ] Docker Hub credentials are configured in Jenkins.
-   [ ] The image name and tag used by Jenkins match the Ansible
    deployment variables.
-   [ ] Jenkins can SSH to the Kubernetes host.
-   [ ] The Ansible inventory and playbook paths are correct.
-   [ ] The Kubernetes host can access the image registry.
-   [ ] Kubernetes manifest labels and Service selectors match.
-   [ ] The Deployment name in the rollout task matches the manifest.

## Security Notes

-   Keep credentials and private keys outside Git.
-   Use Jenkins Credentials for tokens and passwords.
-   Restrict SSH access to trusted hosts and users.
-   Grant only the permissions required for deployment.
-   Avoid exposing Jenkins, SonarQube, or Kubernetes management
    interfaces publicly.
-   Use protected branches and review changes before deploying to
    production.

## Future Improvements

Possible enhancements for further learning include:

-   Add application and container health probes after confirming the
    health endpoint returns HTTP 200.
-   Add vulnerability scanning for container images.
-   Add automated rollback when a deployment fails.
-   Use a managed Kubernetes service for a production-style deployment.
-   Store deployment configuration and secrets using a dedicated
    secrets-management solution.
-   Add monitoring and dashboards with Prometheus and Grafana.

## Project Repository

**GitHub:** https://github.com/devopsdash420/java-webapp-new

------------------------------------------------------------------------

**Build • Automate • Deploy • Scale**
