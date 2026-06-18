resource "random_password" "db" {
  length  = 16
  special = false
}

resource "aws_db_subnet_group" "main" {
  name       = "cloud-lab-db-subnet"
  subnet_ids = [aws_subnet.public.id, aws_subnet.public_2.id]
}

resource "aws_security_group" "rds" {
  name        = "cloud-lab-rds"
  description = "Allow PostgreSQL from web SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
    description     = "PostgreSQL from web server"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "cloud-lab-rds-sg" }
}

data "aws_rds_engine_version" "postgres" {
  engine             = "postgres"
  preferred_versions = ["16.18", "16.17", "16.16", "16.15", "16.14", "16.13", "16.12", "16.11", "16.10", "16.9", "16.8", "16.7", "16.6", "16.5", "16.4", "16.3", "16.2", "16.1"]
}

resource "aws_db_instance" "main" {
  identifier              = "cloudlab-db"
  engine                  = data.aws_rds_engine_version.postgres.engine
  engine_version          = data.aws_rds_engine_version.postgres.version
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  storage_type            = "gp3"
  db_name                 = "cloudlab"
  username                = "labuser"
  password                = random_password.db.result
  skip_final_snapshot     = true
  publicly_accessible     = false
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]

  tags = { Name = "cloud-lab-db" }
}
