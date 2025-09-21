resource "aws_vpc" "main" {
  cidr_block = var.cidr
}

resource "aws_subnet" "name1" {
    vpc_id=aws_vpc.main.id
    cidr_block="10.0.0.0/24"
    availability_zone="ap-south-1a"
    map_public_ip_on_launch=true
}

resource "aws_subnet" "name2" {
    vpc_id=aws_vpc.main.id
    cidr_block="10.0.1.0/24"
    availability_zone="ap-south-1b"
    map_public_ip_on_launch=true
}

resource "aws_internet_gateway" "igw" {

  vpc_id=aws_vpc.main.id
}

resource "aws_route_table" "RT" {
    vpc_id=aws_vpc.main.id
    route{
        cidr_block = "0.0.0.0/0"

        gateway_id = aws_internet_gateway.igw.id
    }
  
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.name1.id
  route_table_id = aws_route_table.RT.id 
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.name2.id
  route_table_id = aws_route_table.RT.id 
}

resource "aws_vpc" "mainvpc" {
  cidr_block = "10.1.0.0/16"
}

resource "aws_security_group" "sg" {
  vpc_id = aws_vpc.main.id

  ingress {
    protocol  = "tcp"
    from_port = 80
    to_port   = 80
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress  {
    protocol  = "-1"
    from_port = 0
    to_port   = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    "Name" = "web-sg"
  }
}

resource "aws_s3_bucket" "my_s3" {
  bucket = "nasrins-bucket"

}



resource "aws_s3_bucket_public_access_block" "my_s3_1" {
  bucket = aws_s3_bucket.my_s3.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_ownership_controls" "my_s3" {
  bucket = aws_s3_bucket.my_s3.id
  rule {
    object_ownership = "ObjectWriter"
  }
}

resource "aws_s3_bucket_acl" "my_s3_2" {
  depends_on = [
    aws_s3_bucket_ownership_controls.my_s3,
    aws_s3_bucket_public_access_block.my_s3_1,
  ]

  bucket = aws_s3_bucket.my_s3.id
  acl    = "public-read"
}



resource "aws_instance" "instance1" {
  ami           = "ami-02d26659fd82cf299"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.sg.id]
  subnet_id = aws_subnet.name1.id
  user_data = file("userdata.sh")

}

resource "aws_instance" "instance2" {
  ami           = "ami-02d26659fd82cf299"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.sg.id]
  subnet_id = aws_subnet.name2.id
  user_data = file("userdata1.sh")

}

resource "aws_alb" "my_alb" {
    security_groups = [aws_security_group.sg.id]
    subnets = [aws_subnet.name1.id,aws_subnet.name2.id]
    name = "my-alb"
    internal = false
    load_balancer_type = "application"
    tags = {
      "Name" = "web"
    }

  
}
resource "aws_alb_target_group" "tg" {
    name = "mytg"
    port = 80
    protocol = "HTTP"
    vpc_id = aws_vpc.main.id

    health_check {
      path = "/"
      port = "traffic-port"
    }

  
}

resource "aws_alb_target_group_attachment" "attach1" {
    target_group_arn = aws_alb_target_group.tg.arn
    target_id = aws_instance.instance1.id
    port = 80
}

resource "aws_alb_target_group_attachment" "attach2" {
    target_group_arn = aws_alb_target_group.tg.arn
    target_id = aws_instance.instance2.id
    port = 80
}

resource "aws_lb_listener" "listener" {
    load_balancer_arn = aws_alb.my_alb.arn
    port = 80
    protocol = "HTTP"
    default_action {
      target_group_arn = aws_alb_target_group.tg.arn
      type = "forward"
    }

  
}

output "loadbalancerdns" {
    value = aws_alb.my_alb.dns_name
  
}