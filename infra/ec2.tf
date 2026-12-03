# Latest official Ubuntu 24.04 AMI in whatever region you pick
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "app" {
  ami                    = var.ami_id != "" ? var.ami_id : data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_pair
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  vpc_security_group_ids = [aws_security_group.ec2.id]

  # Private subnet when NAT exists (it needs internet to install packages), otherwise public.
  subnet_id = var.enable_nat_gateway ? aws_subnet.private[0].id : aws_subnet.public[0].id

  # Ships ../app/app.py to the server and runs it as a systemd service.
  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_py_b64       = filebase64("${path.module}/../app/app.py")
    requirements_b64 = filebase64("${path.module}/../app/requirements.txt")
    db_host          = var.enable_rds ? aws_db_instance.db[0].address : ""
    db_user          = var.db_user
    db_pass          = local.db_password
    db_name          = var.db_name
  })

  # Changing app.py or the script rebuilds the instance with the new code.
  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "${local.name}-app" }

  # Make sure outbound internet works before the instance boots and runs apt.
  depends_on = [aws_route.private_nat, aws_route_table_association.public]
}
