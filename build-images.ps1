$ErrorActionPreference = "Stop"

$services = @(
    "adservice","cartservice","checkoutservice","currencyservice",
    "emailservice","frontend","loadgenerator","paymentservice",
    "productcatalogservice","recommendationservice","shippingservice"
)

$accountId = "146062274632"
$region = "us-east-1"
$registry = "$accountId.dkr.ecr.$region.amazonaws.com"
$prefix = "$registry/project-bedrock"

$tag = git -C .\src rev-parse HEAD
if ($LASTEXITCODE -ne 0) { throw "Could not obtain source commit SHA." }

aws ecr get-login-password --region $region |
    docker login --username AWS --password-stdin $registry
if ($LASTEXITCODE -ne 0) { throw "ECR login failed." }

foreach ($service in $services) {
    $context = ".\src\src\$service"
    $dockerfile = "$context\Dockerfile"

    if ($service -eq "cartservice") {
        $dockerfile = "$context\src\Dockerfile"
    }

    $repository = "$prefix/$service"

    Write-Host "Building $service with tag $tag..." -ForegroundColor Cyan

    docker buildx build `
        --platform linux/amd64 `
        --file $dockerfile `
        --tag "${repository}:$tag" `
        --push `
        $context

    if ($LASTEXITCODE -ne 0) {
        throw "Build or push failed for $service."
    }
}

Write-Host "All 11 images built and pushed with tag $tag."
