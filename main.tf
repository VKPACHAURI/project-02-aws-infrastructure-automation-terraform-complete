#Create Key Pair

resource "aws_key_pair" "my_key" {
  key_name   = var.key_pair #"terraform_key"
  public_key = file("C:/AI-Devops/project-02-aws-infrastructure-automation-terraform/terraform_key.pub")
}

#Create VPC

resource "aws_vpc" "my_vpc" {
  cidr_block           = var.vpc_cidr #"10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "my_vpc"
  }
}

#Create Internet Gateway

resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "my_igw"
  }
}

#Create Subnet 1

resource "aws_subnet" "subnet1" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = var.public_subnet_1_cidr #"10.0.1.0/24"
  availability_zone       = var.availability_zone_1  #"ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-1"
  }
}

#Create Subnet 2

resource "aws_subnet" "subnet2" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = var.public_subnet_2_cidr #"10.0.2.0/24"
  availability_zone       = var.availability_zone_2  #"ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-2"
  }
}

#Create Route Table

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name = "public-route-table"
  }
}

#Create Internet Route

resource "aws_route" "internet_route" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.my_igw.id
}

#Associate Route Table with Subnet 1

resource "aws_route_table_association" "subnet1_association" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.public_rt.id
}

#Associate Route Table with Subnet 2

resource "aws_route_table_association" "subnet2_association" {
  subnet_id      = aws_subnet.subnet2.id
  route_table_id = aws_route_table.public_rt.id
}

# create security group for creating the ec2 server/instance
resource "aws_security_group" "my_sg" {
  name        = "my_security_group"
  description = "allow_ssh or http traffic"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
    description = "allow ssh traffic"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "allow http traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my_security_group"

  }
}

# creating ec2 instance 
resource "aws_instance" "my_ec2" {

  ami                         = "ami-07a00cf47dbbc844c"
  instance_type               = "t2.micro"
  key_name                    = aws_key_pair.my_key.key_name
  subnet_id                   = aws_subnet.subnet1.id
  vpc_security_group_ids      = [aws_security_group.my_sg.id]
  associate_public_ip_address = true
  #user_data                   = file("C:/AI-Devops/project-02-aws-infrastructure-automation-terraform/install_nginx.sh")
  user_data = <<-EOF
              #!/bin/bash
              sudo apt update -y
              sudo apt install -y nginx
              sudo systemctl start nginx
              sudo systemctl enable nginx
              echo "<h1>server-1</h1>" > /var/www/html/index.html
              EOF


  tags = {
    Name = "terraform-ec2"
  }
}

# creatinf another ec2 for server-2
resource "aws_instance" "my_ec2_2" {
  ami                         = "ami-07a00cf47dbbc844c"
  instance_type               = "t2.micro"
  key_name                    = aws_key_pair.my_key.key_name
  subnet_id                   = aws_subnet.subnet2.id
  vpc_security_group_ids      = [aws_security_group.my_sg.id]
  associate_public_ip_address = true

  user_data = <<-EOF
#!/bin/bash
apt update -y
apt install nginx -y
systemctl enable nginx
systemctl start nginx
echo "<h1>Server-2</h1>" > /var/www/html/index.html
EOF

  tags = {
    Name = "terraform-ec2-2"
  }
}
## creating aws load balancer

resource "aws_lb" "my_alb" {
  name               = "terraform-alb"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.my_sg.id]

  subnets = [
    aws_subnet.subnet1.id,
    aws_subnet.subnet2.id
  ]

  tags = {
    Name = "my_load_balaner"
  }
}

# create target group for sendig the traffic particular server 
resource "aws_lb_target_group" "my_tg" {
  name     = "terraform-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.my_vpc.id
  health_check {

    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = 200
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2

  }
  tags = {
    Name = "terraform_target_group"
  }
}

# Register EC2-1
resource "aws_lb_target_group_attachment" "ec2_1" {
  target_group_arn = aws_lb_target_group.my_tg.arn
  target_id        = aws_instance.my_ec2.id
  port             = 80
}

#Register EC2-2

resource "aws_lb_target_group_attachment" "ec2_2" {
  target_group_arn = aws_lb_target_group.my_tg.arn
  target_id        = aws_instance.my_ec2_2.id
  port             = 80
}

# port listner

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.my_alb.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.my_tg.arn
  }
}


# creating autoscaling group

resource "aws_autoscaling_group" "web_asg" {
  name = "web-asg"

  desired_capacity = 3
  min_size         = 2
  max_size         = 4

  vpc_zone_identifier = [
    aws_subnet.subnet1.id,
    aws_subnet.subnet2.id
  ]

  target_group_arns = [
    aws_lb_target_group.my_tg.arn
  ]

  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "asg-web-server"
    propagate_at_launch = true
  }
}

