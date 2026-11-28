resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = [aws_subnet.db_a.id, aws_subnet.db_b.id]
  description = "DB subnet group spans two AZs; database itself is Single-AZ."
  tags = merge(local.common_tags, { Name = "${var.project_name}-db-subnet-group" })
}

resource "aws_db_instance" "main" {
  identifier             = "${var.project_name}-mysql"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = var.db_instance_class
  allocated_storage      = var.db_allocated_storage
  storage_type           = "gp2"

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 3306

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]

  multi_az               = false
  availability_zone      = local.az_a
  publicly_accessible    = false
  storage_encrypted      = true
  backup_retention_period = 1
  auto_minor_version_upgrade = true
  deletion_protection    = false
  skip_final_snapshot    = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-mysql-single-az"
  })
}
