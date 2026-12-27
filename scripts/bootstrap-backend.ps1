param(
  [Parameter(Mandatory = $true)]
  [string]$BucketName,

  [string]$Region = "ap-south-1",
  [string]$LockTable = "terraform-state-lock"
)

$ErrorActionPreference = "Stop"

Write-Host "Creating S3 bucket: $BucketName"
if ($Region -eq "us-east-1") {
  aws s3api create-bucket --bucket $BucketName --region $Region
} else {
  aws s3api create-bucket --bucket $BucketName --region $Region `
    --create-bucket-configuration "LocationConstraint=$Region"
}

aws s3api put-bucket-versioning --bucket $BucketName `
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption --bucket $BucketName `
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

aws s3api put-public-access-block --bucket $BucketName `
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

Write-Host "Creating DynamoDB lock table: $LockTable"
aws dynamodb create-table --table-name $LockTable `
  --attribute-definitions AttributeName=LockID,AttributeType=S `
  --key-schema AttributeName=LockID,KeyType=HASH `
  --billing-mode PAY_PER_REQUEST --region $Region

aws dynamodb wait table-exists --table-name $LockTable --region $Region

Write-Host "Backend resources are ready."
Write-Host "Now copy backend.tf.example to backend.tf and set bucket to: $BucketName"
