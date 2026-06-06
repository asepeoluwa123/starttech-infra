output "backend_log_group_name" {
  value = aws_cloudwatch_log_group.backend.name
}

output "cpu_alarm_name" {
  value = aws_cloudwatch_metric_alarm.backend_high_cpu.alarm_name
}

output "alb_unhealthy_alarm_name" {
  value = aws_cloudwatch_metric_alarm.alb_unhealthy_hosts.alarm_name
}

output "dashboard_name" {
  value = aws_cloudwatch_dashboard.starttech.dashboard_name
}
