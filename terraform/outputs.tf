output "vpc_id" {
  value = aws_vpc.aegiscloud.id
}

output "vpc_cidr" {
  value = aws_vpc.aegiscloud.cidr_block
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "application_subnet_id" {
  value = aws_subnet.application.id
}

output "database_subnet_id" {
  value = aws_subnet.database.id
}
