output "vpc_id" {
  value = aws_vpc.main.id
}

output "application_load_balancer_dns" {
  value = aws_lb.app.dns_name
}

output "jump_server_public_ip" {
  value = aws_instance.jump.public_ip
}

output "rds_endpoint" {
  value = aws_db_instance.main.address
}

output "rds_availability_zone" {
  value = aws_db_instance.main.availability_zone
}

output "rds_multi_az_enabled" {
  value = aws_db_instance.main.multi_az
}

output "video_bucket_name" {
  value = aws_s3_bucket.videos.bucket
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.videos.domain_name
}

output "efs_id" {
  value = aws_efs_file_system.shared.id
}
