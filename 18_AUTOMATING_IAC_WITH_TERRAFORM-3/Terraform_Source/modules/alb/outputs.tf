output "internal_alb_dns_name" {
  description = "DNS name of the internal Application Load Balancer"
  value       = aws_lb.ialb.dns_name
}

output "external_alb_dns_name" {
  description = "DNS name of the external Application Load Balancer"
  value       = aws_lb.ext-alb.dns_name
}

output "external_alb_zone_id" {
  description = "Hosted zone ID of the external Application Load Balancer"
  value       = aws_lb.ext-alb.zone_id
}

output "nginx_target_group_arn" {
  description = "ARN of the Nginx target group"
  value       = aws_lb_target_group.nginx-tgt.arn
}

output "wordpress_target_group_arn" {
  description = "ARN of the WordPress target group"
  value       = aws_lb_target_group.wordpress-tgt.arn
}

output "tooling_target_group_arn" {
  description = "ARN of the Tooling target group"
  value       = aws_lb_target_group.tooling-tgt.arn
}
