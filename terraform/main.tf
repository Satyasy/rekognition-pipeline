resource "aws_ecr_repository" "main_repo" {
  name = "rekognition"
  image_tag_mutability = "MUTABLE"
}

resource "aws_s3_bucket" "input_bucket" {
   bucket = "lks-input-bucket"
}

resource "aws_s3_bucket" "output_bucket" {
  bucket = "lks-output-bucket"
}

resource "aws_s3_bucket_public_access_block" "input_access" {
   bucket = aws_s3_bucket.input_bucket.bucket

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "output_access" {
   bucket = aws_s3_bucket.output_bucket.bucket

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "output_policy" {
  bucket = aws_s3_bucket.output_bucket.bucket
  policy = data.aws_iam_policy_document.allow_access_from_another_account.json
}

resource "aws_lambda_function" "main_function" {
  role = data.aws_iam_role.labrole.arn
  function_name = "rekognition"
  filename = data.archive_file.lambda_file.output_path
  handler = "index.lambda_handler"
  runtime = "python3.13"

  environment {
    variables = {
      "OUTPUT_BUCKET" = aws_s3_bucket.output_bucket.bucket
    }
  }

  depends_on = [ aws_s3_bucket.output_bucket ]
}

resource "aws_lambda_permission" "allow_bucket" {
  statement_id  = "AllowExecutionFromS3Bucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.main_function.arn
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.input_bucket.arn
}

resource "aws_eks_cluster" "rekognition_cluster" {
  role_arn = data.aws_iam_role.labrole.arn 
  name = "rekognition-cluster"
  vpc_config {
      subnet_ids = [ data.aws_subnet.a.id, data.aws_subnet.b.id ]
  }
}

resource "aws_eks_node_group" "rekognition_node" {
  cluster_name = aws_eks_cluster.rekognition_cluster.name 
  node_group_name = "rekognition-node"
  node_role_arn = data.aws_iam_role.labrole.arn 
  subnet_ids = [ data.aws_subnet.a.id, data.aws_subnet.b.id ]
j
  scaling_config {
    desired_size = 2
    min_size = 2
    max_size = 3
  }
}