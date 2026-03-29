########################################
# App Auto Scaling Group
########################################
resource "aws_autoscaling_group" "swiggy-app-asg" {
  name = "swiggy-app-asg"

  launch_template {
    id      = aws_launch_template.swiggy-app-template.id
    version = "$Latest"
  }

  vpc_zone_identifier = [
    aws_subnet.swiggy-pvt-sub-1.id,
    aws_subnet.swiggy-pvt-sub-2.id
  ]

  min_size         = 2
  max_size         = 3
  desired_capacity = 2
}

########################################
# App Launch Template
########################################
resource "aws_launch_template" "swiggy-app-template" {
  name_prefix   = "swiggy-app-template"
  image_id      = "ami-0c02fb55956c7d316"
  instance_type = "t3.small"

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.swiggy-ec2-asg-sg-app.id]
  }

  user_data = base64encode(<<-EOF
#!/bin/bash
yum update -y
yum install mysql -y
EOF
  )

  lifecycle {
    prevent_destroy = false
    ignore_changes  = all
  }
}

