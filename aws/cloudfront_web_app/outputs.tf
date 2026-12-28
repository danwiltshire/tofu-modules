output "distribution_id" {
  value = aws_cloudfront_distribution.dashboard.id
}

output "bucket_name" {
  value = module.aws_s3_bucket.name
}
