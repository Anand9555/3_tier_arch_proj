########################################
# Load Balancer
########################################
resource "aws_lb" "external" {
  name               = "swiggy-lb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.swiggy-alb-sg-1.id]

  subnets = [
    aws_subnet.swiggy-pub-sub-1.id,
    aws_subnet.swiggy-pub-sub-2.id
  ]

  enable_deletion_protection = false
}

########################################
# Target Group
########################################
resource "aws_lb_target_group" "external-elb" {
  name     = "external-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.swiggy-vpc.id

  health_check {
    protocol            = "HTTP"   # ✅ FIX
    path                = "/"
    matcher             = "200"    # ✅ FIX
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 2
  }
}

########################################
# Listener (MANDATORY FIX)
########################################
resource "aws_lb_listener" "http" {
  depends_on = [aws_lb_target_group.external-elb]

  load_balancer_arn = aws_lb.external.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.external-elb.arn
  }
}

########################################
# Attach ONLY Web ASG
########################################
resource "aws_autoscaling_attachment" "swiggy-web-asg-attachment" {
  depends_on = [aws_lb_listener.http]

  autoscaling_group_name = aws_autoscaling_group.swiggy-web-asg.name
  lb_target_group_arn    = aws_lb_target_group.external-elb.arn
}
