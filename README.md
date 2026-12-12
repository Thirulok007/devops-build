# my-java-app — CI/CD on AWS EKS

A sample Spring Boot REST app, containerized with Docker, stored in AWS ECR, deployed to AWS EKS,
and automated end-to-end with AWS CodeBuild + CodePipeline. Logs monitored via CloudWatch.

## Architecture

```
GitHub (source) --> CodePipeline --> CodeBuild (build image, push to ECR, kubectl apply) --> EKS --> LoadBalancer
                                                        |
                                                        v
                                                  CloudWatch Logs
```

## Endpoints

| Path | Description |
|---|---|
| `/` | Returns a JSON greeting + timestamp |
| `/health` | Simple health check used by k8s probes |

## Local setup

```bash
mvn clean package -DskipTests
java -jar target/app.jar
curl http://localhost:8080
```

## Docker

```bash
docker build -t my-java-app:latest .
docker run -d -p 8080:8080 --name test-run my-java-app:latest
curl http://localhost:8080
docker logs test-run
docker stop test-run && docker rm test-run
```

## Push to ECR

```bash
aws ecr create-repository --repository-name my-java-app --region ap-south-1
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.ap-south-1.amazonaws.com
docker tag my-java-app:latest <account-id>.dkr.ecr.ap-south-1.amazonaws.com/my-java-app:latest
docker push <account-id>.dkr.ecr.ap-south-1.amazonaws.com/my-java-app:latest
```

## EKS cluster

```bash
eksctl create cluster --name my-eks-cluster --region ap-south-1 --nodegroup-name my-nodes --node-type t3.medium --nodes 2 --managed
aws eks update-kubeconfig --name my-eks-cluster --region ap-south-1
kubectl get nodes
```

## Deploy manually (first time / sanity check)

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get pods
kubectl get svc my-java-app-service   # wait for EXTERNAL-IP
```

## Pipeline

- **Source**: GitHub `main` branch, connected via CodeStar connection
- **Build**: AWS CodeBuild, using `buildspec.yml` — builds the Docker image, pushes to ECR, then
  runs `kubectl apply` against the EKS cluster from inside the build (requires the CodeBuild IAM
  role to be mapped into the cluster's `aws-auth` config — see below)
- **Monitoring**: CloudWatch Logs for CodeBuild build logs and Container Insights for pod/app logs

### Give CodeBuild's role access to the cluster

```bash
eksctl create iamidentitymapping \
  --cluster my-eks-cluster \
  --region ap-south-1 \
  --arn arn:aws:iam::<account-id>:role/<CodeBuildServiceRole> \
  --group system:masters \
  --username codebuild
```

## LoadBalancer ARN

```bash
LB_DNS=$(kubectl get svc my-java-app-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
aws elbv2 describe-load-balancers --query "LoadBalancers[?DNSName=='$LB_DNS'].LoadBalancerArn" --output text
```

_Fill in after deployment:_ `arn:aws:elasticloadbalancing:...`

## Screenshots

_Attach here after running each stage: Docker build/run, ECR repo, `kubectl get pods`/`get svc`,
CodeBuild build log, CodePipeline green run, CloudWatch logs._
