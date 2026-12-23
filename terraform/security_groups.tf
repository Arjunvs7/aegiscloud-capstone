
resource "aws_security_group" "bastion" {
  name        = "aegiscloud-bastion-sg"
  description = "Allow SSH from administrator IP only"
  vpc_id      = aws_vpc.aegiscloud.id

  ingress {
    description = "SSH from administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["103.141.55.190/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "AegisCloud-Bastion-SG"
  }
}

resource "aws_security_group" "proxy" {
  name        = "aegiscloud-proxy-sg"
  description = "Allow public HTTP and HTTPS traffic"
  vpc_id      = aws_vpc.aegiscloud.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "SSH from Bastion for Ansible"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "AegisCloud-Proxy-SG"
  }
}

resource "aws_security_group" "application" {
  name        = "aegiscloud-application-sg"
  description = "Allow application traffic from proxy"
  vpc_id      = aws_vpc.aegiscloud.id

  ingress {
    description     = "Application traffic from proxy"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.proxy.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "AegisCloud-Application-SG"
  }
}

resource "aws_security_group" "database" {
  name        = "aegiscloud-database-sg"
  description = "Allow MySQL traffic from application tier only"
  vpc_id      = aws_vpc.aegiscloud.id

  ingress {
    description     = "MySQL from application tier"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.application.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "AegisCloud-Database-SG"
  }
}
