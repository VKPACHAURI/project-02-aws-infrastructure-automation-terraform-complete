output "vpc_id" {
  value = aws_vpc.my_vpc.id
}

output "subnet1_id" {
  value = aws_subnet.subnet1.id
}

output "subnet2_id" {
  value = aws_subnet.subnet2.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.my_igw.id
}

output "ec2_1_public_ip" {

  value = aws_instance.my_ec2.public_ip
}
output "ec2_1_private_ip" {
  value = aws_instance.my_ec2.private_ip
}
output "ec2_1_public_dns" {

  value = aws_instance.my_ec2.public_dns
}

output "ec2_1_private_dns" {
  value = aws_instance.my_ec2.private_dns
}

output "ec2_2_public_ip" {

  value = aws_instance.my_ec2.public_ip
}
output "ec2_2_private_ip" {
  value = aws_instance.my_ec2.private_ip
}
output "ec2_2_public_dns" {

  value = aws_instance.my_ec2.public_dns
}

output "ec2_2_private_dns" {
  value = aws_instance.my_ec2.private_dns
}

output "ec2_id" {

  value = aws_instance.my_ec2.id
}

output "alb_dns_name" {
  value = aws_lb.my_alb.dns_name
}