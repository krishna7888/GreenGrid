# creating VPC ------------------------------------------------------------------------->

resource "aws_vpc" "greengrid" {
  cidr_block = var.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "greengrid-vpc"
  }
}

# Create the Subnet ------------------------------------------------------------------->

resource "aws_subnet" "greengrid" {
  vpc_id = aws_vpc.greengrid.id

  cidr_block = var.subnet_cidr

  map_public_ip_on_launch = true

  tags = {
    Name = "greengrid-subnet"
  }
}

# Create the Internet Gateway  ------------------------------------------------------------>

resource "aws_internet_gateway" "greengrid" {
  vpc_id = aws_vpc.greengrid.id

  tags = {
    Name = "greengrid-igw"
  }
}

# Create the Route Table -------------------------------------------------->

resource "aws_route_table" "greengrid" {
  vpc_id = aws_vpc.greengrid.id

  route {
    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.greengrid.id
  }
  tags = {
    Name = "greengrid-rt"
  }
}

# Associate the Route Table --------------------------------------------------------------->

resource "aws_route_table_association" "greengrid" {
  subnet_id = aws_subnet.greengrid.id

  route_table_id = aws_route_table.greengrid.id
}

# Create the Security Group ------------------------------------------------------------------->

resource "aws_security_group" "greengrid" {
  name        = "greengrid-sg"
  description = "GreenGrid application security group"

  vpc_id = aws_vpc.greengrid.id

  tags = {
    Name = "greengrid-sg"
  }
}

# Allow SSH ----------------------------------------------------------------------->

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.greengrid.id

  description = "Restricted SSH access"

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  cidr_ipv4 = var.admin_cidr
}

# Allow HTTP -------------------------------------------------------------->

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.greengrid.id

  description = "HTTP application access"

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  cidr_ipv4 = "0.0.0.0/0"
}

# Allow Outbound Connectivity ------------------------------------------------------------->

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.greengrid.id

  description = "Outbound connectivity"

  ip_protocol = "-1"

  cidr_ipv4 = "0.0.0.0/0"
}

# Create the EC2 Key Pair ---------------------------------------------------------->

resource "aws_key_pair" "greengrid" {
  key_name = "greengrid-participant33-key"

  public_key = file(pathexpand(var.public_key_path))

  tags = {
    Name = "greengrid-participant33-key"
  }
}

# Select an Amazon Linux AMI ----------------------------------------------------------->

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create the EC2 Instance --------------------------------------------------------->

resource "aws_instance" "greengrid" {
  ami = data.aws_ami.amazon_linux.id

  instance_type = var.instance_type

  subnet_id = aws_subnet.greengrid.id

  vpc_security_group_ids = [
    aws_security_group.greengrid.id
  ]

  associate_public_ip_address = true

  key_name = aws_key_pair.greengrid.key_name

  iam_instance_profile = var.instance_profile_name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "greengrid-server"
  }
}

# Create S3 Storage ------------------------------------------------------------------->

resource "aws_s3_bucket" "greengrid" {
  bucket = var.artifact_bucket_name

  tags = {
    Name = "greengrid-artifacts"
  }
}

# Enable Encryption ------------------------------------------------------------------------>
resource "aws_s3_bucket_server_side_encryption_configuration" "greengrid" {
  bucket = aws_s3_bucket.greengrid.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Enable Versioning ----------------------------------------------------------------->
resource "aws_s3_bucket_versioning" "greengrid" {
  bucket = aws_s3_bucket.greengrid.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Block Public Access -------------------------------------------------->
resource "aws_s3_bucket_public_access_block" "greengrid" {
  bucket = aws_s3_bucket.greengrid.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
