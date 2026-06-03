resource "aws_launch_template" "web_lt" {
  name_prefix   = "web-template-"
  image_id      = "ami-07a00cf47dbbc844c"
  instance_type = "t2.micro"

  key_name = aws_key_pair.my_key.key_name

  vpc_security_group_ids = [
    aws_security_group.my_sg.id
  ]

  user_data = base64encode(<<-EOF
              #!/bin/bash
              apt update -y
              apt install nginx -y

              systemctl enable nginx
              systemctl start nginx

              echo "<h1>Welcome from Auto Scaling Group</h1>" > /var/www/html/index.html
              EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "asg-web-server"
    }
  }

  tags = {
    Name = "web-launch-template"
  }
}