resource "aws_lambda_function" "thumbnail_generator" {
  # The path to the .zip file containing your Python code and dependencies.
  filename      = "deployment-package.zip"
  function_name = "S3-Thumbnail-Generator-Terraform"

  # Reference the ARN of the IAM created IAM role.
  role = aws_iam_role.lambda-ex-role.arn

  # The handler tells Lambda where to find your code. Format is filename.function_name.
  handler     = "handler.handler"
  runtime     = "python3.9"
  timeout     = 30
  memory_size = 512

  #    Terraform will monitor this hash. If it changes, Terraform knows it needs to upload a new version of your function's code.
  #    also requires the "deployment-package.zip" to exist, so create that first
  source_code_hash = filemd5("deployment-package.zip")

  # This is how you set environment variables. We reference the name of the
  # destination bucket resource we created earlier.
  environment {
    variables = {
      DESTINATION_BUCKET_NAME = aws_s3_bucket.lambda_thumbnail["target_bucket"].bucket
    }
  }
}

# This resource creates the "Resource-based policy" on the Lambda function.
# It's like giving the S3 service a key to the Lambda function's door.
resource "aws_lambda_permission" "allow_s3_to_invoke" {
  statement_id  = "AllowS3ToInvokeFunction"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.thumbnail_generator.function_name
  principal     = "s3.amazonaws.com"

  source_arn = aws_s3_bucket.lambda_thumbnail["source_bucket"].arn
}

# This resource creates the "Event Notification" on the S3 bucket itself.
# It's like setting an alarm on the S3 bucket that rings the Lambda function's phone whenever a new file is created.
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.lambda_thumbnail["source_bucket"].id

  lambda_function {
    lambda_function_arn = aws_lambda_function.thumbnail_generator.arn
    events              = ["s3:ObjectCreated:*"]
  }

  # This explicitly tells Terraform to create the permission before trying to create the notification, to avoid potential errors.
  depends_on = [aws_lambda_permission.allow_s3_to_invoke]
}