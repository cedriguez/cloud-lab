resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_key_pair" "web" {
  key_name   = "cloud-lab-key"
  public_key = tls_private_key.ssh.public_key_openssh
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-6.1-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "null_resource" "ensure_ssh_dir" {
  provisioner "local-exec" {
    command = "mkdir -p ${pathexpand("~/.ssh")}"
  }
}

resource "local_file" "ssh_key" {
  depends_on = [null_resource.ensure_ssh_dir]
  content         = tls_private_key.ssh.private_key_pem
  filename        = "${pathexpand("~/.ssh")}/cloud-lab-key.pem"
  file_permission = "0600"
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = aws_key_pair.web.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  user_data = templatefile("${path.module}/app/user-data.tftpl", {
    db_host    = aws_db_instance.main.address
    db_name    = aws_db_instance.main.db_name
    db_user    = aws_db_instance.main.username
    db_pass    = random_password.db.result
    dockerfile = file("${path.module}/app/Dockerfile")
    app_py     = file("${path.module}/app/app.py")
    ecr_url    = aws_ecr_repository.main.repository_url
    aws_region = var.aws_region
    app_domain = "cloudlab.noflowa.com"
  })

  tags = { Name = "cloud-lab-web" }

  depends_on = [aws_iam_role_policy_attachment.ecr]
}

resource "aws_eip" "web" {
  instance = aws_instance.web.id
  domain   = "vpc"
  tags     = { Name = "cloud-lab-eip" }
}
