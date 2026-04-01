data "aws_iam_role" "labrole" {
  name = "LabRole"
}

data "archive_file" "lambda_file" {
  source_file = "../lambda/index.py"
  type = "zip"
  output_path = "../lambda/index.zip"
}

data "aws_iam_policy_document" "allow_access_from_another_account" {
  statement {
    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = [
      "s3:GetObject",
      "s3:ListBucket",
      "s3:PutObject"
    ]

    resources = [
      aws_s3_bucket.output_bucket.arn,
      "${aws_s3_bucket.output_bucket.arn}/*",
    ]
  }
}

data "aws_subnet" "a" {
  id = "subnet-0760e7eebe34a640a"
}

data "aws_subnet" "b" {
  id = "subnet-091ef33a69569d4a9"
}